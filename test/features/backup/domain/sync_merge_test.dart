import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/backup/domain/sync_merge.dart';

void main() {
  // Helper per costruire metadati in modo conciso.
  SyncMeta meta(DateTime updatedAt, {bool deleted = false}) =>
      (updatedAt: updatedAt, deleted: deleted);

  final t0 = DateTime(2024, 1, 1);
  final t1 = DateTime(2024, 6, 1);
  final t2 = DateTime(2024, 12, 1);

  group('computeMergeActions', () {
    test('record presente solo in locale (vivo) -> push su cloud', () {
      final actions = computeMergeActions(
        local: {'a': meta(t1)},
        remote: {},
      );
      expect(actions, {'a': MergeAction.pushToRemote});
    });

    test('record presente solo sul cloud (vivo) -> pull in locale', () {
      final actions = computeMergeActions(
        local: {},
        remote: {'a': meta(t1)},
      );
      expect(actions, {'a': MergeAction.pullToLocal});
    });

    test('tombstone solo sul cloud e assente in locale -> nessuna azione', () {
      final actions = computeMergeActions(
        local: {},
        remote: {'a': meta(t1, deleted: true)},
      );
      expect(actions, isEmpty);
    });

    test('tombstone solo in locale -> propaga tombstone sul cloud', () {
      final actions = computeMergeActions(
        local: {'a': meta(t1, deleted: true)},
        remote: {},
      );
      expect(actions, {'a': MergeAction.writeRemoteTombstone});
    });

    test('remoto più recente e vivo -> pull in locale', () {
      final actions = computeMergeActions(
        local: {'a': meta(t0)},
        remote: {'a': meta(t2)},
      );
      expect(actions, {'a': MergeAction.pullToLocal});
    });

    test('locale più recente e vivo -> push su cloud', () {
      final actions = computeMergeActions(
        local: {'a': meta(t2)},
        remote: {'a': meta(t0)},
      );
      expect(actions, {'a': MergeAction.pushToRemote});
    });

    test('tombstone remoto più recente -> cancella in locale', () {
      final actions = computeMergeActions(
        local: {'a': meta(t0)},
        remote: {'a': meta(t2, deleted: true)},
      );
      expect(actions, {'a': MergeAction.deleteLocal});
    });

    test('un record cancellato offline NON deve resuscitare', () {
      // Locale: cancellato di recente (t2). Cloud: ancora vivo con dato vecchio (t1).
      final actions = computeMergeActions(
        local: {'a': meta(t2, deleted: true)},
        remote: {'a': meta(t1)},
      );
      // Il tombstone locale è più recente: deve essere propagato al cloud,
      // NON deve essere sovrascritto dalla versione viva più vecchia.
      expect(actions, {'a': MergeAction.writeRemoteTombstone});
    });

    test('stesso timestamp -> nessuna azione (già allineati)', () {
      final actions = computeMergeActions(
        local: {'a': meta(t1)},
        remote: {'a': meta(t1)},
      );
      expect(actions, isEmpty);
    });

    test('merge misto su più record', () {
      final actions = computeMergeActions(
        local: {
          'only_local': meta(t1),
          'newer_local': meta(t2),
          'deleted_local': meta(t2, deleted: true),
          'same': meta(t1),
        },
        remote: {
          'only_remote': meta(t1),
          'newer_local': meta(t0),
          'deleted_local': meta(t1),
          'same': meta(t1),
        },
      );

      expect(actions['only_local'], MergeAction.pushToRemote);
      expect(actions['only_remote'], MergeAction.pullToLocal);
      expect(actions['newer_local'], MergeAction.pushToRemote);
      expect(actions['deleted_local'], MergeAction.writeRemoteTombstone);
      expect(actions.containsKey('same'), isFalse);
    });
  });
}
