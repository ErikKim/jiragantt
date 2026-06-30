import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';
// ignore: unused_import — keep the package linked so native sqlite3 ships.
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import '../domain/wbs_row.dart';
import 'portable_paths.dart';

part 'local_db.g.dart';

/// ── Tables (DDL mirrors ARCHITECTURE §4.2) ─────────────────────────────

class Issues extends Table {
  TextColumn get key => text()();
  TextColumn get projectKey => text().named('project_key')();
  TextColumn get summary => text()();
  TextColumn get issueType => text().named('issue_type')();
  TextColumn get status => text()();
  TextColumn get statusCategory => text().named('status_category')();
  TextColumn get priority => text().nullable()();
  TextColumn get startDate => text().named('start_date').nullable()();
  TextColumn get dueDate => text().named('due_date').nullable()();
  IntColumn get originalEstimateS =>
      integer().named('original_estimate_s').nullable()();
  IntColumn get progressPercent =>
      integer().named('progress_percent').withDefault(const Constant(0))();
  /// Sibling display order (0..n-1 within each parent_key bucket). Drag-
  /// reorder writes here; saveAll consumes orderDirtyParents to push the
  /// matching Agile rank updates. Default 0 so legacy DBs migrate cleanly
  /// (rows pulled from server still get re-stamped by fetchWbs).
  IntColumn get localOrder =>
      integer().named('local_order').withDefault(const Constant(0))();
  TextColumn get assigneeName => text().named('assignee_name').nullable()();
  TextColumn get assigneeDisplay => text().named('assignee_display').nullable()();
  TextColumn get parentKey => text().named('parent_key').nullable()();
  TextColumn get labelsJson =>
      text().named('labels_json').withDefault(const Constant('[]'))();
  TextColumn get updatedRemote => text().named('updated_remote')();
  TextColumn get updatedLocal => text().named('updated_local').nullable()();
  TextColumn get customFieldsJson =>
      text().named('custom_fields_json').withDefault(const Constant('{}'))();
  IntColumn get isDirty =>
      integer().named('is_dirty').withDefault(const Constant(0))();
  IntColumn get deletedLocal =>
      integer().named('deleted_local').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {key};
}

class ColumnsSchema extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get displayName => text().named('display_name')();
  TextColumn get jiraFieldId => text().named('jira_field_id')();
  TextColumn get columnType => text().named('column_type')();
  IntColumn get orderIndex => integer().named('order_index')();
  RealColumn get width => real().withDefault(const Constant(120.0))();
  IntColumn get visible => integer().withDefault(const Constant(1))();
}

class SyncLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ts => text()();
  TextColumn get direction => text()();
  TextColumn get target => text()();
  TextColumn get status => text()();
  TextColumn get detail => text().nullable()();
}

class IssueBaseSnapshot extends Table {
  TextColumn get key => text()();
  TextColumn get snapshotJson => text().named('snapshot_json')();
  TextColumn get pulledAt => text().named('pulled_at')();

  @override
  Set<Column> get primaryKey => {key};
}

class IssueLinks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get srcKey => text().named('src_key')();
  TextColumn get dstKey => text().named('dst_key')();
  TextColumn get linkType => text().named('link_type')();
}

