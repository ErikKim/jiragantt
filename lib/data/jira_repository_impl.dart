import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:jiragantt/config/app_config.dart' as cfg;
import 'package:jiragantt/data/jira_client.dart';
import 'package:jiragantt/data/jira_repository.dart' as repo;
import 'package:jiragantt/data/local_db.dart' as db;
import 'package:jiragantt/data/portable_paths.dart' as paths;
import 'package:jiragantt/data/sync/excel_io.dart';
import 'package:jiragantt/data/sync/markdown_io.dart';
import 'package:jiragantt/data/sync/sync_planner.dart';
import 'package:jiragantt/domain/wbs_row.dart';

/// Concrete [repo.JiraRepository] backed by [JiraClient] + [db.AppDatabase].
class JiraRepositoryImpl implements repo.JiraRepository {
  final JiraClient client;
  final db.AppDatabase database;
  final cfg.AppConfig config;

  JiraRepositoryImpl({
    required this.client,
    required this.database,
    required this.config,
  });

  // ── connection / metadata ──────────────────────────────────────────

  @override
  Future<repo.ConnectionCheckResult> checkConnection() async {
    try {
      final me = await client.ping();
      return repo.ConnectionCheckResult(
        ok: true,
        message: 'Connected as ${me['displayName'] ?? me['name'] ?? ''}',
        displayName:
            (me['displayName'] ?? me['name'])?.toString(),
      );
    } catch (e) {
      return repo.ConnectionCheckResult(ok: false, message: e.toString());
    }
  }

  @override
  Future<List<repo.JiraProjectSummary>> getProjects(
      {bool forceRefresh = false}) async {
    final raw = await client.getProjects();
    return raw
        .map((p) => repo.JiraProjectSummary(
              key: (p['key'] ?? '').toString(),
              name: (p['name'] ?? '').toString(),
              lead: (p['lead'] is Map)
                  ? (p['lead'] as Map)['displayName']?.toString()
                  : null,
            ))
        .toList();
  }

  @override
  Future<List<repo.JiraFieldMeta>> getFieldMetadata() async {
    final raw = await client.getFields();
    return raw
        .map((f) => repo.JiraFieldMeta(
              id: (f['id'] ?? '').toString(),
              name: (f['name'] ?? '').toString(),
              custom: f['custom'] == true,
              type: (f['schema'] is Map)
                  ? (f['schema'] as Map)['type']?.toString()
                  : null,
            ))
        .toList();
  }

  @override
  Future<List<repo.JiraUserSummary>> searchUsers(String query,
      {String? projectKey}) async {
    final raw = await client.searchUsers(
      query,
      projectKey: projectKey ?? config.projectKey,
    );
    return raw
        .map((u) => repo.JiraUserSummary(
              accountId: u['accountId']?.toString(),
              name: u['name']?.toString(),
              displayName: (u['displayName'] ?? u['name'] ?? '').toString(),
              email: u['emailAddress']?.toString(),
            ))
        .where((u) => u.displayName.isNotEmpty)
        .toList();
  }

  // ── pull ──────────────────────────────────────────────────────────

