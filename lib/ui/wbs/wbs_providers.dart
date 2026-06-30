import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_config.dart';
import '../../data/jira_repository.dart';
import '../../domain/column_schema.dart';
import '../../domain/wbs_row.dart';
import '../../domain/wbs_tree.dart';
import '../../main.dart' show appDatabaseProvider;

/// Catalog of every standard Jira column we know how to render. Some are
/// visible by default, others sit hidden — the user toggles them via the
/// "Columns" dialog. Custom fields can still be added freely from the
/// `+` header button.
List<ColumnSchema> defaultColumns() => [
      // Hierarchical WBS position (1, 1-1, 1-1-2, ...). Read-only, recomputed
      // by WbsTree.build whenever sort or drag-reorder changes the topology.
      // Mirrors the `wbscode` column shown by installed Jira DC.
      ColumnSchema(
          id: 14,
          displayName: 'WBS',
          jiraFieldId: 'wbscode',
          order: 0,
          width: 70,
          type: ColumnType.text),
      ColumnSchema(
          id: 1,
          displayName: 'Key',
          jiraFieldId: 'key',
          order: 0,
          width: 100,
          type: ColumnType.text),
      ColumnSchema(
          id: 2,
          displayName: 'Summary',
          jiraFieldId: 'summary',
          order: 1,
          width: 280,
          type: ColumnType.text),
      ColumnSchema(
          id: 3,
          displayName: 'Type',
          jiraFieldId: 'issuetype',
          order: 2,
          width: 100,
          type: ColumnType.enumeration),
      ColumnSchema(
          id: 4,
          displayName: 'Status',
          jiraFieldId: 'status',
          order: 3,
          width: 110,
          type: ColumnType.enumeration),
      ColumnSchema(
          id: 5,
          displayName: 'Priority',
          jiraFieldId: 'priority',
          order: 4,
          width: 90,
          visible: false,
          type: ColumnType.enumeration),
      ColumnSchema(
          id: 6,
          displayName: 'Assignee',
          jiraFieldId: 'assignee',
          order: 5,
          width: 140,
          type: ColumnType.user),
      ColumnSchema(
          id: 7,
          displayName: 'Reporter',
          jiraFieldId: 'reporter',
          order: 6,
          width: 140,
          visible: false,
          type: ColumnType.user),
      ColumnSchema(
          id: 8,
          displayName: 'Start',
          jiraFieldId: 'start',
          order: 7,
          width: 110,
          type: ColumnType.date),
      ColumnSchema(
          id: 9,
          displayName: 'Due',
          jiraFieldId: 'duedate',
          order: 8,
          width: 110,
          type: ColumnType.date),
      ColumnSchema(
          id: 10,
          displayName: 'Progress',
          jiraFieldId: 'progress',
          order: 9,
          width: 90,
          type: ColumnType.number),
      ColumnSchema(
          id: 11,
          displayName: 'Labels',
          jiraFieldId: 'labels',
          order: 10,
          width: 160,
          visible: false,
          type: ColumnType.labels),
      ColumnSchema(
          id: 12,
          displayName: 'Updated',
          jiraFieldId: 'updated',
          order: 11,
          width: 140,
          visible: false,
          type: ColumnType.date),
      ColumnSchema(
          id: 13,
          displayName: 'Estimate (h)',
          jiraFieldId: 'timeoriginalestimate',
          order: 12,
          width: 110,
          visible: false,
          type: ColumnType.number),
    ];

class WbsState {
  final List<WbsRow> rows;
  final List<ColumnSchema> columns;
  final bool loading;
  final String? error;
  final String? sortKey; // null → default type-then-key order
  final bool sortAscending;
  final Set<String> selectedKeys; // bulk-edit selection
  /// Parent keys whose sibling order changed since the last successful
  /// push. Drag-reorder appends here; saveAll consumes + clears it
  /// after pushing rank updates to Jira's Agile API.
  final Set<String> orderDirtyParents;
  final WbsTree tree;
  WbsState({
    required this.rows,
    required this.columns,
    this.loading = false,
    this.error,
    this.sortKey,
    this.sortAscending = true,
    this.selectedKeys = const {},
    this.orderDirtyParents = const {},
  }) : tree = WbsTree.build(rows, sortKey: sortKey, ascending: sortAscending);