@DriftDatabase(tables: [
  Issues,
  ColumnsSchema,
  SyncLog,
  IssueBaseSnapshot,
  IssueLinks,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.withExecutor(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Extra indexes (drift table declarations don't express these).
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_issues_parent ON issues(parent_key)');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_issues_project ON issues(project_key)');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_issues_dirty ON issues(is_dirty) WHERE is_dirty=1');
          await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS idx_issue_links_unique ON issue_links(src_key, dst_key, link_type)');
        },
        onUpgrade: (m, from, to) async {
          // v1 → v2: add issues.local_order so drag-reorder survives any
          // upsertIssue path (toggleDone / bulkUpdate / etc). Default 0 —
          // fetchWbs re-stamps positions on the next pull anyway.
          if (from < 2) {
            await m.addColumn(issues, issues.localOrder);
          }
        },
      );

  // ── DAO ──────────────────────────────────────────────────────────────

  Future<void> upsertIssue(WbsRow r, {bool markDirty = false}) async {
    final companion = _rowToIssueCompanion(r, markDirty: markDirty);
    await into(issues).insertOnConflictUpdate(companion);
  }

  Future<void> saveBaseSnapshot(WbsRow r) async {
    await into(issueBaseSnapshot).insertOnConflictUpdate(
      IssueBaseSnapshotCompanion.insert(
        key: r.key,
        snapshotJson: jsonEncode(_rowToJson(r)),
        pulledAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<void> recordLastPullAt(String projectKey, DateTime when) async {
    await into(syncLog).insert(SyncLogCompanion.insert(
      ts: when.toUtc().toIso8601String(),
      direction: 'pull_ts',
      target: 'jira',
      status: 'ok',
      detail: Value(projectKey),
    ));
  }

  Future<void> appendSyncLog({
    required String direction,
    required String target,
    required String status,
    String? detail,
  }) async {
    await into(syncLog).insert(SyncLogCompanion.insert(
      ts: DateTime.now().toUtc().toIso8601String(),
      direction: direction,
      target: target,
      status: status,
      detail: Value(detail),
    ));
  }

  Future<List<WbsRow>> dirtyIssues() async {
    final rows = await (select(issues)
          ..where((t) => t.isDirty.equals(1)))
        .get();
    return rows.map(_issueRowToWbs).toList();
  }

  Future<void> clearDirty(String key, {WbsRow? newRemote}) async {
    if (newRemote != null) {
      final companion = _rowToIssueCompanion(newRemote, markDirty: false);
      await (update(issues)..where((t) => t.key.equals(key))).write(companion);
    } else {
      await (update(issues)..where((t) => t.key.equals(key))).write(
        const IssuesCompanion(isDirty: Value(0)),
      );
    }
  }

  /// Persist sibling reorder by writing each `(key → localOrder)` pair
  /// without dirty-flagging the row. localOrder is a UI-only signal that
  /// rides on a separate `orderDirtyParents` channel; rank push to Jira
  /// happens in `saveAll`. We bypass the full row companion to avoid
  /// touching unrelated columns (e.g. assignee/labels) — only the
  /// `local_order` cell changes.
  Future<void> updateLocalOrders(Map<String, int> orders) async {
    if (orders.isEmpty) return;
    await batch((b) {
      for (final entry in orders.entries) {
        b.update(
          issues,
          IssuesCompanion(localOrder: Value(entry.value)),
          where: (t) => t.key.equals(entry.key),
        );
      }
    });
  }

  Future<List<WbsRow>> baseSnapshotsForProject(String projectKey) async {
    final snaps = await select(issueBaseSnapshot).get();
    final out = <WbsRow>[];
    for (final s in snaps) {
      try {
        final decoded = jsonDecode(s.snapshotJson) as Map<String, dynamic>;
        if ((decoded['projectKey'] as String?) != projectKey) continue;
        out.add(_jsonToRow(decoded));
      } catch (_) {
        // ignore corrupt snapshot
      }
    }
    return out;
  }

  Future<List<WbsRow>> issuesForProject(String projectKey) async {
    final rows = await (select(issues)
          ..where((t) => t.projectKey.equals(projectKey)))
        .get();
    return rows.map(_issueRowToWbs).toList();
  }

  // ── helpers ──────────────────────────────────────────────────────────

  static IssuesCompanion _rowToIssueCompanion(WbsRow r,
      {required bool markDirty}) {
    return IssuesCompanion.insert(
      key: r.key,
      projectKey: r.projectKey,
      summary: r.summary,
      issueType: r.issueType,
      status: r.status,
      statusCategory: r.statusCategory,
      priority: Value(r.priority),
      startDate: Value(_isoDate(r.start)),
      dueDate: Value(_isoDate(r.due)),
      originalEstimateS: Value(r.originalEstimateSec),
      progressPercent: Value(r.progressPercent),
      localOrder: Value(r.localOrder),
      assigneeName: Value(r.assigneeName),
      assigneeDisplay: Value(r.assigneeDisplay),
      parentKey: Value(r.parentKey),
      labelsJson: Value(jsonEncode(r.labels)),
      updatedRemote: r.updatedRemote.toUtc().toIso8601String(),
      updatedLocal: Value(r.updatedLocal?.toUtc().toIso8601String()),
      customFieldsJson: Value(jsonEncode(r.customFields)),
      isDirty: Value(markDirty ? 1 : (r.isDirty ? 1 : 0)),
      deletedLocal: Value(r.deletedLocal ? 1 : 0),
    );
  }

  static WbsRow _issueRowToWbs(Issue row) {
    return WbsRow(
      key: row.key,
      projectKey: row.projectKey,
      summary: row.summary,
      issueType: row.issueType,
      status: row.status,
      statusCategory: row.statusCategory,
      priority: row.priority,
      start: _parseDate(row.startDate),
      due: _parseDate(row.dueDate),
      originalEstimateSec: row.originalEstimateS,
      progressPercent: row.progressPercent,
      localOrder: row.localOrder,
      assigneeName: row.assigneeName,
      assigneeDisplay: row.assigneeDisplay,
      parentKey: row.parentKey,
      labels: _decodeStringList(row.labelsJson),
      updatedRemote: DateTime.tryParse(row.updatedRemote)?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedLocal: row.updatedLocal == null
          ? null
          : DateTime.tryParse(row.updatedLocal!)?.toLocal(),
      customFields: _decodeMap(row.customFieldsJson),
      isDirty: row.isDirty != 0,
      deletedLocal: row.deletedLocal != 0,
    );
  }

  static Map<String, dynamic> _rowToJson(WbsRow r) => {
        'key': r.key,
        'projectKey': r.projectKey,
        'summary': r.summary,
        'issueType': r.issueType,
        'status': r.status,
        'statusCategory': r.statusCategory,
        'priority': r.priority,
        'start': _isoDate(r.start),
        'due': _isoDate(r.due),
        'originalEstimateSec': r.originalEstimateSec,
        'progressPercent': r.progressPercent,
        'assigneeName': r.assigneeName,
        'assigneeDisplay': r.assigneeDisplay,
        'parentKey': r.parentKey,
        'labels': r.labels,
        'updatedRemote': r.updatedRemote.toUtc().toIso8601String(),
        'customFields': r.customFields,
      };

  static WbsRow _jsonToRow(Map<String, dynamic> j) => WbsRow(
        key: (j['key'] as String?) ?? '',
        projectKey: (j['projectKey'] as String?) ?? '',
        summary: (j['summary'] as String?) ?? '',
        issueType: (j['issueType'] as String?) ?? 'Task',
        status: (j['status'] as String?) ?? '',
        statusCategory: (j['statusCategory'] as String?) ?? 'new',
        priority: j['priority'] as String?,
        start: _parseDate(j['start'] as String?),
        due: _parseDate(j['due'] as String?),
        originalEstimateSec: (j['originalEstimateSec'] as num?)?.toInt(),
        progressPercent: (j['progressPercent'] as num?)?.toInt() ?? 0,
        assigneeName: j['assigneeName'] as String?,
        assigneeDisplay: j['assigneeDisplay'] as String?,
        parentKey: j['parentKey'] as String?,
        labels:
            ((j['labels'] as List?) ?? const []).map((e) => e.toString()).toList(),
        updatedRemote: DateTime.tryParse(j['updatedRemote'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        customFields: (j['customFields'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{},
      );

  static List<String> _decodeStringList(String s) {
    try {
      final d = jsonDecode(s);
      if (d is List) return d.map((e) => e.toString()).toList();
    } catch (_) {}
    return <String>[];
  }

  static Map<String, dynamic> _decodeMap(String s) {
    try {
      final d = jsonDecode(s);
      if (d is Map) return d.cast<String, dynamic>();
    } catch (_) {}
    return <String, dynamic>{};
  }

  static String? _isoDate(DateTime? d) {
    if (d == null) return null;
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static DateTime? _parseDate(String? s) {
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }
}

QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    // sqlite3_flutter_libs ensures a bundled sqlite3 is loaded on desktop;
    // we just point the temp directory next to our DB file for portability.
    final file = cacheDbFile();
    sqlite3.tempDirectory = file.parent.path;
    return NativeDatabase.createInBackground(file, logStatements: false);
  });
}
