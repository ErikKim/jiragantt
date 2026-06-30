import 'package:jiragantt/domain/wbs_row.dart';

/// Field-level action for a single issue.
enum SyncAction { add, update, delete, conflict, noop }

/// Single item inside a [SyncPlan].
class SyncPlanItem {
  /// Jira key — null when [action] == [SyncAction.add] for an unsaved row.
  final String? key;
  final SyncAction action;

  /// Snapshot of all field values that existed before this plan was computed.
  final Map<String, dynamic> before;

  /// Target values the plan will push/apply.
  final Map<String, dynamic> after;

  /// Subset of [after] that actually differs from [before] (field-level diff).
  final Map<String, dynamic> changedFields;

  /// For conflicts: field-level 3-tuple { field: { local, remote, incoming } }.
  final Map<String, Map<String, dynamic>> conflictTuples;

  SyncPlanItem({
    required this.key,
    required this.action,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
    Map<String, dynamic>? changedFields,
    Map<String, Map<String, dynamic>>? conflictTuples,
  })  : before = before ?? const <String, dynamic>{},
        after = after ?? const <String, dynamic>{},
        changedFields = changedFields ?? const <String, dynamic>{},
        conflictTuples = conflictTuples ?? const <String, Map<String, dynamic>>{};

  List<String> get conflictFields => conflictTuples.keys.toList()..sort();
}

/// Result of a dry-run sync computation. Must never trigger HTTP calls.
class SyncPlan {
  final List<SyncPlanItem> items;
  const SyncPlan(this.items);

  List<SyncPlanItem> get toAdd =>
      items.where((i) => i.action == SyncAction.add).toList();
  List<SyncPlanItem> get toUpdate =>
      items.where((i) => i.action == SyncAction.update).toList();
  List<SyncPlanItem> get toDelete =>
      items.where((i) => i.action == SyncAction.delete).toList();
  List<SyncPlanItem> get conflicts =>
      items.where((i) => i.action == SyncAction.conflict).toList();
  List<SyncPlanItem> get noops =>
      items.where((i) => i.action == SyncAction.noop).toList();

  bool get isEmpty => toAdd.isEmpty &&
      toUpdate.isEmpty &&
      toDelete.isEmpty &&
      conflicts.isEmpty;
}

/// Fields considered by the diff/merge routines.
///
/// `customFields` is compared as a nested map: each key is diffed independently
/// under `customFields.<jiraId>`.
const List<String> kPlannableFields = [
  'summary',
  'issueType',
  'status',
  'statusCategory',
  'priority',
  'start',
  'due',
  'originalEstimateSec',
  'progressPercent',
  'assigneeName',
  'parentKey',
  'labels',
];

/// Flatten a [WbsRow] to the field map used by planner/diff code.
Map<String, dynamic> rowToFieldMap(WbsRow r) {
  return <String, dynamic>{
    'summary': r.summary,
    'issueType': r.issueType,
    'status': r.status,
    'statusCategory': r.statusCategory,
    'priority': r.priority,
    'start': _dateString(r.start),
    'due': _dateString(r.due),
    'originalEstimateSec': r.originalEstimateSec,
    'progressPercent': r.progressPercent,
    'assigneeName': r.assigneeName,
    'parentKey': r.parentKey,
    'labels': List<String>.from(r.labels),
    'customFields': Map<String, dynamic>.from(r.customFields),
  };
}

String? _dateString(DateTime? d) {
  if (d == null) return null;
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// Deep equality for the scalar / list / map values seen in our field maps.
bool valueEquals(dynamic a, dynamic b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return a == b;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!valueEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final k in a.keys) {
      if (!b.containsKey(k)) return false;
      if (!valueEquals(a[k], b[k])) return false;
    }
    return true;
  }
  return a == b;
}

/// Compute per-field diff. Returns `{ fieldKey: newValue }` for fields that
/// differ between [before] and [after]. For `customFields`, the key is
/// `customFields.<jiraFieldId>`.
Map<String, dynamic> diffFields(
    Map<String, dynamic> before, Map<String, dynamic> after) {
  final out = <String, dynamic>{};
  for (final f in kPlannableFields) {
    if (!valueEquals(before[f], after[f])) out[f] = after[f];
  }
  final bCf = (before['customFields'] as Map?) ?? const {};
  final aCf = (after['customFields'] as Map?) ?? const {};
  final keys = <String>{...bCf.keys.cast<String>(), ...aCf.keys.cast<String>()};
  for (final k in keys) {
    if (!valueEquals(bCf[k], aCf[k])) {
      out['customFields.$k'] = aCf[k];
    }
  }
  return out;
}

/// 3-way merge engine.
///
/// Inputs are all keyed by Jira `key`.
///
/// * [base]     — snapshot taken at last successful pull.
/// * [local]    — current local DB rows (possibly `is_dirty`).
/// * [remote]   — freshly fetched remote state (or incoming file values).
/// * [lastPullAt] — pull timestamp used only as a "stale remote" trigger.
///
/// Never issues HTTP requests.
class SyncPlanner {
  /// Standard pull merge: resolve remote into local, flag conflicts.
  static SyncPlan planPull({
    required Map<String, WbsRow> base,
    required Map<String, WbsRow> local,
    required Map<String, WbsRow> remote,
  }) {
    final items = <SyncPlanItem>[];
    final allKeys = <String>{
      ...base.keys,
      ...local.keys,
      ...remote.keys,
    };
    for (final k in allKeys) {
      final b = base[k] == null ? null : rowToFieldMap(base[k]!);
      final l = local[k] == null ? null : rowToFieldMap(local[k]!);
      final r = remote[k] == null ? null : rowToFieldMap(remote[k]!);
      items.add(_threeWay(key: k, base: b, local: l, remote: r));
    }
    return SyncPlan(items);
  }

