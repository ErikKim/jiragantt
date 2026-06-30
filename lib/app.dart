import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'config/app_config.dart';
import 'ui/project_picker/project_picker_screen.dart';
import 'ui/setup/setup_screen.dart';
import 'ui/wbs/wbs_providers.dart';
import 'ui/workspace_screen.dart';

/// Root navigator key — held outside the router so [didRequestAppExit]
/// can reach into the live widget tree to surface the dirty-changes
/// dialog. GoRouter wires it back into [MaterialApp.router].
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        redirect: (ctx, state) {
          final cfg = ref.read(appConfigProvider);
          if (!cfg.isConfigured) return '/setup';
          if (cfg.projectKey == null) return '/projects';
          return '/workspace';
        },
      ),
      GoRoute(path: '/setup', builder: (_, __) => const SetupScreen()),
      GoRoute(
          path: '/projects', builder: (_, __) => const ProjectPickerScreen()),
      GoRoute(path: '/workspace', builder: (_, __) => const WorkspaceScreen()),
    ],
  );
});

class JiraGanttApp extends ConsumerStatefulWidget {
  const JiraGanttApp({super.key});

  @override
  ConsumerState<JiraGanttApp> createState() => _JiraGanttAppState();
}

class _JiraGanttAppState extends ConsumerState<JiraGanttApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Triggered on Cmd+Q, window-close, or any platform-initiated
  /// shutdown (Flutter 3.10+). We block exit until the user picks
  /// sync / discard / cancel for any locally-dirty rows.
  @override
  Future<AppExitResponse> didRequestAppExit() async {
    final dirty = ref.read(wbsProvider).dirtyCount;
    if (dirty == 0) return AppExitResponse.exit;

    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return AppExitResponse.exit;

    final answer = await showDialog<String>(
      context: ctx,
      barrierDismissible: false,
      builder: (dctx) => AlertDialog(
        title: const Text('저장되지 않은 변경사항이 있습니다'),
        content: Text(
            '$dirty개 이슈가 아직 Jira에 동기화되지 않았습니다.\n\n'
            '동기화 — 모든 변경을 Jira에 업로드한 뒤 종료\n'
            '버리기 — 로컬 변경을 폐기하고 종료\n'
            '취소 — 종료를 취소'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, 'cancel'),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, 'discard'),
            child: const Text('버리고 종료'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, 'sync'),
            child: const Text('동기화 후 종료'),
          ),
        ],
      ),
    );

    if (answer == 'sync') {
      try {
        await ref.read(wbsProvider.notifier).saveAll();
      } catch (_) {
        // If push fails the user can re-trigger from the app; we
        // still let exit proceed.
      }
      return AppExitResponse.exit;
    }
    if (answer == 'discard') {
      try {
        await ref.read(wbsProvider.notifier).discardLocal();
      } catch (_) {}
      return AppExitResponse.exit;
    }
    return AppExitResponse.cancel;
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'jiragantt',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      routerConfig: router,
    );
  }
}
