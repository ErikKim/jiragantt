import 'package:flutter_test/flutter_test.dart';
import 'package:jiragantt/data/sync/sync_planner.dart';
import 'package:jiragantt/domain/wbs_row.dart';

WbsRow row(
  String key, {
  String summary = 's',
  String status = 'To Do',
  String statusCategory = 'new',
  int progress = 0,
  String? assignee,
  DateTime? start,
  DateTime? due,
}) {
  return WbsRow(
    key: key,
    projectKey: 'PROJ',
    summary: summary,
    issueType: 'Task',
    status: status,
    statusCategory: statusCategory,
    progressPercent: progress,
    assigneeName: assignee,
    start: start,
    due: due,
    updatedRemote: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  group('SyncPlanner.planPull', () {
    test('no changes anywhere → all noop', () {
      final base = {'A': row('A', summary: 'orig')};
      final local = {'A': row('A', summary: 'orig')};
      final remote = {'A': row('A', summary: 'orig')};

      final plan = SyncPlanner.planPull(
          base: base, local: local, remote: remote);
      expect(plan.isEmpty, isTrue);
      expect(plan.noops.length, 1);
    });

    test('remote-only change → update toward local', () {
      final base = {'A': row('A', summary: 'orig')};
      final local = {'A': row('A', summary: 'orig')};
      final remote = {'A': row('A', summary: 'changed')};

      final plan = SyncPlanner.planPull(
          base: base, local: local, remote: remote);
      expect(plan.toUpdate.length, 1);
      expect(plan.toUpdate.first.changedFields['summary'], 'changed');
      expect(plan.conflicts, isEmpty);
    });

    test('local-only change → update push', () {
      final base = {'A': row('A', summary: 'orig')};
      final local = {'A': row('A', summary: 'localchange')};
      final remote = {'A': row('A', summary: 'orig')};

      final plan = SyncPlanner.planPull(
          base: base, local: local, remote: remote);
      expect(plan.toUpdate.length, 1);
      expect(plan.conflicts, isEmpty);
    });

    test('both edited the SAME field with different values → conflict', () {
      final base = {'A': row('A', summary: 'orig', assignee: 'alice')};
      final local = {'A': row('A', summary: 'orig', assignee: 'bob')};
      final remote = {'A': row('A', summary: 'orig', assignee: 'carol')};

      final plan = SyncPlanner.planPull(
          base: base, local: local, remote: remote);
      expect(plan.conflicts.length, 1);
      final c = plan.conflicts.first;
      expect(c.conflictTuples.containsKey('assigneeName'), isTrue);
      final tuple = c.conflictTuples['assigneeName']!;
      expect(tuple['local'], 'bob');
      expect(tuple['remote'], 'carol');
      expect(tuple['base'], 'alice');
    });

    test('both edited DIFFERENT fields → clean merge update', () {
      final base = {'A': row('A', summary: 'orig', assignee: 'alice')};
      final local = {'A': row('A', summary: 'orig', assignee: 'bob')};
      final remote = {'A': row('A', summary: 'changed', assignee: 'alice')};

      final plan = SyncPlanner.planPull(
          base: base, local: local, remote: remote);
      expect(plan.conflicts, isEmpty);
      expect(plan.toUpdate.length, 1);
      final upd = plan.toUpdate.first;
      expect(upd.changedFields['summary'], 'changed');
      expect(upd.changedFields['assigneeName'], 'bob');
    });

    test('add (remote only)', () {
      final plan = SyncPlanner.planPull(
        base: const {},
        local: const {},
        remote: {'A': row('A')},
      );
      expect(plan.toAdd.length, 1);
    });

    test('delete (gone from remote)', () {
      final plan = SyncPlanner.planPull(
        base: {'A': row('A')},
        local: {'A': row('A')},
        remote: const {},
      );
      expect(plan.toDelete.length, 1);
    });
  });
}
