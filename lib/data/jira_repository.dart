import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/sync_plan.dart';
import '../domain/wbs_row.dart';

/// Result of a connection-test call.
class ConnectionCheckResult {
  final bool ok;
  final String message;
  final String? displayName;
  ConnectionCheckResult({required this.ok, required this.message, this.displayName});
}

/// Lightweight project summary for the project picker.
class JiraProjectSummary {
  final String key;
  final String name;
  final String? lead;
  JiraProjectSummary({required this.key, required this.name, this.lead});
}

/// Jira field metadata returned by `/rest/api/2/field`.
class JiraFieldMeta {
  final String id;
  final String name;
  final bool custom;
  final String? type;
  JiraFieldMeta({required this.id, required this.name, required this.custom, this.type});
}

/// User suggestion for the assignee picker. `accountId` is what Cloud
/// requires when writing assignee back; DC uses `name` (legacy username).
class JiraUserSummary {
  final String? accountId;
  final String? name;
  final String displayName;
  final String? email;
  JiraUserSummary({
    this.accountId,
    this.name,
    required this.displayName,
    this.email,
  });
  /// The string we stash into [WbsRow.assigneeName] — accountId on
  /// Cloud, name on DC. Repository writes back via the matching
  /// `assignee: {…}` shape at push time.
  String get writeBackId => accountId ?? name ?? '';
}

/// Result of a per-issue push attempt.
class PushResult {
  final String key;
  final bool ok;
  final Object? error;
  final Map<String, dynamic>? newRemote;
  PushResult.ok(this.key, this.newRemote)
      : ok = true,
        error = null;
  PushResult.fail(this.key, this.error)
      : ok = false,
        newRemote = null;
}

/// Abstract contract between UI and the concrete sync implementation.
abstract class JiraRepository {
  Future<ConnectionCheckResult> checkConnection();

  Future<List<JiraProjectSummary>> getProjects({bool forceRefresh = false});

  Future<List<JiraFieldMeta>> getFieldMetadata();

  /// User search for assignee picker autocomplete. When [projectKey] is
  /// provided we narrow to assignable members of that project, which
  /// also unlocks empty-query suggestions ("show me everyone now").
  Future<List<JiraUserSummary>> searchUsers(String query, {String? projectKey});

  /// Pull full WBS for the currently configured project. Persists to local
  /// cache; returns fresh rows.
  Future<List<WbsRow>> fetchWbs(String projectKey);

  Future<WbsRow?> getIssue(String key);

  /// Partial update — writes to local cache with `is_dirty=1`. Does not push.
  Future<void> updateIssue(String key, Map<String, dynamic> fields);

  Future<void> setIssueDone(String key, bool done);

  /// Compute a dry-run push plan (3-way merge between base snapshot, local
  /// cache, and remote state). May refresh remote snapshots as needed.
  Future<SyncPlan> planPush();

  /// Materialise [plan] into the local cache (add/update/delete). Marks
  /// updates dirty so that [pushDirty] can flush them. Callers typically
  /// invoke [planPush]/[importFilePlan] to obtain the plan first.
  Future<void> applyPlan(SyncPlan plan);

  /// Push every locally-dirty issue to Jira. Returns per-issue outcomes.
  Future<List<PushResult>> pushDirty();

  /// Revert every locally-dirty row to its base snapshot (the value last
  /// pulled from Jira). Clears `is_dirty` flags. Used by the
  /// "Discard local changes" path on startup or app exit.
  Future<void> discardLocal();

  /// Export current WBS to a file (xlsx | md). Returns absolute path.
  Future<String> exportFile({required String format, String? outputPath});

  /// Parse a file into a dry-run sync plan. No local writes yet; callers
  /// preview first then invoke [applyPlan] to commit.
  Future<SyncPlan> importFilePlan(String filePath);

  /// Apply [patch] to every issue in [keys] and dirty-flag each one.
  /// Pure local op — push happens at [pushDirty]. Returns the updated
  /// rows so the caller can refresh state in one shot.
  Future<List<WbsRow>> bulkUpdate(List<String> keys, Map<String, dynamic> patch);

