// lib/features/shopping_list/presentation/providers/shopping_list_providers.dart

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_local_datasource.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_item_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

// --- PROVIDER DEI BOX ASINCRONI ---

final shoppingListBoxProvider = FutureProvider<Box<ShoppingListModel>>((
  ref,
) async {
  final user = ref.watch(userProvider);
  final userId = user?.uid ?? localUserId;
  return await Hive.openBox<ShoppingListModel>('shopping_lists_$userId');
});

final shoppingListItemBoxProvider = FutureProvider<Box<ShoppingListItemModel>>((
  ref,
) async {
  final user = ref.watch(userProvider);
  final userId = user?.uid ?? localUserId;
  return await Hive.openBox<ShoppingListItemModel>(
    'shopping_list_items_$userId',
  );
});

// --- PROVIDER DI LETTURA DEI DATI ---

/// Osserva SIA il box delle liste SIA il box degli item così il conteggio
/// degli elementi completati si aggiorna in tempo reale.
final shoppingListsProvider = StreamProvider<List<ShoppingListModel>>((ref) {
  final listBoxAsync = ref.watch(shoppingListBoxProvider);
  final itemBoxAsync = ref.watch(shoppingListItemBoxProvider);

  if (listBoxAsync.isLoading || itemBoxAsync.isLoading) {
    return Stream.value([]);
  }
  if (listBoxAsync.hasError) {
    return Stream.error(listBoxAsync.error!, listBoxAsync.stackTrace);
  }
  if (itemBoxAsync.hasError) {
    return Stream.error(itemBoxAsync.error!, itemBoxAsync.stackTrace);
  }

  final listBox = listBoxAsync.value!;
  final itemBox = itemBoxAsync.value!;

  final controller = StreamController<List<ShoppingListModel>>();
  void emitCurrentLists() {
    if (controller.isClosed) return;
    final lists = listBox.values.toList();
    lists.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
    controller.add(lists);
  }

  emitCurrentLists();
  final listSub = listBox.watch().listen((_) => emitCurrentLists());
  final itemSub = itemBox.watch().listen((_) => emitCurrentLists());
  ref.onDispose(() {
    listSub.cancel();
    itemSub.cancel();
    controller.close();
  });
  return controller.stream;
});

/// Fornisce una SINGOLA lista della spesa. Si aggiorna automaticamente.
final singleShoppingListProvider = StreamProvider.autoDispose
    .family<ShoppingListModel?, String>((ref, listId) {
      final listBoxAsync = ref.watch(shoppingListBoxProvider);
      final itemBoxAsync = ref.watch(shoppingListItemBoxProvider);

      if (listBoxAsync.isLoading || itemBoxAsync.isLoading) {
        return Stream.value(null);
      }
      if (listBoxAsync.hasError) return Stream.error(listBoxAsync.error!);
      if (itemBoxAsync.hasError) return Stream.error(itemBoxAsync.error!);

      final listBox = listBoxAsync.value!;
      final itemBox = itemBoxAsync.value!;

      final controller = StreamController<ShoppingListModel?>();
      void emitCurrentData() {
        if (controller.isClosed) return;
        controller.add(listBox.get(listId));
      }

      emitCurrentData();

      final listSubscription = listBox
          .watch(key: listId)
          .listen((_) => emitCurrentData());
      final itemsSubscription = itemBox.watch().listen(
        (_) => emitCurrentData(),
      );

      ref.onDispose(() {
        listSubscription.cancel();
        itemsSubscription.cancel();
        controller.close();
      });

      return controller.stream;
    });

// --- PROVIDER DI SCRITTURA (AZIONI) ---

final shoppingListActionsProvider = Provider((ref) {
  final listBox = ref.watch(shoppingListBoxProvider).requireValue;
  final itemBox = ref.watch(shoppingListItemBoxProvider).requireValue;
  final firestore = ref.watch(firestoreProvider);
  final auth = ref.watch(firebaseAuthProvider);

  return ShoppingListActions(listBox, itemBox, firestore, auth);
});

class ShoppingListActions {
  final Box<ShoppingListModel> _listBox;
  final Box<ShoppingListItemModel> _itemBox;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ShoppingListActions(
    this._listBox,
    this._itemBox,
    this._firestore,
    this._auth,
  );

