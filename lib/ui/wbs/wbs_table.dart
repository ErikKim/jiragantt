import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/column_schema.dart';
import '../../domain/wbs_row.dart';
import '../../domain/wbs_tree.dart';
import '../widgets/assignee_autocomplete.dart';
import 'wbs_providers.dart';

class WbsTable extends ConsumerStatefulWidget {
  const WbsTable({super.key});

  @override
  ConsumerState<WbsTable> createState() => _WbsTableState();
}

class _WbsTableState extends ConsumerState<WbsTable> {
  final ScrollController _vCtrl = ScrollController();
  final ScrollController _hCtrl = ScrollController();
  final _df = DateFormat('yyyy-MM-dd');

  @override
  void dispose() {
    _vCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(wbsProvider);
    final columns = [...state.columns.where((c) => c.visible)]
      ..sort((a, b) => a.order.compareTo(b.order));
    final visible = state.tree.flattenVisible();
    final selected = ref.watch(selectedIssueProvider);

    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.rows.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('No issues loaded'),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => ref.read(wbsProvider.notifier).load(),
            icon: const Icon(Icons.cloud_download),
            label: const Text('Pull from Jira (mock)'),
          ),
        ]),
      );
    }

    // Header trailer = three IconButtons (~48px each).
    const trailerWidth = 144.0;
    final totalWidth = 24 /* drag handle */ +
        32 /* select */ +
        56 /* done check */ +
        28 /* expand */ +
        columns.fold<double>(0, (a, c) => a + c.width) +
        trailerWidth;

    return Scrollbar(
      controller: _hCtrl,
      child: SingleChildScrollView(
        controller: _hCtrl,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: totalWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(columns),
              const Divider(height: 1),
              Expanded(
                child: Scrollbar(
                  controller: _vCtrl,
                  child: ListView.builder(
                    controller: _vCtrl,
                    itemCount: visible.length,
                    itemBuilder: (ctx, i) {
                      final v = visible[i];
                      return _buildRow(v.node, v.depth, columns,
                          selected: selected == v.node.row.key);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(List<ColumnSchema> columns) {
    final state = ref.watch(wbsProvider);
    final allSelected = state.rows.isNotEmpty &&
        state.selectedKeys.length == state.rows.length;
    final someSelected = state.selectedKeys.isNotEmpty && !allSelected;
    return Container(
      color: Colors.grey.shade100,
      height: 36,
      child: Row(children: [
        const SizedBox(width: 24), // align with drag handle col
        SizedBox(
          width: 32,
          child: Center(
            child: Checkbox(
              tristate: true,
              value: allSelected
                  ? true
                  : (someSelected ? null : false),
              onChanged: (v) {
                final notifier = ref.read(wbsProvider.notifier);
                if (v == true) {
                  notifier.selectAll();
                } else {
                  notifier.clearSelection();
                }
              },
            ),
          ),
        ),
        const SizedBox(width: 56, child: Center(child: Text('done'))),
        const SizedBox(width: 28),
        for (final c in columns)
          GestureDetector(
            // opaque so empty padding around the label still triggers
            // the tap; otherwise clicks slip through to the parent
            // scroll view and sort never fires.
            behavior: HitTestBehavior.opaque,
            onSecondaryTapDown: (d) => _showColumnMenu(d.globalPosition, c),
            onTap: () => ref.read(wbsProvider.notifier).setSort(c.jiraFieldId),
            child: _ResizableHeader(
              column: c,
              isSorted: state.sortKey == c.jiraFieldId,
              ascending: state.sortAscending,
              onResize: (w) =>
                  ref.read(wbsProvider.notifier).resizeColumn(c.id, w),
              onSortPressed: () =>
                  ref.read(wbsProvider.notifier).setSort(c.jiraFieldId),
            ),
          ),
        IconButton(
          tooltip: 'New issue',
          icon: const Icon(Icons.add_circle_outline, size: 20),
          onPressed: () => _showAddIssueDialog(),
        ),
        IconButton(
          tooltip: 'Show / hide columns',
          icon: const Icon(Icons.view_column, size: 20),
          onPressed: () => _showColumnsVisibilityDialog(),
        ),
        IconButton(
          tooltip: 'Add custom field column',
          icon: const Icon(Icons.add_chart, size: 20),
          onPressed: () => _showAddColumnDialog(),
        ),
      ]),
    );
  }

  Future<void> _showAddIssueDialog() async {
    final state = ref.read(wbsProvider);
    final candidateTypes = <String>{
      '에픽',
      '작업',
      '하위 작업',
      ...state.rows.map((r) => r.issueType),
    }.where((s) => s.isNotEmpty).toList()
      ..sort();
    final candidateParents = state.rows.toList();

    // If a row is selected, default the new issue to be a sibling inserted
    // **above** it (mirroring the way installed Jira's WBS Gantt plugin
    // creates rows from the right-click menu). The user can override the
    // parent dropdown to make it a child of the selected row instead.
    final selectedKey = ref.read(selectedIssueProvider);
    WbsRow? selectedRow;
    if (selectedKey != null) {
      for (final r in state.rows) {
        if (r.key == selectedKey) {
          selectedRow = r;
          break;
        }
      }
    }

    final summary = TextEditingController();
    String type = candidateTypes.contains('작업') ? '작업' : candidateTypes.first;
    String? parentKey = selectedRow?.parentKey;
    DateTime? due;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) {
        return AlertDialog(
          title: const Text('New issue'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (selectedRow != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Insert above ${selectedRow.key}  ·  ${selectedRow.summary}',
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ),
                TextField(
                  controller: summary,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Summary *',
                    hintText: 'New API endpoint',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: type,
                  isExpanded: true,
                  items: [
                    for (final t in candidateTypes)
                      DropdownMenuItem(value: t, child: Text('Type: $t')),
                  ],
                  onChanged: (v) => setLocal(() => type = v ?? type),
                ),
                const SizedBox(height: 8),
                DropdownButton<String?>(
                  value: parentKey,
                  isExpanded: true,
                  hint: const Text('Parent (optional)'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('— No parent —')),
                    for (final r in candidateParents)
                      DropdownMenuItem(
                          value: r.key, child: Text('${r.key}  ${r.summary}')),
                  ],
                  onChanged: (v) => setLocal(() => parentKey = v),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Text(due == null
                      ? 'Due: (none)'
                      : 'Due: ${DateFormat('yyyy-MM-dd').format(due!)}'),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today, size: 14),
                    label: const Text('Pick'),
                    onPressed: () async {
                      final now = DateTime.now();
                      final p = await showDatePicker(
                        context: ctx,
                        initialDate: due ?? now,
                        firstDate: DateTime(now.year - 5),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (p != null) setLocal(() => due = p);
                    },
                  ),
                ]),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Create'),
            ),
          ],
        );
      }),
    );

    if (ok != true || summary.text.trim().isEmpty) return;

    try {
      final fields = <String, dynamic>{
        'summary': summary.text.trim(),
        'issuetype': {'name': type},
        if (parentKey != null) 'parent': {'key': parentKey},
        if (due != null) 'duedate': DateFormat('yyyy-MM-dd').format(due!),
      };
      final row = await ref.read(wbsProvider.notifier).createIssue(fields);

      // If we had a selected row and the new issue lands in the same
      // sibling group, slot it directly above the selection so the user
      // sees their insertion point honored. reorderSibling persists
      // localOrder to drift + tags the parent dirty, so the next Save
      // pushes the rank to Jira.
      if (selectedRow != null && row.parentKey == selectedRow.parentKey) {
        await ref.read(wbsProvider.notifier).reorderSibling(
              row.key,
              selectedRow.key,
              placeAfter: false,
            );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Created ${row.key} — ${row.summary}'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✗ Create failed: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _showColumnsVisibilityDialog() async {
    final notifier = ref.read(wbsProvider.notifier);
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('컬럼 보이기 / 숨기기'),
          content: SizedBox(
            width: 360,
            child: Consumer(builder: (ctx, ref, _) {
              final cols = ref.watch(wbsProvider).columns
                ..sort((a, b) => a.order.compareTo(b.order));
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final c in cols)
                      CheckboxListTile(
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(c.displayName),
                        subtitle: Text(c.jiraFieldId,
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                        value: c.visible,
                        onChanged: (v) =>
                            notifier.toggleColumnVisible(c.id, v ?? false),
                      ),
                  ],
                ),
              );
            }),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('완료'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow(WbsNode node, int depth, List<ColumnSchema> columns,
      {required bool selected}) {
    final r = node.row;
    final state = ref.watch(wbsProvider);
    final selectedForBulk = state.selectedKeys.contains(r.key);
    // Drag-reorder is only meaningful when rows are sorted by manual
    // key/order; the handle disables itself otherwise. wbscode is an alias
    // of the manual order — it derives from the same tree topology — so we
    // allow drag while sorted by it too.
    final canReorder = state.sortKey == null ||
        state.sortKey == 'key' ||
        state.sortKey == 'wbscode';

    return DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        if (!canReorder) return false;
        final movedKey = details.data;
        if (movedKey == r.key) return false;
        WbsRow? moved;
        for (final x in state.rows) {
          if (x.key == movedKey) {
            moved = x;
            break;
          }
        }
        return moved != null && moved.parentKey == r.parentKey;
      },
      onAcceptWithDetails: (details) {
        ref.read(wbsProvider.notifier).reorderSibling(details.data, r.key);
      },
      builder: (ctx, candidate, rejected) {
        final hovered = candidate.isNotEmpty;
        return InkWell(
          onTap: () =>
              ref.read(selectedIssueProvider.notifier).state = r.key,
          child: Container(
            decoration: BoxDecoration(
              color: hovered
                  ? Colors.amber.shade100
                  : (selectedForBulk
                      ? Colors.indigo.shade50
                      : (selected ? Colors.blue.shade50 : null)),
              border: hovered
                  ? Border(
                      top:
                          BorderSide(color: Colors.amber.shade700, width: 2),
                      bottom: BorderSide(color: Colors.grey.shade200),
                    )
                  : Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            height: 32,
            child: Row(children: [
              SizedBox(
                width: 24,
                child: canReorder
                    ? LongPressDraggable<String>(
                        data: r.key,
                        delay: const Duration(milliseconds: 200),
                        feedback: Material(
                          elevation: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border:
                                  Border.all(color: Colors.indigo, width: 1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('${r.key}  ${r.summary}',
                                style: const TextStyle(fontSize: 12)),
                          ),
                        ),
                        childWhenDragging: const Opacity(
                          opacity: 0.3,
                          child: Icon(Icons.drag_indicator,
                              size: 14, color: Colors.grey),
                        ),
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Center(
                            child: Icon(Icons.drag_indicator,
                                size: 14, color: Colors.grey),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              SizedBox(
                width: 32,
                child: Center(
                  child: Checkbox(
                    value: selectedForBulk,
                    onChanged: (_) => ref
                        .read(wbsProvider.notifier)
                        .toggleSelection(r.key),
                  ),
                ),
              ),
              SizedBox(
                width: 56,
                child: Checkbox(
                  value: r.isDone,
                  onChanged: (v) => ref
                      .read(wbsProvider.notifier)
                      .toggleDone(r.key, v ?? false),
                ),
              ),
              SizedBox(
                width: 28,
                child: node.children.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: Icon(node.expanded
                            ? Icons.expand_more
                            : Icons.chevron_right),
                        iconSize: 16,
                        padding: EdgeInsets.zero,
                        onPressed: () =>
                            setState(() => node.expanded = !node.expanded),
                      ),
              ),
              for (final c in columns)
                SizedBox(
                  width: c.width,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: c == columns.first ? (8 + depth * 16) : 8,
                      right: 8,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _cellWidget(r, c),
                    ),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }

  /// Renders the cell. Editable columns use inline widgets that
  /// commit on blur / Enter; date columns pop a picker. Tab still
  /// moves focus through the row natively.
  Widget _cellWidget(WbsRow r, ColumnSchema c) {
    final notifier = ref.read(wbsProvider.notifier);
    switch (c.jiraFieldId) {
      case 'issuetype':
        return _TypeDropdownCell(
          key: ValueKey('type-${r.key}'),
          row: r,
          allRows: ref.watch(wbsProvider).rows,
          onChanged: (t) => notifier.updateIssueType(r.key, t),
        );
      case 'status':
        return _StatusDropdownCell(
          // include statusCategory so a category change reseats the
          // widget (PopupMenuButton.initialValue is not reactive).
          key: ValueKey('status-${r.key}-${r.statusCategory}'),
          row: r,
          onChanged: (cat) => notifier.updateStatusCategory(r.key, cat),
        );
      case 'progress':
        return _InlineTextCell(
          key: ValueKey('progress-${r.key}'),
          initial: '${r.progressPercent}',
          dimmed: r.isDone,
          dirty: r.isDirty,
          hint: '0',
          onCommit: (v) {
            final n = int.tryParse(v.replaceAll('%', '').trim());
            if (n != null) notifier.updateProgress(r.key, n);
          },
        );
      case 'summary':
        return _InlineTextCell(
          key: ValueKey('summary-${r.key}'),
          initial: r.summary,
          dimmed: r.isDone,
          dirty: r.isDirty,
          onCommit: (v) => notifier.updateFields(r.key, {'summary': v}),
        );
      case 'assignee':
        return AssigneeAutocomplete(
          key: ValueKey('assignee-${r.key}'),
          row: r,
          dimmed: r.isDone,
          dirty: r.isDirty,
          onPicked: (id, name) => notifier.updateAssignee(r.key, id, name),
        );
      case 'start':
        return _DateCell(
          value: r.start,
          dimmed: r.isDone,
          dirty: r.isDirty,
          onChanged: (d) => notifier.updateDates(r.key, d, r.due),
        );
      case 'duedate':
        return _DateCell(
          value: r.due,
          dimmed: r.isDone,
          dirty: r.isDirty,
          onChanged: (d) => notifier.updateDates(r.key, r.start, d),
        );
      default:
        return Text(
          _cellValue(r, c),
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            decoration: r.isDone ? TextDecoration.lineThrough : null,
            color: r.isDone ? Colors.grey : null,
          ),
        );
    }
  }

  // _typeCell / _typeFallbackIcon were moved into _TypeDropdownCell +
  // _TypeFallbackIcon below to support inline type editing.

  String _cellValue(WbsRow r, ColumnSchema c) {
    switch (c.jiraFieldId) {
      case 'wbscode':
        // Hierarchical position from the live tree. Read-only; recomputed
        // every WbsTree.build pass so drag-reorder updates instantly.
        return ref.read(wbsProvider).tree.wbsCodeByKey[r.key] ?? '';
      case 'key':
        return r.key;
      case 'summary':
        return r.summary;
      case 'issuetype':
        return r.issueType;
      case 'status':
        return r.status;
      case 'priority':
        return r.priority ?? '';
      case 'assignee':
        return r.assigneeDisplay ?? r.assigneeName ?? '';
      case 'reporter':
        return r.customFields['reporter']?.toString() ?? '';
      case 'start':
        return r.start == null ? '' : _df.format(r.start!);
      case 'duedate':
        return r.due == null ? '' : _df.format(r.due!);
      case 'progress':
        return '${r.progressPercent}%';
      case 'labels':
        return r.labels.join(', ');
      case 'updated':
        return _df.format(r.updatedRemote.toLocal());
      case 'timeoriginalestimate':
        final s = r.originalEstimateSec;
        if (s == null) return '';
        final h = (s / 3600).toStringAsFixed(1);
        return '${h}h';
      default:
        final v = r.customFields[c.jiraFieldId];
        return v?.toString() ?? '';
    }
  }

  void _showColumnMenu(Offset pos, ColumnSchema c) async {
    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(pos.dx, pos.dy, pos.dx, pos.dy),
      items: const [
        PopupMenuItem(value: 'rename', child: Text('Rename')),
        PopupMenuItem(value: 'remove', child: Text('Remove')),
        PopupMenuItem(value: 'reset_width', child: Text('Reset width')),
      ],
    );
    if (result == null) return;
    if (!mounted) return;
    if (result == 'remove') {
      ref.read(wbsProvider.notifier).removeColumn(c.id);
    } else if (result == 'reset_width') {
      ref.read(wbsProvider.notifier).resizeColumn(c.id, 140);
    } else if (result == 'rename') {
      final ctrl = TextEditingController(text: c.displayName);
      final v = await showDialog<String>(
          context: context,
          builder: (_) => AlertDialog(
                title: const Text('Rename column'),
                content: TextField(controller: ctrl),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, ctrl.text),
                      child: const Text('OK')),
                ],
              ));
      if (v != null && v.isNotEmpty) {
        c.displayName = v;
        // trigger rebuild
        ref.read(wbsProvider.notifier).resizeColumn(c.id, c.width);
      }
    }
  }

  void _showAddColumnDialog() async {
    final name = TextEditingController();
    final field = TextEditingController();
    ColumnType type = ColumnType.text;
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, set) {
        return AlertDialog(
          title: const Text('Add column'),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Display name')),
                TextField(
                    controller: field,
                    decoration: const InputDecoration(
                        labelText: 'Jira field ID (e.g. customfield_10020)')),
                const SizedBox(height: 8),
                DropdownButton<ColumnType>(
                  value: type,
                  isExpanded: true,
                  onChanged: (v) => set(() => type = v ?? ColumnType.text),
                  items: ColumnType.values
                      .map((t) => DropdownMenuItem(
                          value: t, child: Text(columnTypeToString(t))))
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Add')),
          ],
        );
      }),
    );
    if (res == true && name.text.isNotEmpty && field.text.isNotEmpty) {
      ref.read(wbsProvider.notifier).addColumn(ColumnSchema(
            id: 0,
            displayName: name.text,
            jiraFieldId: field.text,
            order: 0,
            type: type,
          ));
    }
  }
}

