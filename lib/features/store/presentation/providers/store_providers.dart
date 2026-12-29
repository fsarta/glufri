import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_local_datasource.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Opzione mostrata nell'autocompletamento del campo supermercato.
class StoreAutocompleteOption {
  final String name;
  final StoreModel? savedStore;

  const StoreAutocompleteOption({required this.name, this.savedStore});

  bool get isSaved => savedStore != null;
  String? get subtitle =>
      (savedStore != null && savedStore!.fullAddress.isNotEmpty)
      ? savedStore!.fullAddress
      : null;
}

/// Box Hive dei supermercati salvati (separato per utente).
final storeBoxProvider = FutureProvider<Box<StoreModel>>((ref) async {
  final user = ref.watch(userProvider);
  final userId = user?.uid ?? localUserId;
  return await Hive.openBox<StoreModel>('stores_$userId');
});

/// Lista live dei supermercati salvati, ordinata alfabeticamente case-insensitive.
final storeListProvider = StreamProvider<List<StoreModel>>((ref) {
  final boxAsync = ref.watch(storeBoxProvider);

  return boxAsync.when(
    loading: () => Stream.value([]),
    error: (err, stack) => Stream.error(err, stack),
    data: (box) {
      final controller = StreamController<List<StoreModel>>();

      void emit() {
        if (controller.isClosed) return;
        final stores = box.values.toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
        controller.add(stores);
      }

      emit();
      final sub = box.watch().listen((_) => emit());
      ref.onDispose(() {
        sub.cancel();
        controller.close();
      });
      return controller.stream;
    },
  );
});

/// Unisce i supermercati salvati e quelli storici degli acquisti per l'autocompletamento.
final allKnownStoreNamesProvider = Provider<List<StoreAutocompleteOption>>((
  ref,
) {
  final saved = ref.watch(storeListProvider).valueOrNull ?? [];
  final purchases = ref.watch(allPurchasesProvider).valueOrNull ?? [];

  final seen = <String>{};
  final options = <StoreAutocompleteOption>[];

  for (final store in saved) {
    final key = store.name.trim().toLowerCase();
    if (key.isEmpty || seen.contains(key)) continue;
    seen.add(key);
    options.add(StoreAutocompleteOption(name: store.name, savedStore: store));
  }

  final historicalNames = <String>[];
  for (final purchase in purchases) {
    final raw = purchase.store?.trim() ?? '';
    final key = raw.toLowerCase();
    if (raw.isEmpty || seen.contains(key)) continue;
    seen.add(key);
    historicalNames.add(raw);
  }
  historicalNames.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  for (final name in historicalNames) {
    options.add(StoreAutocompleteOption(name: name));
  }

  return options;
});

final storeActionsProvider = Provider<StoreActions>((ref) {
  final box = ref.watch(storeBoxProvider).requireValue;
  final firestore = ref.watch(firestoreProvider);
  final auth = ref.watch(firebaseAuthProvider);
  return StoreActions(box, firestore, auth);
});

class StoreActions {
  final Box<StoreModel> _box;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StoreActions(this._box, this._firestore, this._auth);

  CollectionReference? _remoteCollection() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid).collection('stores');
  }

  bool existsDuplicate({required String name, String? excludeId}) {
    final normalized = name.trim().toLowerCase();
    return _box.values.any((s) {
      if (excludeId != null && s.id == excludeId) return false;
      return s.name.trim().toLowerCase() == normalized;
    });
  }

  StoreModel? findByName(String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final s in _box.values) {
      if (s.name.trim().toLowerCase() == normalized) return s;
    }
    return null;
  }

  Future<void> saveStore(StoreModel store) async {
    await _box.put(store.id, store);
    try {
      final remote = _remoteCollection();
      if (remote != null) {
        await remote.doc(store.id).set(store.toJson());
        debugPrint("[Sync Store] '${store.name}' salvato su Firestore.");
      }
    } catch (e) {
      debugPrint("[Sync Store] Errore sync (save) offline: $e");
    }
  }

  Future<void> deleteStore(String storeId) async {
    await _box.delete(storeId);
    try {
      final remote = _remoteCollection();
      if (remote != null) {
        await remote.doc(storeId).delete();
        debugPrint("[Sync Store] ID:$storeId rimosso da Firestore.");
      }
    } catch (e) {
      debugPrint("[Sync Store] Errore sync (delete) offline: $e");
    }
  }
}