  /// Import merge: [incoming] is the file contents, [local] is cache,
  /// [base] is last-pull snapshot (optional, same as local for first-time).
  static SyncPlan planImport({
    required Map<String, WbsRow> local,
    required Map<String, WbsRow> incoming,
    Map<String, WbsRow>? base,
  }) {
    final items = <SyncPlanItem>[];
    final b = base ?? local;
    final allKeys = <String>{...local.keys, ...incoming.keys};
    for (final k in allKeys) {
      final baseMap = b[k] == null ? null : rowToFieldMap(b[k]!);
      final localMap = local[k] == null ? null : rowToFieldMap(local[k]!);
      final incomingMap =
          incoming[k] == null ? null : rowToFieldMap(incoming[k]!);
      items.add(_threeWay(
          key: k, base: baseMap, local: localMap, remote: incomingMap));
    }
    return SyncPlan(items);
  }

  static SyncPlanItem _threeWay({
    required String key,
    Map<String, dynamic>? base,
    Map<String, dynamic>? local,
    Map<String, dynamic>? remote,
  }) {
    // add: in remote only (no local, no base)
    if (local == null && base == null && remote != null) {
      return SyncPlanItem(
        key: key,
        action: SyncAction.add,
        before: const {},
        after: remote,
        changedFields: diffFields(const {}, remote),
      );
    }

    // delete: in local but not in remote and base existed
    if (remote == null && local != null && base != null) {
      return SyncPlanItem(
        key: key,
        action: SyncAction.delete,
        before: local,
        after: const {},
      );
    }

    // Local-only row that was never pulled (e.g., created locally). Treat as
    // add (toward remote).
    if (remote == null && local != null && base == null) {
      return SyncPlanItem(
        key: key,
        action: SyncAction.add,
        before: const {},
        after: local,
        changedFields: diffFields(const {}, local),
      );
    }

    if (remote != null && local == null) {
      // pull-side: remote newly seen
      return SyncPlanItem(
        key: key,
        action: SyncAction.add,
        before: const {},
        after: remote,
        changedFields: diffFields(const {}, remote),
      );
    }

    // At this point, local & remote both non-null. base may be null.
    local!;
    remote!;
    final b = base ?? local;

    final localDiff = diffFields(b, local);
    final remoteDiff = diffFields(b, remote);

    final localChanged = localDiff.isNotEmpty;
    final remoteChanged = remoteDiff.isNotEmpty;

    // Rule 1: no local change → take remote.
    if (!localChanged && remoteChanged) {
      return SyncPlanItem(
        key: key,
        action: SyncAction.update,
        before: local,
        after: remote,
        changedFields: diffFields(local, remote),
      );
    }
    // Rule 2: no remote change → push local.
    if (localChanged && !remoteChanged) {
      return SyncPlanItem(
        key: key,
        action: SyncAction.update,
        before: remote,
        after: local,
        changedFields: diffFields(remote, local),
      );
    }
    // Rule 3: both changed — field-level analysis.
    if (localChanged && remoteChanged) {
      final localFields = localDiff.keys.toSet();
      final remoteFields = remoteDiff.keys.toSet();
      final overlap = localFields.intersection(remoteFields);

      // Any overlapping field where values differ → conflict (tuple captured).
      final conflictTuples = <String, Map<String, dynamic>>{};
      for (final f in overlap) {
        if (!valueEquals(localDiff[f], remoteDiff[f])) {
          conflictTuples[f] = {
            'local': localDiff[f],
            'remote': remoteDiff[f],
            'base': _extractFieldValue(b, f),
          };
        }
      }
      if (conflictTuples.isNotEmpty) {
        // Non-conflicting merged "incoming": local wins on local-only fields,
        // remote wins on remote-only fields; conflicts left to user.
        final merged = <String, dynamic>{...local};
        for (final f in remoteFields.difference(localFields)) {
          _setFieldValue(merged, f, remoteDiff[f]);
        }
        return SyncPlanItem(
          key: key,
          action: SyncAction.conflict,
          before: b,
          after: merged,
          changedFields: diffFields(b, merged),
          conflictTuples: conflictTuples,
        );
      }
      // Disjoint edits on different fields → clean merge.
      final merged = <String, dynamic>{...b};
      localDiff.forEach((f, v) => _setFieldValue(merged, f, v));
      remoteDiff.forEach((f, v) => _setFieldValue(merged, f, v));
      return SyncPlanItem(
        key: key,
        action: SyncAction.update,
        before: b,
        after: merged,
        changedFields: diffFields(b, merged),
      );
    }
    // No change anywhere.
    return SyncPlanItem(
      key: key,
      action: SyncAction.noop,
      before: local,
      after: local,
    );
  }

  static dynamic _extractFieldValue(Map<String, dynamic> row, String field) {
    if (field.startsWith('customFields.')) {
      final sub = field.substring('customFields.'.length);
      final cf = (row['customFields'] as Map?) ?? const {};
      return cf[sub];
    }
    return row[field];
  }

  static void _setFieldValue(
      Map<String, dynamic> row, String field, dynamic value) {
    if (field.startsWith('customFields.')) {
      final sub = field.substring('customFields.'.length);
      final cf = Map<String, dynamic>.from(
          (row['customFields'] as Map?) ?? const {});
      cf[sub] = value;
      row['customFields'] = cf;
    } else {
      row[field] = value;
    }
  }
}
