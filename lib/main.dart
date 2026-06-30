import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'data/jira_client.dart';
import 'data/jira_repository.dart';
import 'data/jira_repository_impl.dart';
import 'data/local_db.dart';

/// DEV ONLY — absolute path to a gitignored credentials file.
/// When present, [_seedFromDevCredentials] populates AppConfig + secure
/// storage so the app boots straight into the workspace. Drop the file
/// (or change the path) for a real deployment.
const _devCredentialsPath =
    '/Users/lovecielmac/workspace/ciel-harness/jiragantt/dev_credentials.json';

/// Returns the dev token if dev_credentials.json exists, else null.
/// Also writes config.json + (best-effort) secure storage so the
/// real flow keeps working once secure storage is unlocked.
Future<String?> _seedFromDevCredentials(AppConfigStore store) async {
  try {
    final f = File(_devCredentialsPath);
    if (!await f.exists()) return null;
    final raw = jsonDecode(await f.readAsString());
    if (raw is! Map) return null;
    final m = raw.cast<String, dynamic>();
    final seeded = AppConfig(
      baseUrl: (m['baseUrl'] ?? '') as String,
      authMode: (m['authMode'] ?? 'PAT') as String,
      username: (m['username'] ?? '') as String,
      projectKey: m['projectKey'] as String?,
    );
    await store.save(seeded);
    final tok = m['patOrToken'] as String?;
    if (tok != null && tok.isNotEmpty) {
      // Best-effort: keychain may prompt the user; if they dismiss it
      // we still return the in-memory token below so the run continues.
      try {
        await store.writePat(tok);
      } catch (_) {}
    }
    return tok;
  } catch (_) {
    return null;
  }
}

/// Reactive PAT slot. Setup screen calls
/// `ref.read(jiraPatProvider.notifier).state = newToken` after writing
/// to secure storage; that re-evaluates [jiraRepositoryProvider] so
/// subsequent calls hit the freshly-credentialed [JiraClient].
final jiraPatProvider = StateProvider<String?>((ref) => null);

/// Singleton drift database shared by the repository and any UI that
/// needs direct DAO access. Created once in [main] and overridden into
/// the [ProviderScope].
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
      'appDatabaseProvider must be overridden in ProviderScope');
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppConfigStore();
  final devToken = await _seedFromDevCredentials(store);
  final initialConfig = await store.load();
  // Prefer the dev token so a denied keychain prompt doesn't strand us.
  final initialPat = devToken ?? await store.readPat();
  final database = AppDatabase();

  runApp(
    ProviderScope(
      overrides: [
        appConfigStoreProvider.overrideWithValue(store),
        appConfigProvider
            .overrideWith((ref) => AppConfigNotifier(store, initialConfig)),
        appDatabaseProvider.overrideWithValue(database),
        jiraPatProvider.overrideWith((ref) => initialPat),
        jiraRepositoryProvider.overrideWith((ref) {
          final config = ref.watch(appConfigProvider);
          final pat = ref.watch(jiraPatProvider);
          final db = ref.watch(appDatabaseProvider);

          // Fall back to the in-memory mock when credentials are missing
          // (first launch, blank Setup screen). Setup screen will trigger
          // a re-evaluation by mutating jiraPatProvider after saving.
          if (pat == null || pat.isEmpty || config.baseUrl.isEmpty) {
            return JiraRepositoryMock();
          }

          final authMode = config.authMode == 'Basic'
              ? JiraAuthMode.basic
              : JiraAuthMode.pat;

          final client = JiraClient(
            baseUrl: config.baseUrl,
            token: pat,
            authMode: authMode,
            username:
                authMode == JiraAuthMode.basic ? config.username : null,
          );

          return JiraRepositoryImpl(
            client: client,
            database: db,
            config: config,
          );
        }),
      ],
      child: const JiraGanttApp(),
    ),
  );
}