  /// Create a new issue server-side. Returns the freshly-fetched row
  /// (clean, not dirty). [fields] is the raw Jira `fields` map.
  Future<WbsRow> createIssue(Map<String, dynamic> fields);

  /// Persist a manual sibling reorder via the Jira Agile rank API.
  /// Throws on instances without a Scrum/Kanban board.
  Future<void> rankIssues({
    required List<String> keys,
    String? rankBeforeIssue,
    String? rankAfterIssue,
  });
}

/// Mock stub so the app compiles and UI runs before a real impl is wired.
class JiraRepositoryMock implements JiraRepository {
  final List<WbsRow> _rows;
  JiraRepositoryMock() : _rows = _seed();

  static List<WbsRow> _seed() {
    final now = DateTime.now();
    DateTime d(int offset) => DateTime(now.year, now.month, now.day + offset);
    return [
      WbsRow(
        key: 'DEMO-1',
        projectKey: 'DEMO',
        summary: 'Project kickoff',
        issueType: 'Epic',
        status: 'In Progress',
        statusCategory: 'indeterminate',
        start: d(-3),
        due: d(10),
        progressPercent: 30,
        assigneeDisplay: 'Erik Kim',
        assigneeName: 'erik',
        updatedRemote: now,
      ),
      WbsRow(
        key: 'DEMO-2',
        projectKey: 'DEMO',
        summary: 'Requirements gathering',
        issueType: 'Story',
        status: 'Done',
        statusCategory: 'done',
        parentKey: 'DEMO-1',
        start: d(-3),
        due: d(0),
        progressPercent: 100,
        updatedRemote: now,
      ),
      WbsRow(
        key: 'DEMO-3',
        projectKey: 'DEMO',
        summary: 'Implement sync engine',
        issueType: 'Story',
        status: 'To Do',
        statusCategory: 'new',
        parentKey: 'DEMO-1',
        start: d(1),
        due: d(7),
        progressPercent: 0,
        updatedRemote: now,
      ),
      WbsRow(
        key: 'DEMO-4',
        projectKey: 'DEMO',
        summary: 'Write REST client',
        issueType: 'Sub-task',
        status: 'To Do',
        statusCategory: 'new',
        parentKey: 'DEMO-3',
        start: d(1),
        due: d(3),
        updatedRemote: now,
      ),
      WbsRow(
        key: 'DEMO-5',
        projectKey: 'DEMO',
        summary: 'Write 3-way merge',
        issueType: 'Sub-task',
        status: 'To Do',
        statusCategory: 'new',
        parentKey: 'DEMO-3',
        start: d(3),
        due: d(7),
        updatedRemote: now,
      ),
    ];
  }

