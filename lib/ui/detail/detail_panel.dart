import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../widgets/assignee_autocomplete.dart';
import '../wbs/wbs_providers.dart';

class DetailPanel extends ConsumerStatefulWidget {
  const DetailPanel({super.key});

  @override
  ConsumerState<DetailPanel> createState() => _DetailPanelState();
}

class _DetailPanelState extends ConsumerState<DetailPanel> {
  final _summary = TextEditingController();
  final _description = TextEditingController();
  DateTime? _start;
  DateTime? _due;
  String? _bound;
  final _df = DateFormat('yyyy-MM-dd');

  @override
  void dispose() {
    _summary.dispose();
    _description.dispose();
    super.dispose();
  }

  void _bind(String? key) {
    if (key == _bound) return;
    _bound = key;
    if (key == null) {
      _summary.text = '';
      _description.text = '';
      _start = null;
      _due = null;
      return;
    }
    final row = ref.read(wbsProvider).rows.firstWhere(
          (r) => r.key == key,
          orElse: () => ref.read(wbsProvider).rows.first,
        );
    _summary.text = row.summary;
    _description.text = row.customFields['description']?.toString() ?? '';
    _start = row.start;
    _due = row.due;
  }

  Future<DateTime?> _pickDate(DateTime? current) async {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedIssueProvider);
    _bind(selected);
    if (selected == null) {
      return const Center(child: Text('Select an issue'));
    }
    final row = ref.watch(wbsProvider).rows.firstWhere(
          (r) => r.key == selected,
          orElse: () => ref.read(wbsProvider).rows.first,
        );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(row.key,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(width: 8),
            // Type editor — same candidate set as the table's inline cell
            // (built-in three + whatever already appears in the project).
            PopupMenuButton<String>(
              tooltip: 'Change type',
              initialValue: row.issueType,
              itemBuilder: (ctx) {
                final types = <String>{
                  '에픽',
                  '작업',
                  '하위 작업',
                  ...ref.read(wbsProvider).rows.map((r) => r.issueType),
                }.where((s) => s.isNotEmpty).toList()
                  ..sort();
                return [
                  for (final t in types)
                    PopupMenuItem(value: t, child: Text(t)),
                ];
              },
              onSelected: (t) =>
                  ref.read(wbsProvider.notifier).updateIssueType(row.key, t),
              child: Chip(
                label: Text(row.issueType),
                avatar: const Icon(Icons.arrow_drop_down, size: 16),
              ),
            ),
            const SizedBox(width: 8),
            // Status editor — three Jira statusCategory buckets. Real
            // workflow transitions resolve at push time inside pushDirty.
            PopupMenuButton<String>(
              tooltip: 'Change status',
              initialValue: row.statusCategory,
              itemBuilder: (ctx) => const [
                PopupMenuItem(value: 'new', child: Text('To Do')),
                PopupMenuItem(
                    value: 'indeterminate', child: Text('In Progress')),
                PopupMenuItem(value: 'done', child: Text('Done')),
              ],
              onSelected: (cat) => ref
                  .read(wbsProvider.notifier)
                  .updateStatusCategory(row.key, cat),
              child: Chip(
                label: Text(row.status),
                avatar: const Icon(Icons.arrow_drop_down, size: 16),
              ),
            ),
            const Spacer(),
            if (row.isDirty)
              const Chip(
                  label: Text('dirty'),
                  backgroundColor: Color(0xFFFFE0B2)),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _summary,
            decoration: const InputDecoration(
              labelText: 'Summary',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          // Assignee picker — searches Jira users and writes back the
          // Cloud accountId (or DC username). Pick fires immediately,
          // mirroring the inline table cell so we don't need a separate
          // commit step here.
          AssigneeAutocomplete(
            key: ValueKey('detail-assignee-${row.key}'),
            row: row,
            dirty: row.isDirty,
            style: AssigneePickerStyle.field,
            onPicked: (id, name) =>
                ref.read(wbsProvider.notifier).updateAssignee(row.key, id, name),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(_start == null ? 'Start: —' : 'Start: ${_df.format(_start!)}'),
                onPressed: () async {
                  final v = await _pickDate(_start);
                  if (v != null) setState(() => _start = v);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.event, size: 16),
                label: Text(_due == null ? 'Due: —' : 'Due: ${_df.format(_due!)}'),
                onPressed: () async {
                  final v = await _pickDate(_due);
                  if (v != null) setState(() => _due = v);
                },
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Description (Markdown)',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            FilledButton.icon(
              onPressed: () async {
                await ref.read(wbsProvider.notifier).updateFields(row.key, {
                  'summary': _summary.text,
                });
                await ref
                    .read(wbsProvider.notifier)
                    .updateDates(row.key, _start, _due);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved locally (push to sync).')));
                }
              },
              icon: const Icon(Icons.save),
              label: const Text('Save (local)'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () =>
                  ref.read(selectedIssueProvider.notifier).state = null,
              icon: const Icon(Icons.close),
              label: const Text('Close'),
            ),
          ]),
        ],
      ),
    );
  }
}