/// Type dropdown — click to pick from the unique types present in the
/// project plus the canonical Jira hierarchy. Mark dirty on change.
class _TypeDropdownCell extends StatelessWidget {
  final WbsRow row;
  final List<WbsRow> allRows;
  final ValueChanged<String> onChanged;
  const _TypeDropdownCell({
    super.key,
    required this.row,
    required this.allRows,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final candidates = <String>{
      '에픽',
      '작업',
      '하위 작업',
      ...allRows.map((r) => r.issueType),
    }.where((s) => s.isNotEmpty).toList()
      ..sort();
    return PopupMenuButton<String>(
      tooltip: 'Change type',
      initialValue: row.issueType,
      itemBuilder: (_) => [
        for (final t in candidates) PopupMenuItem(value: t, child: Text(t)),
      ],
      onSelected: onChanged,
      child: _typeCellInner(row),
    );
  }

  Widget _typeCellInner(WbsRow r) {
    final iconUrl = r.issueTypeIconUrl;
    final icon = (iconUrl != null && iconUrl.isNotEmpty)
        ? Image.network(
            iconUrl,
            width: 16,
            height: 16,
            errorBuilder: (_, __, ___) => _TypeFallbackIcon(type: r.issueType),
          )
        : _TypeFallbackIcon(type: r.issueType);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 16, height: 16, child: icon),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            r.issueType,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              decoration: r.isDone ? TextDecoration.lineThrough : null,
              color: r.isDone ? Colors.grey : null,
              fontWeight: r.isDirty ? FontWeight.w600 : null,
            ),
          ),
        ),
        const Icon(Icons.arrow_drop_down, size: 14, color: Colors.grey),
      ],
    );
  }
}