  @override
  Future<ConnectionCheckResult> checkConnection() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return ConnectionCheckResult(
      ok: true,
      message: 'Mock connection OK (no real Jira call).',
      displayName: 'Mock User',
    );
  }

  @override
  Future<List<JiraProjectSummary>> getProjects({bool forceRefresh = false}) async {
    return [JiraProjectSummary(key: 'DEMO', name: 'Demo Project')];
  }

  @override
  Future<List<JiraFieldMeta>> getFieldMetadata() async {
    return [
      JiraFieldMeta(id: 'summary', name: 'Summary', custom: false, type: 'string'),
      JiraFieldMeta(id: 'duedate', name: 'Due date', custom: false, type: 'date'),
      JiraFieldMeta(
          id: 'customfield_10015', name: 'Start date', custom: true, type: 'date'),
      JiraFieldMeta(
          id: 'customfield_10008', name: 'Epic Link', custom: true, type: 'string'),
    ];
  }

  @override
  Future<List<JiraUserSummary>> searchUsers(String query,
      {String? projectKey}) async {
    return [
      JiraUserSummary(
          accountId: 'mock-account',
          displayName: 'Mock User',
          email: 'mock@example.com'),
    ];
  }

  @override
  Future<List<WbsRow>> fetchWbs(String projectKey) async {
    return _rows.where((r) => r.projectKey == projectKey).toList();
  }

  @override
  Future<WbsRow?> getIssue(String key) async {
    try {
      return _rows.firstWhere((r) => r.key == key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateIssue(String key, Map<String, dynamic> fields) async {
    final i = _rows.indexWhere((r) => r.key == key);
    if (i < 0) return;
    final r = _rows[i];
    if (fields.containsKey('summary')) r.summary = fields['summary'] as String;
    if (fields.containsKey('duedate')) {
      r.due = fields['duedate'] == null
          ? null
          : DateTime.tryParse(fields['duedate'] as String);
    }
    if (fields.containsKey('start')) {
      r.start = fields['start'] == null
          ? null
          : DateTime.tryParse(fields['start'] as String);
    }
    if (fields.containsKey('assignee')) {
      r.assigneeName = fields['assignee'] as String?;
    }
    r.isDirty = true;
    r.updatedLocal = DateTime.now();
  }

  @override
  Future<void> setIssueDone(String key, bool done) async {
    final r = await getIssue(key);
    if (r == null) return;
    r.statusCategory = done ? 'done' : 'new';
    r.status = done ? 'Done' : 'To Do';
    r.progressPercent = done ? 100 : 0;
    r.isDirty = true;
  }

  @override
  Future<SyncPlan> planPush() async => const SyncPlan([]);

  @override
  Future<void> applyPlan(SyncPlan plan) async {}

  @override
  Future<List<PushResult>> pushDirty() async {
    final results = <PushResult>[];
    for (final r in _rows.where((r) => r.isDirty)) {
      results.add(PushResult.ok(r.key, null));
      r.isDirty = false;
    }
    return results;
  }

  @override
  Future<void> discardLocal() async {
    for (final r in _rows) {
      r.isDirty = false;
    }
  }

  @override
  Future<void> rankIssues({
    required List<String> keys,
    String? rankBeforeIssue,
    String? rankAfterIssue,
  }) async {
    // mock no-op
  }

  @override
  Future<WbsRow> createIssue(Map<String, dynamic> fields) async {
    final n = _rows.length + 1;
    final r = WbsRow(
      key: 'MOCK-$n',
      projectKey: 'MOCK',
      summary: (fields['summary'] ?? '') as String,
      issueType: ((fields['issuetype'] as Map?)?['name'] ?? 'Task') as String,
      status: 'To Do',
      statusCategory: 'new',
      due: fields['duedate'] != null
          ? DateTime.tryParse(fields['duedate'] as String)
          : null,
      parentKey: (fields['parent'] as Map?)?['key'] as String?,
      updatedRemote: DateTime.now().toUtc(),
    );
    _rows.add(r);
    return r;
  }

  @override
  Future<List<WbsRow>> bulkUpdate(
      List<String> keys, Map<String, dynamic> patch) async {
    final out = <WbsRow>[];
    for (final r in _rows) {
      if (!keys.contains(r.key)) continue;
      if (patch.containsKey('summary')) r.summary = patch['summary'] as String;
      if (patch.containsKey('status')) r.status = patch['status'] as String;
      if (patch.containsKey('statusCategory')) {
        r.statusCategory = patch['statusCategory'] as String;
      }
      if (patch.containsKey('priority')) {
        r.priority = patch['priority'] as String?;
      }
      if (patch.containsKey('issueType')) {
        r.issueType = patch['issueType'] as String;
      }
      if (patch.containsKey('assigneeName')) {
        r.assigneeName = patch['assigneeName'] as String?;
      }
      if (patch.containsKey('assigneeDisplay')) {
        r.assigneeDisplay = patch['assigneeDisplay'] as String?;
      }
      if (patch.containsKey('start')) {
        r.start = patch['start'] as DateTime?;
      }
      if (patch.containsKey('due')) {
        r.due = patch['due'] as DateTime?;
      }
      r.isDirty = true;
      r.updatedLocal = DateTime.now();
      out.add(r);
    }
    return out;
  }

  @override
  Future<String> exportFile({required String format, String? outputPath}) async {
    return outputPath ?? '(mock-export.$format)';
  }

  @override
  Future<SyncPlan> importFilePlan(String filePath) async => const SyncPlan([]);
}

/// Default override is the mock; `main.dart` swaps in a real impl.
final jiraRepositoryProvider = Provider<JiraRepository>((ref) {
  return JiraRepositoryMock();
});
