// lib/features/backup/domain/sync_service.dart
//
// Servizio di sincronizzazione a DUE VIE con merge per-record.
//
// Sostituisce il vecchio approccio "backup completo / restore completo" (che
// sovrascriveva un intero lato con l'altro) con una sincronizzazione basata su
// `updatedAt` + tombstone, decisa dal modulo puro `sync_merge.dart`.
//
// Garanzie:
//   * nessuna perdita di modifiche concorrenti (vince il record più recente);
//   * i record cancellati offline non "resuscitano" (i tombstone vengono
//     propagati al cloud tramite `TombstoneStore`).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/domain/sync_merge.dart';
import 'package:glufri/features/backup/domain/tombstone_store.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_item_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SyncService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  SyncService(this._firestore, this._auth);

  /// Helper per ottenere l'utente corrente e lanciare un'eccezione se non è loggato.
  User _getCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Sync Operation Aborted: User is not authenticated.');
    }
    return user;
  }

  CollectionReference<Map<String, dynamic>> _remote(
    String uid,
    String collection,
  ) =>
      _firestore.collection('users').doc(uid).collection(collection);

  // =======================================================================
  // --- API PUBBLICA ---
  // =======================================================================

  /// Esegue una sincronizzazione COMPLETA a due vie di tutte le collezioni.
  /// È l'unico entry point necessario: sostituisce backup+restore.
  Future<void> synchronize() async {
    final user = _getCurrentUser();
    debugPrint('[Sync] === INIZIO SYNC a due vie per ${user.uid} ===');

    await _syncPurchases(user.uid);
    await _syncFavorites(user.uid);
    await _syncBudgets(user.uid);
    await _syncShoppingLists(user.uid);

    debugPrint('[Sync] === SYNC COMPLETATO ===');
  }

  /// Compatibilità: i vecchi punti di chiamata usano ancora questi nomi.
  /// Ora entrambi eseguono una sincronizzazione non distruttiva a due vie.
  Future<void> backupToCloud() => synchronize();
  Future<void> restoreFromCloud() => synchronize();

  // =======================================================================
  // --- CONFRONTO TIMESTAMP (usato dal flusso post-login in app.dart) ---
  // =======================================================================

  Future<DateTime?> getLatestPurchaseDateFromCloud() async {
    final user = _getCurrentUser();
    final querySnapshot = await _remote(user.uid, SyncCollections.purchases)
        .orderBy('date', descending: true)
        .limit(1)
        .get();
    if (querySnapshot.docs.isNotEmpty) {
      return (querySnapshot.docs.first.data()['date'] as Timestamp).toDate();
    }
    return null;
  }

  Future<DateTime?> getLatestPurchaseDateFromLocal() async {
    final user = _getCurrentUser();
    final boxName = 'purchases_${user.uid}';
    if (!await Hive.boxExists(boxName)) return null;

    final box = await Hive.openBox<PurchaseModel>(boxName);
    if (box.values.isEmpty) return null;
    final purchases = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return purchases.first.date;
  }

  // =======================================================================
  // --- SYNC PER COLLEZIONE ---
  // =======================================================================

  /// Legge dal cloud i metadati (`updatedAt` + `deleted`) di ogni documento.
  Future<Map<String, SyncMeta>> _remoteMeta(
    String uid,
    String collection,
  ) async {
    final snapshot = await _remote(uid, collection).get();
    final result = <String, SyncMeta>{};
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final ts = data['updatedAt'];
      final updatedAt = ts is Timestamp
          ? ts.toDate()
          // Fallback per documenti scritti prima dell'introduzione di updatedAt.
          : (data['date'] is Timestamp
              ? (data['date'] as Timestamp).toDate()
              : DateTime.fromMillisecondsSinceEpoch(0));
      final deleted = data['deleted'] == true;
      result[doc.id] = (updatedAt: updatedAt, deleted: deleted);
    }
    return result;
  }

  Future<void> _writeRemoteTombstone(
    String uid,
    String collection,
    String id,
    DateTime at,
  ) async {
    await _remote(uid, collection).doc(id).set({
      'id': id,
      'deleted': true,
      'updatedAt': Timestamp.fromDate(at),
    }, SetOptions(merge: true));
  }

  // ---------------------------------------------------------------- PURCHASES
  Future<void> _syncPurchases(String uid) async {
    final box = await Hive.openBox<PurchaseModel>('purchases_$uid');
    final tombstones =
        await TombstoneStore.forCollection(uid, SyncCollections.purchases);

    final local = <String, SyncMeta>{
      for (final p in box.values) p.id: (updatedAt: p.updatedAt, deleted: false),
      for (final e in tombstones.entries) e.key: (updatedAt: e.value, deleted: true),
    };
    final remote = await _remoteMeta(uid, SyncCollections.purchases);
    final actions = computeMergeActions(local: local, remote: remote);

    for (final entry in actions.entries) {
      final id = entry.key;
      switch (entry.value) {
        case MergeAction.pushToRemote:
          final p = box.get(id);
          if (p != null) {
            await _remote(uid, SyncCollections.purchases).doc(id).set(p.toJson());
          }
          break;
        case MergeAction.pullToLocal:
          final doc =
              await _remote(uid, SyncCollections.purchases).doc(id).get();
          final data = doc.data();
          if (data != null && data['deleted'] != true) {
            await box.put(id, PurchaseModel.fromJson(data));
          }
          break;
        case MergeAction.deleteLocal:
          await box.delete(id);
          break;
        case MergeAction.writeRemoteTombstone:
          await _writeRemoteTombstone(
            uid,
            SyncCollections.purchases,
            id,
            tombstones[id] ?? DateTime.now(),
          );
          await TombstoneStore.clear(uid, SyncCollections.purchases, id);
          break;
        case MergeAction.none:
          break;
      }
    }
  }

  // ---------------------------------------------------------------- FAVORITES
  Future<void> _syncFavorites(String uid) async {
    final box = await Hive.openBox<FavoriteProductModel>('favorites_$uid');
    final tombstones =
        await TombstoneStore.forCollection(uid, SyncCollections.favorites);

    final local = <String, SyncMeta>{
      for (final f in box.values) f.id: (updatedAt: f.updatedAt, deleted: false),
      for (final e in tombstones.entries) e.key: (updatedAt: e.value, deleted: true),
    };
    final remote = await _remoteMeta(uid, SyncCollections.favorites);
    final actions = computeMergeActions(local: local, remote: remote);

    for (final entry in actions.entries) {
      final id = entry.key;
      switch (entry.value) {
        case MergeAction.pushToRemote:
          final f = box.get(id);
          if (f != null) {
            await _remote(uid, SyncCollections.favorites).doc(id).set(f.toJson());
          }
          break;
        case MergeAction.pullToLocal:
          final doc =
              await _remote(uid, SyncCollections.favorites).doc(id).get();
          final data = doc.data();
          if (data != null && data['deleted'] != true) {
            await box.put(id, FavoriteProductModel.fromJson(data));
          }
          break;
        case MergeAction.deleteLocal:
          await box.delete(id);
          break;
        case MergeAction.writeRemoteTombstone:
          await _writeRemoteTombstone(
            uid,
            SyncCollections.favorites,
            id,
            tombstones[id] ?? DateTime.now(),
          );
          await TombstoneStore.clear(uid, SyncCollections.favorites, id);
          break;
        case MergeAction.none:
          break;
      }
    }
  }

  // ------------------------------------------------------------------ BUDGETS
  Future<void> _syncBudgets(String uid) async {
    final box = await Hive.openBox<BudgetModel>('budgets_$uid');
    final tombstones =
        await TombstoneStore.forCollection(uid, SyncCollections.budgets);

    final local = <String, SyncMeta>{
      for (final b in box.values) b.id: (updatedAt: b.updatedAt, deleted: false),
      for (final e in tombstones.entries) e.key: (updatedAt: e.value, deleted: true),
    };
    final remote = await _remoteMeta(uid, SyncCollections.budgets);
    final actions = computeMergeActions(local: local, remote: remote);

    for (final entry in actions.entries) {
      final id = entry.key;
      switch (entry.value) {
        case MergeAction.pushToRemote:
          final b = box.get(id);
          if (b != null) {
            await _remote(uid, SyncCollections.budgets).doc(id).set(b.toJson());
          }
          break;
        case MergeAction.pullToLocal:
          final doc = await _remote(uid, SyncCollections.budgets).doc(id).get();
          final data = doc.data();
          if (data != null && data['deleted'] != true) {
            await box.put(id, BudgetModel.fromJson(data));
          }
          break;
        case MergeAction.deleteLocal:
          await box.delete(id);
          break;
        case MergeAction.writeRemoteTombstone:
          await _writeRemoteTombstone(
            uid,
            SyncCollections.budgets,
            id,
            tombstones[id] ?? DateTime.now(),
          );
          await TombstoneStore.clear(uid, SyncCollections.budgets, id);
          break;
        case MergeAction.none:
          break;
      }
    }
  }

  // ------------------------------------------------------------ SHOPPING LISTS
  Future<void> _syncShoppingLists(String uid) async {
    final listBox = await Hive.openBox<ShoppingListModel>('shopping_lists_$uid');
    final itemBox =
        await Hive.openBox<ShoppingListItemModel>('shopping_list_items_$uid');
    final tombstones =
        await TombstoneStore.forCollection(uid, SyncCollections.shoppingLists);

    final local = <String, SyncMeta>{
      for (final l in listBox.values)
        l.id: (updatedAt: l.updatedAt, deleted: false),
      for (final e in tombstones.entries) e.key: (updatedAt: e.value, deleted: true),
    };
    final remote = await _remoteMeta(uid, SyncCollections.shoppingLists);
    final actions = computeMergeActions(local: local, remote: remote);

    for (final entry in actions.entries) {
      final id = entry.key;
      switch (entry.value) {
        case MergeAction.pushToRemote:
          final l = listBox.get(id);
          if (l != null) {
            await _remote(uid, SyncCollections.shoppingLists)
                .doc(id)
                .set(l.toJson());
          }
          break;
        case MergeAction.pullToLocal:
          final doc =
              await _remote(uid, SyncCollections.shoppingLists).doc(id).get();
          final data = doc.data();
          if (data != null && data['deleted'] != true) {
            await _restoreShoppingList(listBox, itemBox, data);
          }
          break;
        case MergeAction.deleteLocal:
          final existing = listBox.get(id);
          if (existing != null) {
            // Ricostruiamo la lista degli item da cancellare.
            final itemKeys =
                existing.items.map((i) => i.key as dynamic).toList();
            await itemBox.deleteAll(itemKeys);
            await listBox.delete(id);
          }
          break;
        case MergeAction.writeRemoteTombstone:
          await _writeRemoteTombstone(
            uid,
            SyncCollections.shoppingLists,
            id,
            tombstones[id] ?? DateTime.now(),
          );
          await TombstoneStore.clear(uid, SyncCollections.shoppingLists, id);
          break;
        case MergeAction.none:
          break;
      }
    }
  }

  /// Ricostruisce una singola lista della spesa (con la sua relazione HiveList)
  /// a partire dai dati scaricati dal cloud.
  Future<void> _restoreShoppingList(
    Box<ShoppingListModel> listBox,
    Box<ShoppingListItemModel> itemBox,
    Map<String, dynamic> listData,
  ) async {
    // Rimuove eventuali item di una versione precedente della stessa lista.
    final previous = listBox.get(listData['id']);
    if (previous != null) {
      final oldKeys = previous.items.map((i) => i.key as dynamic).toList();
      await itemBox.deleteAll(oldKeys);
    }

    final items = (listData['items'] as List<dynamic>?)
            ?.map((itemJson) => ShoppingListItemModel.fromJson(
                  Map<String, dynamic>.from(itemJson as Map),
                ))
            .toList() ??
        [];

    await itemBox.addAll(items);
    final hiveListItems = HiveList(itemBox, objects: items);
    final newList = ShoppingListModel.fromJson(listData, items: hiveListItems);
    await listBox.put(newList.id, newList);
  }
}

// =======================================================================
// --- PROVIDERS DI RIVERPOD ---
// =======================================================================

/// Provider per l'istanza di Firestore.
final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);

/// Provider per l'istanza di FirebaseAuth.
final authProvider = Provider((ref) => FirebaseAuth.instance);

/// Provider principale per il SyncService.
final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(ref.watch(firestoreProvider), ref.watch(authProvider));
});