class _TypeFallbackIcon extends StatelessWidget {
  final String type;
  const _TypeFallbackIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final t = type.toLowerCase();
    IconData ico;
    Color color;
    if (t.contains('epic') || t.contains('에픽')) {
      ico = Icons.bolt;
      color = Colors.purple;
    } else if (t.contains('story') || t.contains('스토리')) {
      ico = Icons.bookmark;
      color = Colors.green;
    } else if (t.contains('sub') || t.contains('하위')) {
      ico = Icons.subdirectory_arrow_right;
      color = Colors.teal;
    } else {
      ico = Icons.check_box_outlined;
      color = Colors.blue;
    }
    return Icon(ico, size: 14, color: color);
  }
}

/// Status dropdown — three buckets (To Do / In Progress / Done) that
/// map to Jira `statusCategory`. Push translates to a transition.
class _StatusDropdownCell extends StatelessWidget {
  final WbsRow row;
  final ValueChanged<String> onChanged;
  const _StatusDropdownCell({
    super.key,
    required this.row,
    required this.onChanged,
  });

  static const _options = <(String, String)>[
    ('new', 'To Do'),
    ('indeterminate', 'In Progress'),
    ('done', 'Done'),
  ];

  Color _chipColor(String cat) {
    switch (cat) {
      case 'done':
        return Colors.green.shade100;
      case 'indeterminate':
        return Colors.blue.shade100;
      default:
        return Colors.grey.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = row.status.isNotEmpty
        ? row.status
        : _StatusDropdownCell._options
            .firstWhere((e) => e.$1 == row.statusCategory,
                orElse: () => ('new', 'To Do'))
            .$2;
    return PopupMenuButton<String>(
      tooltip: 'Change status',
      initialValue: row.statusCategory,
      itemBuilder: (_) => [
        for (final (cat, name) in _options)
          PopupMenuItem(value: cat, child: Text(name)),
      ],
      onSelected: onChanged,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: _chipColor(row.statusCategory),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: row.isDirty ? FontWeight.w600 : null,
                ),
              ),
            ),
            const Icon(Icons.arrow_drop_down, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

/// Inline-editable text cell. Borderless TextField that commits on
/// blur or Enter; Tab moves focus to the next cell natively.
class _InlineTextCell extends StatefulWidget {
  final String initial;
  final bool dimmed;
  final bool dirty;
  final String? hint;
  final ValueChanged<String> onCommit;
  const _InlineTextCell({
    super.key,
    required this.initial,
    required this.onCommit,
    this.dimmed = false,
    this.dirty = false,
    this.hint,
  });

  @override
  State<_InlineTextCell> createState() => _InlineTextCellState();
}

class _InlineTextCellState extends State<_InlineTextCell> {
  late TextEditingController _ctrl;
  late FocusNode _focus;
  late String _committed;

  @override
  void initState() {
    super.initState();
    _committed = widget.initial;
    _ctrl = TextEditingController(text: widget.initial);
    _focus = FocusNode();
    _focus.addListener(() {
      if (!_focus.hasFocus && _ctrl.text != _committed) {
        _committed = _ctrl.text;
        widget.onCommit(_ctrl.text);
      }
    });
  }

  @override
  void didUpdateWidget(covariant _InlineTextCell old) {
    super.didUpdateWidget(old);
    if (old.initial != widget.initial && !_focus.hasFocus) {
      _committed = widget.initial;
      _ctrl.text = widget.initial;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      focusNode: _focus,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: widget.hint,
        isDense: true,
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
      style: TextStyle(
        fontSize: 13,
        decoration: widget.dimmed ? TextDecoration.lineThrough : null,
        color: widget.dimmed ? Colors.grey : null,
        fontWeight: widget.dirty ? FontWeight.w600 : null,
      ),
      onSubmitted: (v) {
        if (v != _committed) {
          _committed = v;
          widget.onCommit(v);
        }
        _focus.nextFocus();
      },
    );
  }
}

/// Click → date picker. No textual entry to keep date semantics tight.
class _DateCell extends StatelessWidget {
  final DateTime? value;
  final bool dimmed;
  final bool dirty;
  final ValueChanged<DateTime?> onChanged;
  const _DateCell({
    required this.value,
    required this.onChanged,
    this.dimmed = false,
    this.dirty = false,
  });

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd');
    final label = value == null ? '–' : df.format(value!);
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 5),
          lastDate: DateTime(now.year + 5),
        );
        if (picked != null) onChanged(picked);
      },
      child: SizedBox(
        height: 32,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: TextStyle(
              decoration: dimmed ? TextDecoration.lineThrough : null,
              color: dimmed ? Colors.grey : null,
              fontWeight: dirty ? FontWeight.w600 : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _ResizableHeader extends StatefulWidget {
  final ColumnSchema column;
  final ValueChanged<double> onResize;
  final VoidCallback? onSortPressed;
  final bool isSorted;
  final bool ascending;
  const _ResizableHeader({
    required this.column,
    required this.onResize,
    this.onSortPressed,
    this.isSorted = false,
    this.ascending = true,
  });

  @override
  State<_ResizableHeader> createState() => _ResizableHeaderState();
}

class _ResizableHeaderState extends State<_ResizableHeader> {
  double? _startWidth;
  double? _startX;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.column.width,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              // Inner click target — guarantees the label area always
              // triggers sort even when the parent GestureDetector
              // misses (e.g. drag handle steals events).
              onTap: widget.onSortPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(widget.column.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    if (widget.isSorted) ...[
                      const SizedBox(width: 4),
                      Icon(
                        widget.ascending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 12,
                        color: Colors.indigo,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.resizeColumn,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) {
                _startWidth = widget.column.width;
                _startX = d.globalPosition.dx;
              },
              onHorizontalDragUpdate: (d) {
                if (_startWidth == null || _startX == null) return;
                final w = _startWidth! + (d.globalPosition.dx - _startX!);
                widget.onResize(w);
              },
              child: Container(width: 6, color: Colors.grey.shade300),
            ),
          ),
        ],
      ),
    );
  }
}
