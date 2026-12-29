// lib/features/favorites/presentation/providers/favorite_providers.dart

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
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

/// Provider Asincrono per il box Hive dei preferiti (separato per utente).
final favoriteBoxProvider = FutureProvider<Box<FavoriteProductModel>>((
  ref,
) async {
  final user = ref.watch(userProvider);
  final userId = user?.uid ?? localUserId;
  final boxName = 'favorites_$userId';

  return await Hive.openBox<FavoriteProductModel>(boxName);
});

/// Fornisce una LISTA di preferiti in tempo reale, ordinata case-insensitive.
final favoriteListProvider = StreamProvider<List<FavoriteProductModel>>((ref) {
  final boxAsyncValue = ref.watch(favoriteBoxProvider);

  return boxAsyncValue.when(
    loading: () => Stream.value([]),
    error: (err, stack) => Stream.error(err, stack),
    data: (box) {
      final controller = StreamController<List<FavoriteProductModel>>();

      void emitCurrentFavorites() {
        if (controller.isClosed) return;
        final favorites = box.values.toList();
        favorites.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        controller.add(favorites);
      }

      emitCurrentFavorites();

      final subscription = box.watch().listen((_) => emitCurrentFavorites());

      ref.onDispose(() {
        subscription.cancel();
        controller.close();
      });

      return controller.stream;
    },
  );
});

/// Provider Sincrono che fornisce `FavoriteActions`.
final favoriteActionsProvider = Provider((ref) {
  final box = ref.watch(favoriteBoxProvider).requireValue;
  final firestore = ref.watch(firestoreProvider);
  final auth = ref.watch(firebaseAuthProvider);
  return FavoriteActions(box, firestore, auth);
});

/// Classe che incapsula le operazioni sui preferiti (Hive + sync Firestore).
class FavoriteActions {
  final Box<FavoriteProductModel> _box;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  FavoriteActions(this._box, this._firestore, this._auth);

  CollectionReference? _remoteCollection() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid).collection('favorites');
  }

  /// Verifica se esiste già un preferito con lo stesso nome o barcode.
  bool existsDuplicate({
    required String name,
    String? barcode,
    String? excludeId,
  }) {
    final normalizedName = name.trim().toLowerCase();
    final normalizedBarcode = barcode?.trim();
    return _box.values.any((fav) {
      if (excludeId != null && fav.id == excludeId) return false;
      if (fav.name.trim().toLowerCase() == normalizedName) return true;
      if (normalizedBarcode != null &&
          normalizedBarcode.isNotEmpty &&
          fav.barcode?.trim() == normalizedBarcode) {
        return true;
      }
      return false;
    });
  }

  Future<void> addFavorite(FavoriteProductModel product) async {
    await _box.put(product.id, product);

    try {
      final remote = _remoteCollection();
      if (remote != null) {
        await remote.doc(product.id).set(product.toJson());
        debugPrint(
          "[Sync Fav] Preferito '${product.name}' salvato anche su Firestore.",
        );
      }
    } catch (e) {
      debugPrint(
        "[Sync Fav] Errore sync (add) su cloud (probabilmente offline): $e",
      );
    }
  }

  Future<void> removeFavorite(String productId) async {
    await _box.delete(productId);

    try {
      final remote = _remoteCollection();
      if (remote != null) {
        await remote.doc(productId).delete();
        debugPrint(
          "[Sync Fav] Preferito ID:$productId rimosso anche da Firestore.",
        );
      }
    } catch (e) {
      debugPrint(
        "[Sync Fav] Errore sync (delete) su cloud (probabilmente offline): $e",
      );
    }
  }

  Future<void> addFavoriteFromItem(PurchaseItemModel item) async {
    final newFavorite = FavoriteProductModel(
      id: const Uuid().v4(),
      name: item.name,
      barcode: item.barcode,
      isGlutenFree: item.isGlutenFree,
      defaultPrice: item.unitPrice,
    );
    await addFavorite(newFavorite);
  }
}
