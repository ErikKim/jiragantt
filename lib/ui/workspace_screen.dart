import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/app_config.dart';
import '../data/jira_repository.dart' show JiraUserSummary, jiraRepositoryProvider;
import 'detail/detail_panel.dart';
import 'gantt/gantt_view.dart';
import 'sync/sync_panel.dart';
import 'wbs/wbs_providers.dart';
import 'wbs/wbs_table.dart';

class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // 1. Hydrate from local cache first so we know whether the
      //    previous session left dirty changes behind.
      await ref.read(wbsProvider.notifier).bootstrapFromCache();
      if (!mounted) return;
      final dirty = ref.read(wbsProvider).dirtyCount;
      if (dirty > 0) {
        final action = await _askResolveStartupDirty(dirty);
        if (!mounted) return;
        if (action == 'sync') {
          await ref.read(wbsProvider.notifier).saveAll();
        } else if (action == 'discard') {
          await ref.read(wbsProvider.notifier).discardLocal();
          return; // discardLocal already calls load()
        }
      }
      // 2. Refresh from server.
      if (mounted) await ref.read(wbsProvider.notifier).load();
    });
  }

  Future<String?> _askResolveStartupDirty(int n) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('저장되지 않은 로컬 변경사항이 있습니다'),
        content: Text(
            '이전 세션에서 $n개의 이슈에 변경사항이 남아 있습니다.\n\n'
            '서버에 동기화 — 변경을 Jira에 업로드합니다.\n'
            '취소 — 로컬 변경을 버리고 서버 상태로 되돌립니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'discard'),
            child: const Text('취소 (Discard)'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'sync'),
            child: const Text('동기화 (Sync)'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(appConfigProvider);
    final selected = ref.watch(selectedIssueProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('jiragantt — ${cfg.projectKey ?? '(no project)'}'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(icon: Icon(Icons.account_tree), text: 'WBS'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Gantt'),
            Tab(icon: Icon(Icons.sync), text: 'Sync'),
          ],
        ),
        actions: [
          _BulkEditButton(),
          _SaveAllButton(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Pull from Jira',
            onPressed: () => ref.read(wbsProvider.notifier).load(),
          ),
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: 'Switch project',
            onPressed: () => context.go('/projects'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/setup'),
          ),
        ],
      ),
      body: Builder(builder: (ctx) {
        // Surface load() errors in a banner so the user isn't staring
        // at an empty grid wondering whether they're offline.
        final err = ref.watch(wbsProvider.select((s) => s.error));
        if (err != null) {
          return Column(children: [
            MaterialBanner(
              backgroundColor: Colors.red.shade50,
              content: Text('Pull failed: $err'),
              actions: [
                TextButton(
                  onPressed: () => ref.read(wbsProvider.notifier).load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
            Expanded(child: _buildBody(selected)),
          ]);
        }
        return _buildBody(selected);
      }),
    );
  }

  Widget _buildBody(String? selected) {
    return Row(children: [
      Expanded(
        flex: 3,
        child: TabBarView(
          controller: _tab,
          children: const [
            WbsTable(),
            GanttView(),
            SyncPanel(),
          ],
        ),
      ),
      if (selected != null)
        Container(
          width: 360,
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: Colors.grey.shade300)),
          ),
          child: const DetailPanel(),
        ),
    ]);
  }
}

/// AppBar action shown when ≥1 row is selected. Opens a one-shot
/// bulk-edit dialog that applies a single field change to every
/// selected row.
class _BulkEditButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(wbsProvider.select((s) => s.selectedCount));
    if (n == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.edit_note),
        label: Text('Bulk edit ($n)'),
        onPressed: () => _BulkEditDialog.show(context, ref),
      ),
    );
  }
}

