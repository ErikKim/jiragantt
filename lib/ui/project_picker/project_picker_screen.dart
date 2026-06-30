import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../data/jira_repository.dart';

class ProjectPickerScreen extends ConsumerStatefulWidget {
  const ProjectPickerScreen({super.key});

  @override
  ConsumerState<ProjectPickerScreen> createState() => _ProjectPickerScreenState();
}

class _ProjectPickerScreenState extends ConsumerState<ProjectPickerScreen> {
  late Future<List<JiraProjectSummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(jiraRepositoryProvider).getProjects();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select project'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/setup'),
          ),
        ],
      ),
      body: FutureBuilder<List<JiraProjectSummary>>(
        future: _future,
        builder: (ctx, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No projects available'));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final p = list[i];
              return ListTile(
                title: Text(p.name),
                subtitle: Text(p.key),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final cfg = ref.read(appConfigProvider);
                  await ref.read(appConfigProvider.notifier).update(AppConfig(
                        baseUrl: cfg.baseUrl,
                        authMode: cfg.authMode,
                        username: cfg.username,
                        projectKey: p.key,
                        fieldMapping: cfg.fieldMapping,
                      ));
                  if (mounted) context.go('/workspace');
                },
              );
            },
          );
        },
      ),
    );
  }
}
