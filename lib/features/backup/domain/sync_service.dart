// lib/features/backup/domain/sync_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_item_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_model.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

const int _firestoreBatchLimit = 450;

class SyncService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  SyncService(this._firestore, this._auth);

  User _getCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("Sync Operation Aborted: User is not authenticated.");
    }
    return user;
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) {
    return _firestore.collection('users').doc(userId);
  }

  Future<void> _commitInChunks(List<void Function(WriteBatch)> ops) async {
    if (ops.isEmpty) return;
    for (int i = 0; i < ops.length; i += _firestoreBatchLimit) {
      final batch = _firestore.batch();
      final end = (i + _firestoreBatchLimit < ops.length)
          ? i + _firestoreBatchLimit
          : ops.length;
      for (int j = i; j < end; j++) {
        ops[j](batch);
      }
      await batch.commit();
    }
  }

  // =======================================================================
  // --- METODI PER IL CONFRONTO DEI TIMESTAMP (PER IL SYNC INTELLIGENTE) ---
  // =======================================================================

  Future<DateTime?> getLatestPurchaseDateFromCloud() async {
    final user = _getCurrentUser();
    final querySnapshot = await _userDoc(user.uid)
        .collection('purchases')
        .orderBy('date', descending: true)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final rawDate = querySnapshot.docs.first.data()['date'];
      return rawDate is Timestamp
          ? rawDate.toDate()
          : DateTime.tryParse(rawDate?.toString() ?? '');
    }
    return null;
  }

  Future<DateTime?> getLatestPurchaseDateFromLocal() async {
    final user = _getCurrentUser();
    final boxName = 'purchases_${user.uid}';
    if (!await Hive.boxExists(boxName)) return null;

    final box = await Hive.openBox<PurchaseModel>(boxName);
    if (box.values.isNotEmpty) {
      final purchases = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return purchases.first.date;
    }
    return null;
  }

  // =====================================================================
  // --- OPERAZIONI DI SINCRONIZZAZIONE (BACKUP & RESTORE) ---
  // =====================================================================

  /// Carica tutti i dati locali per utente (acquisti, preferiti, liste, budget)
  /// su Firestore, rimuovendo i documenti eliminati localmente e spezzando i batch (<500).
  Future<void> backupToCloud() async {
    final user = _getCurrentUser();
    final userRef = _userDoc(user.uid);
    final ops = <void Function(WriteBatch)>[];

    // 1. Acquisti
    final purchaseBox = await Hive.openBox<PurchaseModel>(
      'purchases_${user.uid}',
    );
    final localPurchaseIds = purchaseBox.values.map((p) => p.id).toSet();
    final purchasesCol = userRef.collection('purchases');
    final existingPurchases = await purchasesCol.get();
    for (final doc in existingPurchases.docs) {
      if (!localPurchaseIds.contains(doc.id)) {
        ops.add((batch) => batch.delete(doc.reference));
      }
    }
    for (final purchase in purchaseBox.values) {
      final docRef = purchasesCol.doc(purchase.id);
      final data = purchase.toJson();
      ops.add((batch) => batch.set(docRef, data));
    }

    // 2. Preferiti
    final favBox = await Hive.openBox<FavoriteProductModel>(
      'favorites_${user.uid}',
    );
    final localFavIds = favBox.values.map((f) => f.id).toSet();
    final favCol = userRef.collection('favorites');
    final existingFavs = await favCol.get();
    for (final doc in existingFavs.docs) {
      if (!localFavIds.contains(doc.id)) {
        ops.add((batch) => batch.delete(doc.reference));
      }
    }
    for (final fav in favBox.values) {
      final docRef = favCol.doc(fav.id);
      final data = fav.toJson();
      ops.add((batch) => batch.set(docRef, data));
    }

    // 3. Liste della spesa
    final listBox = await Hive.openBox<ShoppingListModel>(
      'shopping_lists_${user.uid}',
    );
    final localListIds = listBox.values.map((l) => l.id).toSet();
    final listCol = userRef.collection('shopping_lists');
    final existingLists = await listCol.get();
    for (final doc in existingLists.docs) {
      if (!localListIds.contains(doc.id)) {
        ops.add((batch) => batch.delete(doc.reference));
      }
    }
    for (final list in listBox.values) {
      final docRef = listCol.doc(list.id);
      final data = list.toJson();
      ops.add((batch) => batch.set(docRef, data));
    }

    // 4. Budget
    final budgetBox = await Hive.openBox<BudgetModel>('budgets_${user.uid}');
    final localBudgetIds = budgetBox.values.map((b) => b.id).toSet();
    final budgetCol = userRef.collection('budgets');
    final existingBudgets = await budgetCol.get();
    for (final doc in existingBudgets.docs) {
      if (!localBudgetIds.contains(doc.id)) {
        ops.add((batch) => batch.delete(doc.reference));
      }
    }
    for (final budget in budgetBox.values) {
      final docRef = budgetCol.doc(budget.id);
      final data = budget.toJson();
      ops.add((batch) => batch.set(docRef, data));
    }

    // 5. Supermercati salvati
    final storeBox = await Hive.openBox<StoreModel>('stores_${user.uid}');
    final localStoreIds = storeBox.values.map((s) => s.id).toSet();
    final storeCol = userRef.collection('stores');
    final existingStores = await storeCol.get();
    for (final doc in existingStores.docs) {
      if (!localStoreIds.contains(doc.id)) {
        ops.add((batch) => batch.delete(doc.reference));
      }
    }
    for (final store in storeBox.values) {
      final docRef = storeCol.doc(store.id);
      final data = store.toJson();
      ops.add((batch) => batch.set(docRef, data));
    }

    await _commitInChunks(ops);
    debugPrint("[Backup] Completato (${ops.length} operazioni).");
  }

  /// Scarica i dati da Firestore nelle box per utente.
  /// Se [mergeWithLocal] è `true`, unisce i dati cloud senza cancellare quelli locali.
  /// Se `false` (ripristino manuale con conferma), sostituisce i dati locali.
  Future<void> restoreFromCloud({bool mergeWithLocal = false}) async {
    final user = _getCurrentUser();
    final userRef = _userDoc(user.uid);

    // 1. Acquisti
    final purchaseSnapshot = await userRef.collection('purchases').get();
    final cloudPurchases = purchaseSnapshot.docs
        .map((d) {
          try {
            return PurchaseModel.fromJson(d.data());
          } catch (e) {
            debugPrint("[Restore] Errore acquisto ${d.id}: $e");
            return null;
          }
        })
        .whereType<PurchaseModel>()
        .toList();
    final purchaseBox = await Hive.openBox<PurchaseModel>(
      'purchases_${user.uid}',
    );
    if (!mergeWithLocal) {
      await purchaseBox.clear();
    }
    if (cloudPurchases.isNotEmpty) {
      await purchaseBox.putAll({for (var p in cloudPurchases) p.id: p});
    }

    // 2. Preferiti
    final favSnapshot = await userRef.collection('favorites').get();
    final cloudFavorites = favSnapshot.docs
        .map((d) {
          try {
            return FavoriteProductModel.fromJson(d.data());
          } catch (e) {
            debugPrint("[Restore] Errore preferito ${d.id}: $e");
            return null;
          }
        })
        .whereType<FavoriteProductModel>()
        .toList();
    final favBox = await Hive.openBox<FavoriteProductModel>(
      'favorites_${user.uid}',
    );
    if (!mergeWithLocal) {
      await favBox.clear();
    }
    if (cloudFavorites.isNotEmpty) {
      await favBox.putAll({for (var f in cloudFavorites) f.id: f});
    }

    // 3. Liste della spesa (e i loro item)
    final listSnapshot = await userRef.collection('shopping_lists').get();
    final listBox = await Hive.openBox<ShoppingListModel>(
      'shopping_lists_${user.uid}',
    );
    final itemBox = await Hive.openBox<ShoppingListItemModel>(
      'shopping_list_items_${user.uid}',
    );
    if (!mergeWithLocal) {
      await listBox.clear();
      await itemBox.clear();
    }

    for (final doc in listSnapshot.docs) {
      try {
        final listData = doc.data();
        final listId = listData['id'] as String? ?? doc.id;
        if (mergeWithLocal && listBox.containsKey(listId)) {
          final existing = listBox.get(listId);
          if (existing != null) {
            final oldKeys = existing.items
                .map((i) => i.key)
                .whereType<dynamic>()
                .toList();
            await itemBox.deleteAll(oldKeys);
          }
        }
        final List<ShoppingListItemModel> items =
            (listData['items'] as List<dynamic>?)
                ?.whereType<Map<String, dynamic>>()
                .map((itemJson) => ShoppingListItemModel.fromJson(itemJson))
                .toList() ??
            [];
        await itemBox.addAll(items);
        final hiveListItems = HiveList(itemBox, objects: items);
        final newList = ShoppingListModel.fromJson(
          listData,
          items: hiveListItems,
        );
        await listBox.put(newList.id, newList);
      } catch (e) {
        debugPrint("[Restore] Errore lista ${doc.id}: $e");
      }
    }

    // 4. Budget
    final budgetSnapshot = await userRef.collection('budgets').get();
    final cloudBudgets = budgetSnapshot.docs
        .map((d) {
          try {
            return BudgetModel.fromJson(d.data());
          } catch (e) {
            debugPrint("[Restore] Errore budget ${d.id}: $e");
            return null;
          }
        })
        .whereType<BudgetModel>()
        .toList();
    final budgetBox = await Hive.openBox<BudgetModel>('budgets_${user.uid}');
    if (!mergeWithLocal) {
      await budgetBox.clear();
    }
    if (cloudBudgets.isNotEmpty) {
      await budgetBox.putAll({for (var b in cloudBudgets) b.id: b});
    }

    // 5. Supermercati salvati
    final storeSnapshot = await userRef.collection('stores').get();
    final cloudStores = storeSnapshot.docs
        .map((d) {
          try {
            return StoreModel.fromJson(d.data());
          } catch (e) {
            debugPrint("[Restore] Errore store ${d.id}: $e");
            return null;
          }
        })
        .whereType<StoreModel>()
        .toList();
    final storeBox = await Hive.openBox<StoreModel>('stores_${user.uid}');
    if (!mergeWithLocal) {
      await storeBox.clear();
    }
    if (cloudStores.isNotEmpty) {
      await storeBox.putAll({for (var s in cloudStores) s.id: s});
    }

    debugPrint("[Restore] Completato (merge=$mergeWithLocal).");
  }

  /// Elimina tutti i dati dell'utente dal cloud e svuota le sue box Hive locali.
  Future<void> deleteUserCloudData(String userId) async {
    final userRef = _userDoc(userId);
    final ops = <void Function(WriteBatch)>[];

    for (final sub in const [
      'purchases',
      'favorites',
      'shopping_lists',
      'budgets',
      'stores',
    ]) {
      final snap = await userRef.collection(sub).get();
      for (final doc in snap.docs) {
        ops.add((batch) => batch.delete(doc.reference));
      }
    }

    await _commitInChunks(ops);

    for (final boxInfo in [
      () => Hive.boxExists('purchases_$userId').then((e) async {
        if (e) {
          final box = await Hive.openBox<PurchaseModel>('purchases_$userId');
          await box.deleteFromDisk();
        }
      }),
      () => Hive.boxExists('favorites_$userId').then((e) async {
        if (e) {
          final box = await Hive.openBox<FavoriteProductModel>('favorites_$userId');
          await box.deleteFromDisk();
        }
      }),
      () => Hive.boxExists('shopping_lists_$userId').then((e) async {
        if (e) {
          final box = await Hive.openBox<ShoppingListModel>('shopping_lists_$userId');
          await box.deleteFromDisk();
        }
      }),
      () => Hive.boxExists('shopping_list_items_$userId').then((e) async {
        if (e) {
          final box = await Hive.openBox<ShoppingListItemModel>('shopping_list_items_$userId');
          await box.deleteFromDisk();
        }
      }),
      () => Hive.boxExists('budgets_$userId').then((e) async {
        if (e) {
          final box = await Hive.openBox<BudgetModel>('budgets_$userId');
          await box.deleteFromDisk();
        }
      }),
      () => Hive.boxExists('stores_$userId').then((e) async {
        if (e) {
          final box = await Hive.openBox<StoreModel>('stores_$userId');
          await box.deleteFromDisk();
        }
      }),
    ]) {
      await boxInfo();
    }
  }
}

final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.watch(firestoreProvider),
    ref.watch(firebaseAuthProvider),
  );
});