class _BulkEditDialog {
  static Future<void> show(BuildContext context, WidgetRef ref) async {
    String field = 'statusCategory';
    String? statusVal = 'done';
    String? priorityVal;
    String? typeVal;
    String labelsVal = '';
    DateTime? dateVal;
    JiraUserSummary? userVal;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setLocal) {
          Widget valueEditor() {
            switch (field) {
              case 'statusCategory':
                return DropdownButton<String>(
                  value: statusVal,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'new', child: Text('To Do')),
                    DropdownMenuItem(
                        value: 'indeterminate', child: Text('In Progress')),
                    DropdownMenuItem(value: 'done', child: Text('Done')),
                  ],
                  onChanged: (v) => setLocal(() => statusVal = v),
                );
              case 'priority':
                return DropdownButton<String>(
                  value: priorityVal,
                  hint: const Text('Pick priority'),
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'Highest', child: Text('Highest')),
                    DropdownMenuItem(value: 'High', child: Text('High')),
                    DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'Low', child: Text('Low')),
                    DropdownMenuItem(value: 'Lowest', child: Text('Lowest')),
                  ],
                  onChanged: (v) => setLocal(() => priorityVal = v),
                );
              case 'issueType':
                final candidates = <String>{
                  '에픽',
                  '작업',
                  '하위 작업',
                  ...ref.read(wbsProvider).rows.map((r) => r.issueType),
                }.toList()
                  ..sort();
                return DropdownButton<String>(
                  value: typeVal,
                  hint: const Text('Pick type'),
                  isExpanded: true,
                  items: [
                    for (final t in candidates)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setLocal(() => typeVal = v),
                );
              case 'labels':
                return TextField(
                  decoration: const InputDecoration(
                    labelText: 'Labels (comma-separated)',
                    hintText: 'backend, urgent',
                  ),
                  onChanged: (v) => labelsVal = v,
                );
              case 'assignee':
                return RawAutocomplete<JiraUserSummary>(
                  displayStringForOption: (u) => u.displayName,
                  optionsBuilder: (val) async {
                    return ref
                        .read(jiraRepositoryProvider)
                        .searchUsers(val.text.trim());
                  },
                  fieldViewBuilder: (ctx, c, f, _) => TextField(
                    controller: c,
                    focusNode: f,
                    decoration: const InputDecoration(
                        labelText: 'Search Jira user'),
                  ),
                  onSelected: (u) => setLocal(() => userVal = u),
                  optionsViewBuilder: (ctx, onSelected, options) => Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                            maxHeight: 200, maxWidth: 320),
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final u in options)
                              ListTile(
                                dense: true,
                                title: Text(u.displayName),
                                subtitle: u.email != null
                                    ? Text(u.email!,
                                        style: const TextStyle(fontSize: 11))
                                    : null,
                                onTap: () => onSelected(u),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              case 'start':
              case 'due':
                return Row(children: [
                  Expanded(
                    child: Text(dateVal == null
                        ? '(no date picked)'
                        : '${dateVal!.year}-${dateVal!.month.toString().padLeft(2, '0')}-${dateVal!.day.toString().padLeft(2, '0')}'),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: const Text('Pick'),
                    onPressed: () async {
                      final now = DateTime.now();
                      final p = await showDatePicker(
                        context: ctx,
                        initialDate: dateVal ?? now,
                        firstDate: DateTime(now.year - 5),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (p != null) setLocal(() => dateVal = p);
                    },
                  ),
                ]);
              default:
                return const SizedBox.shrink();
            }
          }

          return AlertDialog(
            title: Text(
                'Bulk edit — ${ref.read(wbsProvider).selectedCount} 이슈'),
            content: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    value: field,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                          value: 'statusCategory', child: Text('Status')),
                      DropdownMenuItem(
                          value: 'priority', child: Text('Priority')),
                      DropdownMenuItem(
                          value: 'issueType', child: Text('Type')),
                      DropdownMenuItem(
                          value: 'assignee', child: Text('Assignee')),
                      DropdownMenuItem(value: 'labels', child: Text('Labels')),
                      DropdownMenuItem(value: 'start', child: Text('Start')),
                      DropdownMenuItem(value: 'due', child: Text('Due')),
                    ],
                    onChanged: (v) => setLocal(() => field = v ?? field),
                  ),
                  const SizedBox(height: 12),
                  valueEditor(),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('취소'),
              ),
              FilledButton(
                onPressed: () async {
                  final patch = <String, dynamic>{};
                  switch (field) {
                    case 'statusCategory':
                      patch['statusCategory'] = statusVal;
                      break;
                    case 'priority':
                      patch['priority'] = priorityVal;
                      break;
                    case 'issueType':
                      patch['issueType'] = typeVal;
                      break;
                    case 'labels':
                      // labels not implemented in copyWith path here;
                      // we still wire it through bulkUpdate's patch map
                      // for future expansion.
                      break;
                    case 'assignee':
                      patch['assigneeName'] = userVal?.writeBackId;
                      patch['assigneeDisplay'] = userVal?.displayName;
                      break;
                    case 'start':
                      patch['start'] = dateVal;
                      break;
                    case 'due':
                      patch['due'] = dateVal;
                      break;
                  }
                  patch.removeWhere((_, v) => v == null);
                  await ref
                      .read(wbsProvider.notifier)
                      .bulkUpdateSelected(patch);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Apply'),
              ),
            ],
          );
        });
      },
    );
  }
}

/// AppBar action that pushes every locally-dirty issue to Jira at once.
/// Shows the dirty count as a badge and surfaces success/failure via
/// SnackBar.
class _SaveAllButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirty = ref.watch(wbsProvider.select((s) => s.dirtyCount));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilledButton.icon(
        icon: const Icon(Icons.save),
        label: Text(dirty > 0 ? 'Save ($dirty)' : 'Save'),
        onPressed: dirty == 0
            ? null
            : () async {
                final messenger = ScaffoldMessenger.of(context);
                messenger.showSnackBar(const SnackBar(
                  content: Text('Pushing changes to Jira…'),
                  duration: Duration(seconds: 1),
                ));
                final r =
                    await ref.read(wbsProvider.notifier).saveAll();
                messenger.clearSnackBars();
                String msg;
                if (r.fail == 0) {
                  msg = '✓ Saved ${r.ok} issue(s) to Jira';
                } else {
                  // Show the first error's first line so users have a
                  // diagnostic (e.g. "403 Forbidden", "transition not
                  // allowed") instead of just the failed key list.
                  final reason = (r.firstError ?? '')
                      .split('\n')
                      .firstWhere((l) => l.trim().isNotEmpty,
                          orElse: () => '')
                      .trim();
                  final tail = reason.isEmpty ? '' : ' — $reason';
                  msg =
                      '⚠ Saved ${r.ok}, failed ${r.fail}: ${r.failedKeys.join(", ")}$tail';
                }
                messenger.showSnackBar(SnackBar(
                  content: Text(msg),
                  backgroundColor:
                      r.fail == 0 ? Colors.green.shade700 : Colors.red.shade700,
                  duration: r.fail == 0
                      ? const Duration(seconds: 3)
                      : const Duration(seconds: 8),
                ));
              },
      ),
    );
  }
}
