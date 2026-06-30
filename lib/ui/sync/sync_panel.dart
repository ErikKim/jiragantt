import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/jira_repository.dart';
import '../../domain/sync_plan.dart';
import '../wbs/wbs_providers.dart';

class SyncPanel extends ConsumerStatefulWidget {
  const SyncPanel({super.key});

  @override
  ConsumerState<SyncPanel> createState() => _SyncPanelState();
}

class _SyncPanelState extends ConsumerState<SyncPanel> {
  SyncPlan? _plan;
  String? _planSource;
  bool _busy = false;
  String? _status;

  Future<void> _pull() async {
    setState(() {
      _busy = true;
      _status = 'Pulling…';
    });
    try {
      await ref.read(wbsProvider.notifier).load();
      setState(() => _status = 'Pull complete.');
    } catch (e) {
      setState(() => _status = 'Pull failed: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _previewPush() async {
    setState(() {
      _busy = true;
      _status = 'Building plan…';
    });
    try {
      final repo = ref.read(jiraRepositoryProvider);
      final plan = await repo.planPush();
      setState(() {
        _plan = plan;
        _planSource = 'push';
        _status = 'Preview ready (${plan.items.length} item(s)).';
      });
    } catch (e) {
      setState(() => _status = 'Plan failed: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _applyPlan() async {
    final p = _plan;
    if (p == null) return;
    setState(() {
      _busy = true;
      _status = 'Applying…';
    });
    try {
      final repo = ref.read(jiraRepositoryProvider);
      await repo.applyPlan(p);
      if (_planSource == 'push') {
        await repo.pushDirty();
      }
      await ref.read(wbsProvider.notifier).load();
      setState(() {
        _plan = null;
        _planSource = null;
        _status = 'Applied.';
      });
    } catch (e) {
      setState(() => _status = 'Apply failed: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _export(String format) async {
    setState(() {
      _busy = true;
      _status = 'Exporting…';
    });
    try {
      final repo = ref.read(jiraRepositoryProvider);
      final path = await repo.exportFile(format: format);
      setState(() => _status = 'Exported: $path');
    } catch (e) {
      setState(() => _status = 'Export failed: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'md'],
    );
    if (res == null || res.files.single.path == null) return;
    setState(() {
      _busy = true;
      _status = 'Parsing import…';
    });
    try {
      final repo = ref.read(jiraRepositoryProvider);
      final plan = await repo.importFilePlan(res.files.single.path!);
      setState(() {
        _plan = plan;
        _planSource = 'import';
        _status = 'Import preview (${plan.items.length}).';
      });
    } catch (e) {
      setState(() => _status = 'Import failed: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(
            onPressed: _busy ? null : _pull,
            icon: const Icon(Icons.cloud_download),
            label: const Text('Pull'),
          ),
          FilledButton.icon(
            onPressed: _busy ? null : _previewPush,
            icon: const Icon(Icons.preview),
            label: const Text('Preview push'),
          ),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _export('xlsx'),
            icon: const Icon(Icons.table_view),
            label: const Text('Export .xlsx'),
          ),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _export('md'),
            icon: const Icon(Icons.description),
            label: const Text('Export .md'),
          ),
          OutlinedButton.icon(
            onPressed: _busy ? null : _import,
            icon: const Icon(Icons.file_upload),
            label: const Text('Import…'),
          ),
        ]),
      ),
      if (_status != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(_status!,
              style: const TextStyle(fontStyle: FontStyle.italic)),
        ),
      const Divider(),
      Expanded(child: _planTable()),
      if (_plan != null && _plan!.items.isNotEmpty)
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Text(
                'add ${_plan!.toAdd.length} | update ${_plan!.toUpdate.length} | delete ${_plan!.toDelete.length} | conflict ${_plan!.conflicts.length}'),
            const Spacer(),
            OutlinedButton(
              onPressed: () => setState(() {
                _plan = null;
                _planSource = null;
              }),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: _busy ? null : _applyPlan,
              icon: const Icon(Icons.check),
              label: const Text('Apply'),
            ),
          ]),
        ),
    ]);
  }

  Widget _planTable() {
    final p = _plan;
    if (p == null) {
      return const Center(child: Text('No plan — Pull or Preview push first.'));
    }
    if (p.items.isEmpty) {
      return const Center(child: Text('Nothing to sync.'));
    }
    return ListView.separated(
      itemCount: p.items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final it = p.items[i];
        Color color;
        switch (it.action) {
          case SyncAction.add:
            color = Colors.green.shade100;
            break;
          case SyncAction.update:
            color = Colors.amber.shade100;
            break;
          case SyncAction.delete:
            color = Colors.red.shade100;
            break;
          case SyncAction.conflict:
            color = Colors.deepOrange.shade100;
            break;
          case SyncAction.noop:
            color = Colors.grey.shade100;
        }
        return Container(
          color: color,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(children: [
            SizedBox(
                width: 100,
                child: Text(it.action.name,
                    style: const TextStyle(fontWeight: FontWeight.w600))),
            SizedBox(width: 120, child: Text(it.key ?? '(new)')),
            Expanded(child: Text(it.after.toString())),
            if (it.conflictFields.isNotEmpty)
              Text('!! ${it.conflictFields.join(', ')}',
                  style: const TextStyle(color: Colors.redAccent)),
          ]),
        );
      },
    );
  }
}