  @override
  Future<List<WbsRow>> fetchWbs(String projectKey) async {
    final fields = _pullFieldList().join(',');
    final remote = <WbsRow>[];
    var startAt = 0;
    String? nextPageToken;
    const page = 100;
    while (true) {
      final resp = await client.search(
        // Try to honor the Agile Rank field so siblings come back in the
        // user-set order; fall back to created if Rank is unavailable.
        jql: 'project = "$projectKey" ORDER BY Rank ASC, created ASC',
        startAt: startAt,
        maxResults: page,
        fields: fields,
        nextPageToken: nextPageToken,
      );
      for (final issue in resp.issues) {
        remote.add(jsonToWbsRow(issue, projectKey: projectKey));
      }
      if (resp.issues.isEmpty || !resp.hasMore) break;
      // v3 (Cloud) → cursor; v2 (DC) → offset
      if (resp.nextPageToken != null && resp.nextPageToken!.isNotEmpty) {
        nextPageToken = resp.nextPageToken;
      } else {
        startAt += resp.issues.length;
      }
    }

    // Stamp server rank order onto each row's `localOrder` so the
    // tree builder honors Jira's Agile rank when sorting siblings.
    // The JQL we send already orders by Rank ASC, so within each
    // sibling group the array index *is* the rank position.
    final perParentCursor = <String, int>{};
    for (var i = 0; i < remote.length; i++) {
      final p = remote[i].parentKey ?? '<root>';
      final pos = perParentCursor[p] ?? 0;
      perParentCursor[p] = pos + 1;
      remote[i] = remote[i].copyWith(localOrder: pos);
    }

    // Preserve any locally-dirty rows: their fields stay, only the
    // base snapshot is updated so the eventual push can compute a
    // correct 3-way diff. Returned list to the UI is the merged view.
    final dirtyByKey = {
      for (final r in await database.dirtyIssues())
        if (r.projectKey == projectKey) r.key: r,
    };
    final merged = <WbsRow>[];
    for (final r in remote) {
      final localDirty = dirtyByKey[r.key];
      if (localDirty == null) {
        await database.upsertIssue(r);
        merged.add(r);
      } else {
        // Keep dirty row visible but adopt the freshly-stamped
        // localOrder so the user's row sits in its true server slot.
        final synced = localDirty.copyWith(localOrder: r.localOrder);
        merged.add(synced);
      }
      await database.saveBaseSnapshot(r);
    }
    // Locally-dirty rows that no longer exist remotely (deleted upstream)
    // should still appear so the user can decide. They're already in the
    // database; surface them in the result.
    final remoteKeys = remote.map((r) => r.key).toSet();
    for (final entry in dirtyByKey.entries) {
      if (!remoteKeys.contains(entry.key)) merged.add(entry.value);
    }
    await database.recordLastPullAt(projectKey, DateTime.now().toUtc());
    await database.appendSyncLog(
      direction: 'pull',
      target: 'jira',
      status: 'ok',
      detail:
          'project=$projectKey remote=${remote.length} keptDirty=${dirtyByKey.length}',
    );
    return merged;
  }