  CollectionReference? _remoteListsCollection() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('shopping_lists');
  }

  Future<void> _updateRemoteList(ShoppingListModel list) async {
    try {
      final remote = _remoteListsCollection();
      if (remote != null) {
        await remote.doc(list.id).set(list.toJson());
        debugPrint("[Sync List] Lista '${list.id}' aggiornata su Firestore.");
      }
    } catch (e) {
      debugPrint(
        "[Sync List] Errore sync (update list) su cloud (probabilmente offline): $e",
      );
    }
  }

  // AZIONI SULLA LISTA

  Future<String> createNewList(String name) async {
    final newList = ShoppingListModel(
      id: const Uuid().v4(),
      name: name,
      dateCreated: DateTime.now(),
      items: HiveList(_itemBox),
    );
    await _listBox.put(newList.id, newList);
    debugPrint("[Sync List] Nuova lista '${newList.name}' salvata in Hive.");
    await _updateRemoteList(newList);
    return newList.id;
  }

  Future<void> renameList(ShoppingListModel list, String newName) async {
    list.name = newName.trim();
    await list.save();
    debugPrint("[Sync List] Lista '${list.id}' rinominata in '${list.name}'.");
    await _updateRemoteList(list);
  }

  Future<void> deleteList(ShoppingListModel list) async {
    final listId = list.id;
    final itemsToDeleteKeys = list.items
        .map((item) => item.key as dynamic)
        .toList();
    await _itemBox.deleteAll(itemsToDeleteKeys);
    await _listBox.delete(list.id);

    debugPrint("[Sync List] Lista '$listId' e i suoi item cancellati da Hive.");

    try {
      final remote = _remoteListsCollection();
      if (remote != null) {
        await remote.doc(listId).delete();
        debugPrint(
          "[Sync List] Lista '$listId' cancellata anche da Firestore.",
        );
      }
    } catch (e) {
      debugPrint(
        "[Sync List] Errore sync (delete list) su cloud (probabilmente offline): $e",
      );
    }
  }

  // AZIONI SUGLI ITEM

  Future<void> addItemToList(
    ShoppingListModel list,
    String name,
    bool isGlutenFree, {
    double quantity = 1,
    double? defaultPrice,
    String? barcode,
  }) async {
    final newItem = ShoppingListItemModel(
      id: const Uuid().v4(),
      name: name,
      quantity: quantity,
      isGlutenFree: isGlutenFree,
      defaultPrice: defaultPrice,
      barcode: barcode,
    );
    await _itemBox.add(newItem);
    list.items.add(newItem);
    await list.save();
    debugPrint("[Sync List] Item '${newItem.name}' aggiunto a Hive.");
    await _updateRemoteList(list);
  }

  Future<void> addFavoriteToList(
    ShoppingListModel list,
    FavoriteProductModel fav,
  ) async {
    final newItem = ShoppingListItemModel(
      id: const Uuid().v4(),
      name: fav.name,
      isGlutenFree: fav.isGlutenFree,
      defaultPrice: fav.defaultPrice,
      barcode: fav.barcode,
    );
    await _itemBox.add(newItem);
    list.items.add(newItem);
    await list.save();
    debugPrint(
      "[Sync List] Preferito '${newItem.name}' aggiunto alla lista su Hive.",
    );
    await _updateRemoteList(list);
  }

  Future<void> updateItemInList(
    ShoppingListModel list,
    ShoppingListItemModel item,
  ) async {
    await item.save();
    await list.save();
    debugPrint("[Sync List] Item '${item.name}' aggiornato in Hive.");
    await _updateRemoteList(list);
  }

  Future<void> updateItem(
    ShoppingListModel list,
    ShoppingListItemModel item, {
    required String name,
    required bool isGlutenFree,
    double? quantity,
    double? defaultPrice,
    String? barcode,
  }) async {
    item.name = name.trim();
    item.isGlutenFree = isGlutenFree;
    if (quantity != null && quantity > 0) {
      item.quantity = quantity;
    }
    item.defaultPrice = defaultPrice;
    item.barcode = barcode;
    await updateItemInList(list, item);
  }

  Future<void> deleteItemFromList(
    ShoppingListModel list,
    ShoppingListItemModel item,
  ) async {
    await item.delete();
    await list.save();
    debugPrint("[Sync List] Item '${item.name}' cancellato da Hive.");
    await _updateRemoteList(list);
  }
}
