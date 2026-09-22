// lib/features/backup/domain/sync_merge.dart
//
// Logica di merge PURA per la sincronizzazione a due vie (local <-> cloud).
//
// Non dipende da Hive, Firestore o Flutter: prende in input solo i metadati
// (`updatedAt` + `deleted`) di ciascun record per lato e decide cosa fare.
// Questo la rende completamente testabile con unit test veloci e deterministici.
//
// Modello concettuale (per-record, "last-write-wins" con tombstone):
//   * ogni record ha un `updatedAt` (quando è stato modificato l'ultima volta)
//     e un flag `deleted` (tombstone: il record è stato cancellato);
//   * vince sempre la versione con `updatedAt` più recente;
//   * una cancellazione è un aggiornamento come gli altri: se il tombstone è
//     più recente, il record va rimosso anche dall'altro lato.
//
// Questo sostituisce il vecchio approccio "backup/restore completo" che
// sovrascriveva un intero lato con l'altro, con il rischio di perdere dati o
// di far "resuscitare" record cancellati.

/// Metadati minimi necessari per decidere il merge di un singolo record.
typedef SyncMeta = ({DateTime updatedAt, bool deleted});

/// Azione da eseguire per un dato record dopo il confronto local/remote.
enum MergeAction {
  /// Il record locale è più recente (e vivo): va scritto/aggiornato sul cloud.
  pushToRemote,

  /// Il record remoto è più recente (e vivo): va scritto/aggiornato in locale.
  pullToLocal,

  /// Il tombstone remoto è più recente: il record va rimosso dal locale.
  deleteLocal,

  /// Il tombstone locale è più recente: va propagato come tombstone sul cloud.
  writeRemoteTombstone,

  /// Nessuna azione necessaria (già allineati).
  none,
}

/// Calcola, per ogni id presente in almeno uno dei due lati, l'azione di merge.
///
/// [local] e [remote] mappano `id -> (updatedAt, deleted)`.
/// Il risultato mappa `id -> MergeAction` (le voci `none` sono omesse).
Map<String, MergeAction> computeMergeActions({
  required Map<String, SyncMeta> local,
  required Map<String, SyncMeta> remote,
}) {
  final actions = <String, MergeAction>{};

  // Unione di tutte le chiavi presenti sui due lati.
  final allIds = <String>{...local.keys, ...remote.keys};

  for (final id in allIds) {
    final l = local[id];
    final r = remote[id];

    final action = _decide(l, r);
    if (action != MergeAction.none) {
      actions[id] = action;
    }
  }

  return actions;
}

MergeAction _decide(SyncMeta? l, SyncMeta? r) {
  // Presente solo in locale.
  if (l != null && r == null) {
    // Se localmente è un tombstone, propaghiamolo come tombstone remoto;
    // altrimenti è un record nuovo/locale da caricare sul cloud.
    return l.deleted ? MergeAction.writeRemoteTombstone : MergeAction.pushToRemote;
  }

  // Presente solo sul cloud.
  if (r != null && l == null) {
    // Se sul cloud è un tombstone e in locale non esiste, siamo già allineati.
    return r.deleted ? MergeAction.none : MergeAction.pullToLocal;
  }

  // Presente su entrambi i lati: vince il più recente.
  if (l != null && r != null) {
    final cmp = r.updatedAt.compareTo(l.updatedAt);

    if (cmp > 0) {
      // Remoto più recente.
      return r.deleted ? MergeAction.deleteLocal : MergeAction.pullToLocal;
    }
    if (cmp < 0) {
      // Locale più recente.
      return l.deleted
          ? MergeAction.writeRemoteTombstone
          : MergeAction.pushToRemote;
    }
    // Stesso timestamp: consideriamo i due lati allineati.
    return MergeAction.none;
  }

  return MergeAction.none;
}