  @override
  Future<WbsRow?> getIssue(String key) async {
    final cached = await database.issuesForProject(config.projectKey ?? '');
    for (final r in cached) {
      if (r.key == key) return r;
    }
    try {
      final j = await client.getIssue(key);
      return jsonToWbsRow(j, projectKey: config.projectKey ?? '');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateIssue(String key, Map<String, dynamic> fields) async {
    final rows = await database.issuesForProject(config.projectKey ?? '');
    final match = rows.where((r) => r.key == key).toList();
    if (match.isEmpty) return;
    final current = match.first;
    final patched = current.copyWith(
      summary: fields['summary'] as String? ?? current.summary,
      due: fields.containsKey('duedate')
          ? _parseDate(fields['duedate']?.toString())
          : current.due,
      start: fields.containsKey('start')
          ? _parseDate(fields['start']?.toString())
          : current.start,
      assigneeName:
          fields.containsKey('assignee') ? fields['assignee'] as String? : current.assigneeName,
      isDirty: true,
      updatedLocal: DateTime.now(),
    );
    await database.upsertIssue(patched, markDirty: true);
  }

  @override
  Future<void> setIssueDone(String key, bool done) async {
    // Local-only: dirty-flag the row. Server transition runs at
    // pushDirty time so the user can stack many edits and push once.
    final rows = await database.issuesForProject(config.projectKey ?? '');
    final match = rows.where((r) => r.key == key).toList();
    if (match.isEmpty) return;
    final current = match.first;
    final patched = current.copyWith(
      statusCategory: done ? 'done' : 'new',
      status: done ? 'Done' : 'To Do',
      progressPercent: done ? 100 : 0,
      isDirty: true,
      updatedLocal: DateTime.now(),
    );
    await database.upsertIssue(patched, markDirty: true);
  }

  // ── plan / apply / push ───────────────────────────────────────────

  @override
  Future<SyncPlan> planPush() async {
    final projectKey = config.projectKey;
    if (projectKey == null || projectKey.isEmpty) {
      return const SyncPlan([]);
    }
    final base = {
      for (final r in await database.baseSnapshotsForProject(projectKey))
        r.key: r,
    };
    final local = {
      for (final r in await database.issuesForProject(projectKey)) r.key: r,
    };

    // Re-fetch dirty keys from remote to detect concurrent edits.
    final dirtyKeys = local.values.where((r) => r.isDirty).map((r) => r.key);
    final remote = <String, WbsRow>{...base};
    for (final k in dirtyKeys) {
      try {
        final j = await client.getIssue(k);
        remote[k] = jsonToWbsRow(j, projectKey: projectKey);
      } catch (_) {
        // keep base value
      }
    }
    return SyncPlanner.planPull(base: base, local: local, remote: remote);
  }

  @override
  Future<void> applyPlan(SyncPlan plan) async {
    final projectKey = config.projectKey ?? '';
    for (final item in plan.items) {
      switch (item.action) {
        case SyncAction.add:
        case SyncAction.update:
        case SyncAction.conflict:
          if (item.key == null) continue;
          final row = _fieldMapToRow(item.after, item.key!, projectKey);
          await database.upsertIssue(row, markDirty: true);
          break;
        case SyncAction.delete:
          if (item.key == null) continue;
          final existing = await database.issuesForProject(projectKey);
          final match = existing.where((r) => r.key == item.key).toList();
          if (match.isEmpty) continue;
          final patched = match.first.copyWith(
            deletedLocal: true,
            isDirty: true,
            updatedLocal: DateTime.now(),
          );
          await database.upsertIssue(patched, markDirty: true);
          break;
        case SyncAction.noop:
          break;
      }
    }
  }

  @override
  Future<List<repo.PushResult>> pushDirty() async {
    final dirty = await database.dirtyIssues();
    final baseSnapshots = {
      for (final r in await database.baseSnapshotsForProject(
          config.projectKey ?? ''))
        r.key: r,
    };
    final results = <repo.PushResult>[];
    for (final row in dirty) {
      try {
        // 1. Field edits (everything except status) via editIssue.
        final fields = wbsRowToJiraFields(row);
        await client.editIssue(row.key, fields);

        // 2. Status transition only if statusCategory changed vs base.
        //    Jira disallows direct `status` field edits — use transitions.
        final base = baseSnapshots[row.key];
        if (base != null && base.statusCategory != row.statusCategory) {
          await _transitionToCategory(row.key, row.statusCategory);
        }

        final fresh = await client.getIssue(row.key);
        final updated = jsonToWbsRow(fresh, projectKey: row.projectKey);
        await database.clearDirty(row.key, newRemote: updated);
        await database.saveBaseSnapshot(updated);
        await database.appendSyncLog(
          direction: 'push',
          target: 'jira',
          status: 'ok',
          detail: 'key=${row.key}',
        );
        results.add(repo.PushResult.ok(row.key, fresh));
      } catch (e) {
        await database.appendSyncLog(
          direction: 'push',
          target: 'jira',
          status: 'error',
          detail: 'key=${row.key} err=$e',
        );
        // Revert the failed row to its last known server state so the
        // UI is consistent and the user has a clean baseline to retry
        // from. The error reason is surfaced via the SnackBar in the
        // caller. (This matches Jira's "rejected edit → restore base"
        // expectation — e.g. parent dates following children.)
        final base = baseSnapshots[row.key];
        if (base != null) {
          await database.upsertIssue(
            base.copyWith(isDirty: false, updatedLocal: null),
          );
        } else {
          // No base — drop dirty flag so it doesn't pollute the diff.
          await database.clearDirty(row.key);
        }
        results.add(repo.PushResult.fail(row.key, e));
      }
    }
    return results;
  }

  /// Pick the first transition whose target [statusCategory] matches.
  /// Silently no-ops when no matching transition exists (project schema
  /// may not allow Done from current state — surfaced via push log).
  Future<void> _transitionToCategory(
      String key, String targetCategory) async {
    final transitions = await client.getTransitions(key);
    Map<String, dynamic>? target;
    for (final t in transitions) {
      final cat = ((t['to'] as Map?)?['statusCategory'] as Map?)?['key'];
      if (cat?.toString() == targetCategory) {
        target = t;
        break;
      }
    }
    final id = target?['id']?.toString();
    if (id != null && id.isNotEmpty) {
      await client.transitionIssue(key, id);
    }
  }

  @override
  Future<void> rankIssues({
    required List<String> keys,
    String? rankBeforeIssue,
    String? rankAfterIssue,
  }) async {
    await client.rankIssues(
      keys: keys,
      rankBeforeIssue: rankBeforeIssue,
      rankAfterIssue: rankAfterIssue,
    );
  }

  @override
  Future<WbsRow> createIssue(Map<String, dynamic> fields) async {
    final projectKey = config.projectKey ?? '';
    // Project handle is required even if caller forgot it.
    final body = <String, dynamic>{
      ...fields,
      'project': {'key': projectKey},
    };
    final created = await client.createIssue(body);
    final key = created['key']?.toString() ?? '';
    if (key.isEmpty) {
      throw StateError('createIssue returned no key: $created');
    }
    final fresh = await client.getIssue(key);
    final row = jsonToWbsRow(fresh, projectKey: projectKey);
    await database.upsertIssue(row);
    await database.saveBaseSnapshot(row);
    await database.appendSyncLog(
      direction: 'create',
      target: 'jira',
      status: 'ok',
      detail: 'key=$key',
    );
    return row;
  }

  @override
  Future<List<WbsRow>> bulkUpdate(
      List<String> keys, Map<String, dynamic> patch) async {
    final projectKey = config.projectKey ?? '';
    final all = await database.issuesForProject(projectKey);
    final touched = <WbsRow>[];
    for (final r in all) {
      if (!keys.contains(r.key)) continue;
      final patched = r.copyWith(
        summary: patch['summary'] as String?,
        status: patch['status'] as String?,
        statusCategory: patch['statusCategory'] as String?,
        priority: patch['priority'] as String?,
        issueType: patch['issueType'] as String?,
        assigneeName: patch['assigneeName'] as String?,
        assigneeDisplay: patch['assigneeDisplay'] as String?,
        start: patch['start'] as DateTime?,
        due: patch['due'] as DateTime?,
        progressPercent: (patch['statusCategory'] == 'done')
            ? 100
            : (patch['statusCategory'] == 'new' ? 0 : null),
        isDirty: true,
        updatedLocal: DateTime.now(),
      );
      await database.upsertIssue(patched, markDirty: true);
      touched.add(patched);
    }
    return touched;
  }

  @override
  Future<void> discardLocal() async {
    final projectKey = config.projectKey ?? '';
    final dirty = await database.dirtyIssues();
    final base = {
      for (final r in await database.baseSnapshotsForProject(projectKey))
        r.key: r,
    };
    for (final row in dirty) {
      final snap = base[row.key];
      if (snap != null) {
        // Restore base snapshot with isDirty=0 so it's a clean revert.
        final reverted = snap.copyWith(
          isDirty: false,
          updatedLocal: null,
        );
        await database.upsertIssue(reverted);
      } else {
        // No base (locally added row that was never on server) — drop dirty.
        await database.clearDirty(row.key);
      }
    }
    await database.appendSyncLog(
      direction: 'discard',
      target: 'local',
      status: 'ok',
      detail: 'project=$projectKey count=${dirty.length}',
    );
  }

  // ── import / export ───────────────────────────────────────────────

  @override
  Future<String> exportFile(
      {required String format, String? outputPath}) async {
    final projectKey = config.projectKey ?? '';
    final rows = await database.issuesForProject(projectKey);
    final now = DateTime.now();
    final resolvedPath = outputPath ?? _defaultExportPath(projectKey, format, now);
    final customCols = config.customColumns
        .map((c) =>
            ExcelCustomColumn(displayName: c.displayName, jiraFieldId: c.jiraFieldId))
        .toList();
    if (format == 'xlsx') {
      await ExcelIo.exportFile(
        path: resolvedPath,
        rows: rows,
        meta: ExcelMeta(
          projectKey: projectKey,
          exportedAt: now,
          appVersion: kExcelAppVersion,
          fieldMappingHash: _fieldMappingHash(),
        ),
        customColumns: customCols,
      );
    } else if (format == 'md') {
      await MarkdownIo.exportFile(
        path: resolvedPath,
        rows: rows,
        projectKey: projectKey,
        exportedAt: now,
        baseUrl: config.baseUrl,
      );
    } else {
      throw ArgumentError('Unsupported export format: $format');
    }
    await database.appendSyncLog(
      direction: 'export',
      target: format,
      status: 'ok',
      detail: resolvedPath,
    );
    return resolvedPath;
  }

  @override
  Future<SyncPlan> importFilePlan(String filePath) async {
    final projectKey = config.projectKey ?? '';
    final ext = filePath.toLowerCase().split('.').last;
    List<WbsRow> incoming;
    if (ext == 'xlsx') {
      final customCols = config.customColumns
          .map((c) => ExcelCustomColumn(
              displayName: c.displayName, jiraFieldId: c.jiraFieldId))
          .toList();
      final result = await ExcelIo.importFile(
        filePath,
        customColumns: customCols,
        defaultProjectKey: projectKey,
      );
      incoming = [...result.updatedRows, ...result.addedRows];
    } else if (ext == 'md') {
      final result =
          await MarkdownIo.importFile(filePath, defaultProjectKey: projectKey);
      incoming = result.rows;
    } else {
      throw ArgumentError('Unsupported import format: .$ext');
    }

    final localRows = await database.issuesForProject(projectKey);
    final baseRows = await database.baseSnapshotsForProject(projectKey);
    return SyncPlanner.planImport(
      local: {for (final r in localRows) r.key: r},
      incoming: {for (final r in incoming) r.key: r},
      base: {for (final r in baseRows) r.key: r},
    );
  }

  // ── JSON ↔ WbsRow ─────────────────────────────────────────────────

  List<String> _pullFieldList() {
    final standard = <String>[
      'summary',
      'issuetype',
      'status',
      'priority',
      'duedate',
      'timeoriginalestimate',
      'aggregateprogress',
      'assignee',
      'reporter',
      'parent',
      'labels',
      'updated',
      'description',
    ];
    final mapping = config.fieldMapping;
    final extras = <String>[
      mapping.startDate,
      mapping.epicLink,
      ...config.customColumns.map((c) => c.jiraFieldId),
    ].where((s) => s.isNotEmpty).toSet();
    return [...standard, ...extras];
  }

  WbsRow jsonToWbsRow(Map<String, dynamic> issue,
      {required String projectKey}) {
    final fields =
        (issue['fields'] as Map?)?.cast<String, dynamic>() ?? const {};
    final mapping = config.fieldMapping;

    final status = (fields['status'] as Map?) ?? const {};
    final statusName = (status['name'] ?? '').toString();
    final statusCategory =
        ((status['statusCategory'] as Map?)?['key'] ?? 'new').toString();
    final issueTypeMap = (fields['issuetype'] as Map?) ?? const {};
    final issueType = (issueTypeMap['name'] ?? 'Task').toString();
    final issueTypeIconUrl = issueTypeMap['iconUrl']?.toString();
    final priority = (fields['priority'] as Map?)?['name']?.toString();
    final assignee = fields['assignee'];
    // Cloud responses do not include `assignee.name` — only `accountId` works
    // as a stable write-back identifier. DC/Server keeps the legacy `name`
    // field, so branch by client.isCloud to stash the right ID flavor in the
    // row.assigneeName slot. Otherwise jsonToWbsRow stamps null and the next
    // pushDirty cycle silently unassigns the issue (HARNESS_BUGFIX H1).
    final assigneeName = (assignee is Map)
        ? (client.isCloud
            ? assignee['accountId']?.toString()
            : assignee['name']?.toString())
        : null;
    final assigneeDisplay =
        (assignee is Map) ? assignee['displayName']?.toString() : null;
    final parent = fields['parent'];
    final parentKey = (parent is Map) ? parent['key']?.toString() : null;
    final epicLink = mapping.epicLink.isEmpty
        ? null
        : fields[mapping.epicLink]?.toString();

    final start = mapping.startDate.isEmpty
        ? null
        : _parseDate(fields[mapping.startDate]?.toString());
    final due = _parseDate(fields['duedate']?.toString());
    final estimate = (fields['timeoriginalestimate'] as num?)?.toInt();
    final progress = (((fields['aggregateprogress'] as Map?)?['percent']
                as num?) ??
            0)
        .toInt();
    final updated = _parseDateTime(fields['updated']?.toString()) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    final labels = ((fields['labels'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();

    final customFields = <String, dynamic>{};
    for (final c in config.customColumns) {
      if (fields.containsKey(c.jiraFieldId)) {
        customFields[c.jiraFieldId] = fields[c.jiraFieldId];
      }
    }

    return WbsRow(
      key: issue['key']?.toString() ?? '',
      projectKey: projectKey,
      summary: fields['summary']?.toString() ?? '',
      issueType: issueType,
      status: statusName,
      statusCategory: statusCategory,
      priority: priority,
      start: start,
      due: due,
      originalEstimateSec: estimate,
      progressPercent: progress.clamp(0, 100),
      assigneeName: assigneeName,
      assigneeDisplay: assigneeDisplay,
      parentKey: parentKey ?? epicLink,
      issueTypeIconUrl: issueTypeIconUrl,
      labels: labels,
      updatedRemote: updated,
      customFields: customFields,
    );
  }

  Map<String, dynamic> wbsRowToJiraFields(WbsRow row) {
    final mapping = config.fieldMapping;
    final fields = <String, dynamic>{
      'summary': row.summary,
      'duedate': _isoDate(row.due),
      'labels': row.labels,
    };
    if (row.priority != null) {
      fields['priority'] = {'name': row.priority};
    }
    if (row.assigneeName != null) {
      // Cloud requires `accountId`; DC/Server uses legacy `name`. We
      // stash either flavor into row.assigneeName at edit time, then
      // route based on the live client deployment.
      fields['assignee'] = client.isCloud
          ? {'accountId': row.assigneeName}
          : {'name': row.assigneeName};
    } else {
      // explicit unassign: send null so Jira clears the field
      fields['assignee'] = null;
    }
    if (row.originalEstimateSec != null) {
      fields['timetracking'] = {
        'originalEstimate': '${row.originalEstimateSec! ~/ 60}m'
      };
    }
    if (mapping.startDate.isNotEmpty) {
      fields[mapping.startDate] = _isoDate(row.start);
    }
    if (row.parentKey != null) {
      if (row.issueType.toLowerCase() == 'sub-task') {
        fields['parent'] = {'key': row.parentKey};
      } else if (mapping.epicLink.isNotEmpty) {
        fields[mapping.epicLink] = row.parentKey;
      }
    }
    for (final entry in row.customFields.entries) {
      fields[entry.key] = entry.value;
    }
    return fields;
  }

  // ── helpers ──────────────────────────────────────────────────────

  WbsRow _fieldMapToRow(
      Map<String, dynamic> after, String key, String projectKey) {
    return WbsRow(
      key: key,
      projectKey: projectKey,
      summary: (after['summary'] as String?) ?? '',
      issueType: (after['issueType'] as String?) ?? 'Task',
      status: (after['status'] as String?) ?? '',
      statusCategory: (after['statusCategory'] as String?) ?? 'new',
      priority: after['priority'] as String?,
      start: _parseDate(after['start'] as String?),
      due: _parseDate(after['due'] as String?),
      originalEstimateSec: (after['originalEstimateSec'] as num?)?.toInt(),
      progressPercent: (after['progressPercent'] as num?)?.toInt() ?? 0,
      assigneeName: after['assigneeName'] as String?,
      parentKey: after['parentKey'] as String?,
      labels: ((after['labels'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      updatedRemote: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedLocal: DateTime.now(),
      customFields: (after['customFields'] as Map?)?.cast<String, dynamic>() ??
          <String, dynamic>{},
      isDirty: true,
    );
  }

  String _defaultExportPath(String projectKey, String format, DateTime at) {
    final y = at.year.toString().padLeft(4, '0');
    final m = at.month.toString().padLeft(2, '0');
    final d = at.day.toString().padLeft(2, '0');
    final dir = paths.exportsDir();
    return '${dir.path}${Platform.pathSeparator}${projectKey}_$y$m$d.$format';
  }

  String _fieldMappingHash() {
    final digest = sha1.convert(
        utf8.encode(jsonEncode(config.fieldMapping.toJson())));
    return digest.toString().substring(0, 12);
  }

  DateTime? _parseDateTime(String? s) {
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  DateTime? _parseDate(String? s) {
    if (s == null || s.isEmpty) return null;
    if (s.length >= 10) {
      return DateTime.tryParse(s.substring(0, 10));
    }
    return DateTime.tryParse(s);
  }

  String? _isoDate(DateTime? d) {
    if (d == null) return null;
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$y-$m-$dd';
  }
}
