import 'package:flutter_test/flutter_test.dart';
import 'package:jiragantt/data/sync/markdown_io.dart';
import 'package:jiragantt/data/sync/sync_planner.dart';
import 'package:jiragantt/domain/wbs_row.dart';

WbsRow row(
  String key, {
  String summary = 'Task summary',
  String issueType = 'Task',
  String status = 'In Progress',
  String statusCategory = 'indeterminate',
  String? assignee,
  String? parent,
  int progress = 25,
  DateTime? start,
  DateTime? due,
}) {
  return WbsRow(
    key: key,
    projectKey: 'PROJ',
    summary: summary,
    issueType: issueType,
    status: status,
    statusCategory: statusCategory,
    progressPercent: progress,
    assigneeName: assignee,
    parentKey: parent,
    start: start ?? DateTime.utc(2026, 4, 1),
    due: due ?? DateTime.utc(2026, 5, 1),
    updatedRemote: DateTime.utc(2026, 4, 17),
  );
}

void main() {
  group('MarkdownIo', () {
    test('export produces meta comment and pipe table', () {
      final txt = MarkdownIo.exportString(
        rows: [row('PROJ-1', summary: 'first')],
        projectKey: 'PROJ',
        exportedAt: DateTime.utc(2026, 4, 17, 12),
        baseUrl: 'https://jira.example.com',
      );
      expect(txt.contains('jiragantt:meta projectKey=PROJ'), isTrue);
      expect(txt.contains('| Key |'), isTrue);
      expect(
          txt.contains('[PROJ-1](https://jira.example.com/browse/PROJ-1)'),
          isTrue);
    });

    test('done checkbox syncs with progress=100 and statusCategory=done', () {
      final r = row('PROJ-1',
          progress: 100, status: 'Done', statusCategory: 'done');
      final txt = MarkdownIo.exportString(
        rows: [r],
        projectKey: 'PROJ',
        exportedAt: DateTime.utc(2026, 4, 17),
        baseUrl: 'https://jira.example.com',
      );
      expect(txt.contains('[x]'), isTrue);
    });

    test('round-trip preserves rows with no field-level diffs', () {
      final original = [
        row('PROJ-1', summary: 'Epic A', issueType: 'Epic'),
        row('PROJ-2',
            summary: 'Story B',
            issueType: 'Story',
            parent: 'PROJ-1',
            assignee: 'alice'),
        row('PROJ-3',
            summary: 'Sub-task C',
            issueType: 'Sub-task',
            parent: 'PROJ-2',
            progress: 100,
            status: 'Done',
            statusCategory: 'done'),
      ];

      final txt = MarkdownIo.exportString(
        rows: original,
        projectKey: 'PROJ',
        exportedAt: DateTime.utc(2026, 4, 17, 12),
        baseUrl: 'https://jira.example.com',
      );
      final res = MarkdownIo.importString(txt);
      expect(res.projectKey, 'PROJ');
      expect(res.rows.length, original.length);

      final originalMap = {for (final r in original) r.key: r};
      final importedMap = {for (final r in res.rows) r.key: r};
      final plan = SyncPlanner.planImport(
        local: originalMap,
        incoming: importedMap,
        base: originalMap,
      );
      expect(plan.toUpdate, isEmpty,
          reason: 'unexpected diffs: ${plan.toUpdate.map((i) => i.changedFields)}');
      expect(plan.conflicts, isEmpty);
    });

    test('parses keys with bracket-link form', () {
      const md = '''
<!-- jiragantt:meta projectKey=PROJ exportedAt=2026-04-17T00:00:00Z -->
| Key | Summary | Type | Status | Start | Due | Progress | Assignee | Parent | Done |
|-----|---------|------|--------|-------|-----|----------|----------|--------|------|
| [PROJ-7](https://x/browse/PROJ-7) | hello | Task | To Do | 2026-04-01 | 2026-04-10 | 0% |  |  | [ ] |
''';
      final res = MarkdownIo.importString(md);
      expect(res.rows.length, 1);
      expect(res.rows.first.key, 'PROJ-7');
      expect(res.rows.first.summary, 'hello');
    });
  });
}
