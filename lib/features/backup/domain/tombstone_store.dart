// lib/features/backup/domain/tombstone_store.dart
//
// Registro locale delle cancellazioni ("tombstone") in attesa di essere
// propagate al cloud.
//
// Perché serve: quando l'utente cancella un record mentre è OFFLINE, il record
// sparisce dai box Hive ma il cloud non lo sa. Alla sincronizzazione successiva,
// senza una traccia della cancellazione, il record "vivo" ancora presente sul
// cloud verrebbe ri-scaricato in locale (il classico problema della
// "resurrezione" dei dati cancellati).
//
// Questo store tiene la traccia in un box dedicato (`tombstones_<userId>`), così
// i box dei modelli restano puliti (solo record vivi) e NESSUN provider di
// lettura va modificato. Dopo che un tombstone è stato propagato al cloud, viene
// rimosso da questo registro.
//
// Il valore memorizzato è il timestamp di cancellazione in millisecondi
// (int) — nessun adapter Hive aggiuntivo necessario.

import 'package:hive/hive.dart';

/// Nomi delle collezioni sincronizzate (usati anche come prefisso di chiave).
class SyncCollections {
  SyncCollections._();
  static const String purchases = 'purchases';
  static const String favorites = 'favorites';
  static const String budgets = 'budgets';
  static const String shoppingLists = 'shopping_lists';
}

class TombstoneStore {
  TombstoneStore._();

  static const String _prefix = 'tombstones_';

  static Future<Box<int>> _box(String userId) =>
      Hive.openBox<int>('$_prefix$userId');

  static String _key(String collection, String id) => '$collection|$id';

  /// Registra la cancellazione di [id] nella [collection] per [userId].
  static Future<void> record(
    String userId,
    String collection,
    String id, {
    DateTime? at,
  }) async {
    final box = await _box(userId);
    await box.put(
      _key(collection, id),
      (at ?? DateTime.now()).millisecondsSinceEpoch,
    );
  }

  /// Rimuove il tombstone di [id] (es. dopo la propagazione al cloud, oppure
  /// quando l'utente ricrea un record con lo stesso id).
  static Future<void> clear(
    String userId,
    String collection,
    String id,
  ) async {
    final box = await _box(userId);
    await box.delete(_key(collection, id));
  }

  /// Restituisce tutte le cancellazioni pendenti per una data [collection],
  /// come mappa `id -> istante di cancellazione`.
  static Future<Map<String, DateTime>> forCollection(
    String userId,
    String collection,
  ) async {
    final box = await _box(userId);
    final keyPrefix = '$collection|';
    final result = <String, DateTime>{};
    for (final key in box.keys) {
      if (key is String && key.startsWith(keyPrefix)) {
        final id = key.substring(keyPrefix.length);
        final millis = box.get(key);
        if (millis != null) {
          result[id] = DateTime.fromMillisecondsSinceEpoch(millis);
        }
      }
    }
    return result;
  }
}