  int get dirtyCount =>
      rows.where((r) => r.isDirty).length + orderDirtyParents.length;
  int get selectedCount => selectedKeys.length;

  WbsState copyWith({
    List<WbsRow>? rows,
    List<ColumnSchema>? columns,
    bool? loading,
    String? error,
    Object? sortKey = _unset,
    bool? sortAscending,
    Set<String>? selectedKeys,
    Set<String>? orderDirtyParents,
  }) =>
      WbsState(
        rows: rows ?? this.rows,
        columns: columns ?? this.columns,
        loading: loading ?? this.loading,
        error: error,
        sortKey: identical(sortKey, _unset) ? this.sortKey : sortKey as String?,
        sortAscending: sortAscending ?? this.sortAscending,
        selectedKeys: selectedKeys ?? this.selectedKeys,
        orderDirtyParents: orderDirtyParents ?? this.orderDirtyParents,
      );
}

const Object _unset = Object();

class WbsNotifier extends StateNotifier<WbsState> {
  final Ref ref;
  WbsNotifier(this.ref)
      : super(WbsState(
          rows: const [],
          columns: defaultColumns(),
          sortKey: 'key',
        ));

  Future<void> load() async {
    final cfg = ref.read(appConfigProvider);
    final key = cfg.projectKey;
    if (key == null || key.isEmpty) return;
    state = state.copyWith(loading: true, error: null);
    try {
      final repo = ref.read(jiraRepositoryProvider);
      final rows = await repo.fetchWbs(key);
      state = state.copyWith(rows: rows, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  void setRows(List<WbsRow> rows) {
    state = state.copyWith(rows: rows);
  }

  void addColumn(ColumnSchema c) {
    final nextId = state.columns.isEmpty
        ? 1
        : state.columns.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    final added = ColumnSchema(
      id: nextId,
      displayName: c.displayName,
      jiraFieldId: c.jiraFieldId,
      order: state.columns.length,
      width: c.width,
      visible: c.visible,
      type: c.type,
    );
    state = state.copyWith(columns: [...state.columns, added]);
  }

  void removeColumn(int id) {
    state = state.copyWith(
        columns: state.columns.where((c) => c.id != id).toList());
  }

  /// Flip the [visible] flag on a column without touching its order/width.
  void toggleColumnVisible(int id, bool visible) {
    state = state.copyWith(columns: [
      for (final c in state.columns)
        if (c.id == id) c.copyWith(visible: visible) else c,
    ]);
  }

  void resizeColumn(int id, double width) {
    state = state.copyWith(columns: [
      for (final c in state.columns)
        if (c.id == id) c.copyWith(width: width.clamp(40.0, 600.0)) else c,
    ]);
  }

  void reorderColumn(int oldIndex, int newIndex) {
    final list = List<ColumnSchema>.from(state.columns);
    if (newIndex > oldIndex) newIndex -= 1;
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    for (var i = 0; i < list.length; i++) {
      list[i].order = i;
    }
    state = state.copyWith(columns: list);
  }

  /// Local-only toggle. The Jira transition is deferred to [saveAll].
  Future<void> toggleDone(String key, bool done) async {
    final repo = ref.read(jiraRepositoryProvider);
    await repo.setIssueDone(key, done);
    final updated = [
      for (final r in state.rows)
        if (r.key == key)
          r.copyWith(
            statusCategory: done ? 'done' : 'new',
            status: done ? 'Done' : 'To Do',
            progressPercent: done ? 100 : 0,
            isDirty: true,
            updatedLocal: DateTime.now(),
          )
        else
          r,
    ];
    state = state.copyWith(rows: updated);
  }

  Future<void> updateDates(String key, DateTime? start, DateTime? due) async {
    final repo = ref.read(jiraRepositoryProvider);
    await repo.updateIssue(key, {
      if (start != null) 'start': start.toIso8601String().substring(0, 10),
      if (due != null) 'duedate': due.toIso8601String().substring(0, 10),
    });
    final updated = [
      for (final r in state.rows)
        if (r.key == key)
          r.copyWith(start: start ?? r.start, due: due ?? r.due, isDirty: true)
        else
          r,
    ];
    state = state.copyWith(rows: updated);
  }

  Future<void> updateFields(String key, Map<String, dynamic> patch) async {
    final repo = ref.read(jiraRepositoryProvider);
    await repo.updateIssue(key, patch);
    final rows = [
      for (final r in state.rows)
        if (r.key == key)
          r.copyWith(
            summary: patch['summary'] as String? ?? r.summary,
            assigneeName: patch['assignee'] as String? ?? r.assigneeName,
            isDirty: true,
          )
        else
          r,
    ];
    state = state.copyWith(rows: rows);
  }

  /// Toggle / set sibling sort key. Calling with the same key flips
  /// direction; passing a different key resets to ascending.
  void setSort(String? key) {
    if (key == null) {
      state = state.copyWith(sortKey: null, sortAscending: true);
      return;
    }
    if (state.sortKey == key) {
      state = state.copyWith(sortAscending: !state.sortAscending);
    } else {
      state = state.copyWith(sortKey: key, sortAscending: true);
    }
  }

  /// Load whatever is currently in the local cache **without** hitting
  /// the network. Used at startup so we can surface dirty changes left
  /// over from a previous session before refreshing from Jira.
  Future<void> bootstrapFromCache() async {
    final cfg = ref.read(appConfigProvider);
    final key = cfg.projectKey;
    if (key == null || key.isEmpty) return;
    try {
      // Reach DAOs through a brief repository indirection: any
      // implementation may expose `discardLocal` etc. but only the
      // real impl backs the local DB. We hit the DB through a
      // dedicated provider to avoid leaking impl details upward.
      final db = ref.read(appDatabaseProvider);
      final cached = await db.issuesForProject(key);
      state = state.copyWith(rows: cached, loading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // ── selection ────────────────────────────────────────────────

  void toggleSelection(String key) {
    final next = {...state.selectedKeys};
    if (next.contains(key)) {
      next.remove(key);
    } else {
      next.add(key);
    }
    state = state.copyWith(selectedKeys: next);
  }

  void selectAll() {
    state = state.copyWith(
        selectedKeys: state.rows.map((r) => r.key).toSet());
  }

  void clearSelection() {
    state = state.copyWith(selectedKeys: const {});
  }

  // ── bulk edit ────────────────────────────────────────────────

  /// Apply [patch] to every selected row and dirty-flag them. Patch
  /// keys mirror [WbsRow.copyWith] parameter names so the repository
  /// can fan out the same shape.
  Future<void> bulkUpdateSelected(Map<String, dynamic> patch) async {
    final keys = state.selectedKeys.toList();
    if (keys.isEmpty) return;
    final repo = ref.read(jiraRepositoryProvider);
    await repo.bulkUpdate(keys, patch);
    // Mirror in-memory rows so the UI reflects immediately without
    // a server roundtrip.
    final updated = [
      for (final r in state.rows)
        if (keys.contains(r.key))
          r.copyWith(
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
                : (patch['statusCategory'] == 'new' ? 0 : r.progressPercent),
            isDirty: true,
            updatedLocal: DateTime.now(),
          )
        else
          r,
    ];
    state = state.copyWith(rows: updated);
  }

  // ── manual sibling reorder (drag-drop) ──────────────────────

  /// Move [movedKey] to occupy the position currently held by
  /// [targetKey]. Both rows must share the same `parentKey` (or both
  /// be roots) — call sites enforce this. The whole sibling group is
  /// reassigned to dense `localOrder` values 0..n-1, which feeds the
  /// default 'key' sort. Local-only (does not push to Jira; cleared
  /// on next pull unless we plumb the Agile rank API later).
  Future<void> reorderSibling(String movedKey, String targetKey,
      {bool placeAfter = false}) async {
    final rows = state.rows;
    final moved = rows.firstWhere((r) => r.key == movedKey,
        orElse: () => throw StateError('moved key not found'));
    final target = rows.firstWhere((r) => r.key == targetKey,
        orElse: () => throw StateError('target key not found'));
    if (moved.parentKey != target.parentKey) {
      // caller should have rejected; bail out silently to avoid
      // accidentally orphaning a row.
      return;
    }

    final siblings = rows
        .where((r) => r.parentKey == moved.parentKey)
        .toList()
      ..sort((a, b) {
        final ord = a.localOrder.compareTo(b.localOrder);
        if (ord != 0) return ord;
        return a.key.compareTo(b.key);
      });
    siblings.removeWhere((r) => r.key == movedKey);
    final tIdx = siblings.indexWhere((r) => r.key == targetKey);
    final insertAt = placeAfter ? tIdx + 1 : tIdx;
    siblings.insert(insertAt.clamp(0, siblings.length), moved);

    // Reassign localOrder densely + remember the parent so saveAll
    // can push the rank to Jira (Agile rank API).
    final reordered = <String, int>{
      for (var i = 0; i < siblings.length; i++) siblings[i].key: i,
    };
    final next = [
      for (final r in rows)
        if (reordered.containsKey(r.key))
          r.copyWith(localOrder: reordered[r.key])
        else
          r,
    ];
    final parentTag = moved.parentKey ?? '<root>';
    final orderDirty = {...state.orderDirtyParents, parentTag};
    state =
        state.copyWith(rows: next, orderDirtyParents: orderDirty);
    // Persist localOrder so other code paths (toggleDone / bulkUpdate /
    // load() preserving dirty rows) don't clobber the user's drag with a
    // default 0. We do NOT mark the row isDirty — orderDirtyParents is
    // the rank-push channel.
    try {
      final db = ref.read(appDatabaseProvider);
      await db.updateLocalOrders(reordered);
    } catch (_) {
      // DB write is best-effort here; the in-memory state is already
      // updated and saveAll will push rank regardless.
    }
  }

  // ── new issue ────────────────────────────────────────────────

  /// Create a new issue server-side and append it to local state.
  /// [fields] is the raw Jira fields map (project key is added by the
  /// repository). Returns the created row.
  Future<WbsRow> createIssue(Map<String, dynamic> fields) async {
    final repo = ref.read(jiraRepositoryProvider);
    final row = await repo.createIssue(fields);
    state = state.copyWith(rows: [...state.rows, row]);
    return row;
  }

  // ── progress (number 0..100) inline edit ─────────────────────

  Future<void> updateProgress(String key, int pct) async {
    final clamped = pct.clamp(0, 100);
    final repo = ref.read(jiraRepositoryProvider);
    await repo.bulkUpdate([key], {});  // ensure dirty path; pct is local-only
    state = state.copyWith(rows: [
      for (final r in state.rows)
        if (r.key == key)
          r.copyWith(
            progressPercent: clamped,
            isDirty: true,
            updatedLocal: DateTime.now(),
          )
        else
          r,
    ]);
  }

  // ── single-row helpers (type/status/assignee inline edit) ─────

  Future<void> updateIssueType(String key, String newType) async {
    final repo = ref.read(jiraRepositoryProvider);
    await repo.bulkUpdate([key], {'issueType': newType});
    state = state.copyWith(rows: [
      for (final r in state.rows)
        if (r.key == key)
          r.copyWith(issueType: newType, isDirty: true, updatedLocal: DateTime.now())
        else
          r,
    ]);
  }

  Future<void> updateStatusCategory(String key, String category) async {
    final repo = ref.read(jiraRepositoryProvider);
    final niceStatus = _statusLabelForCategory(category);
    await repo.bulkUpdate([key], {
      'statusCategory': category,
      'status': niceStatus,
    });
    state = state.copyWith(rows: [
      for (final r in state.rows)
        if (r.key == key)
          r.copyWith(
            statusCategory: category,
            status: niceStatus,
            progressPercent: category == 'done'
                ? 100
                : (category == 'new' ? 0 : r.progressPercent),
            isDirty: true,
            updatedLocal: DateTime.now(),
          )
        else
          r,
    ]);
  }

  Future<void> updateAssignee(
      String key, String? writeBackId, String? displayName) async {
    final repo = ref.read(jiraRepositoryProvider);
    await repo.bulkUpdate([key], {
      'assigneeName': writeBackId,
      'assigneeDisplay': displayName,
    });
    state = state.copyWith(rows: [
      for (final r in state.rows)
        if (r.key == key)
          r.copyWith(
            assigneeName: writeBackId,
            assigneeDisplay: displayName,
            isDirty: true,
            updatedLocal: DateTime.now(),
          )
        else
          r,
    ]);
  }

  static String _statusLabelForCategory(String c) {
    switch (c) {
      case 'done':
        return 'Done';
      case 'indeterminate':
        return 'In Progress';
      case 'new':
      default:
        return 'To Do';
    }
  }

  // ─────────────────────────────────────────────────────────────

  /// Discard every locally-dirty row, restoring base snapshots.
  Future<void> discardLocal() async {
    final repo = ref.read(jiraRepositoryProvider);
    await repo.discardLocal();
    await load();
  }

  /// Push every locally-dirty row to Jira in one batch. Returns
  /// `(okCount, failCount)` so the caller can surface a SnackBar.
  /// `firstError` carries the first failure's exception body so callers
  /// can show a meaningful diagnostic instead of just the key list.
  Future<
      ({
        int ok,
        int fail,
        List<String> failedKeys,
        String? firstError,
      })> saveAll() async {
    final repo = ref.read(jiraRepositoryProvider);
    final results = await repo.pushDirty();
    final okCount = results.where((r) => r.ok).length;
    final failed = results.where((r) => !r.ok).map((r) => r.key).toList();
    // Capture the first push-side error body so the SnackBar can show it.
    String? firstError;
    for (final r in results) {
      if (!r.ok && r.error != null) {
        firstError = r.error.toString();
        break;
      }
    }

    // Push manual sibling reorder via the Agile rank API. We walk each
    // dirty parent's siblings in their current local order and pin
    // each non-first one immediately after its predecessor.
    final orderDirtyParents = state.orderDirtyParents.toList();
    for (final parentTag in orderDirtyParents) {
      final parentKey = parentTag == '<root>' ? null : parentTag;
      final siblings = state.rows
          .where((r) => r.parentKey == parentKey)
          .toList()
        ..sort((a, b) {
          final ord = a.localOrder.compareTo(b.localOrder);
          if (ord != 0) return ord;
          return a.key.compareTo(b.key);
        });
      for (var i = 1; i < siblings.length; i++) {
        try {
          await repo.rankIssues(
            keys: [siblings[i].key],
            rankAfterIssue: siblings[i - 1].key,
          );
        } catch (e) {
          // Most common cause: no Scrum/Kanban board on the project,
          // or rank field disabled. We log and surface via the
          // failedKeys list so the user sees something happened.
          failed.add('${siblings[i].key}(rank)');
          // Prefer the first non-empty line of the exception for a
          // tight SnackBar; fall back to the raw toString().
          final raw = e.toString();
          final firstLine = raw
              .split('\n')
              .map((s) => s.trim())
              .firstWhere((s) => s.isNotEmpty, orElse: () => raw);
          firstError ??= 'rank push failed: $firstLine';
        }
      }
    }
    state = state.copyWith(orderDirtyParents: const {});

    // Refresh from server so cleared `isDirty` + remote-side normalization
    // (e.g. status changes after transitions, applied rank order)
    // propagate to the UI.
    await load();
    return (
      ok: okCount,
      fail: failed.length,
      failedKeys: failed,
      firstError: firstError,
    );
  }
}

final wbsProvider =
    StateNotifierProvider<WbsNotifier, WbsState>((ref) => WbsNotifier(ref));

/// Currently selected issue key (for detail drawer).
final selectedIssueProvider = StateProvider<String?>((ref) => null);

/// Debug tag retained to silence `unused` lints when hot-reload fiddles.
@visibleForTesting
const wbsProvidersDebugTag = 'wbs_providers_v1';
