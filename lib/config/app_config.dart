import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/portable_paths.dart';
import '../domain/jira_field_mapping.dart';

/// Persisted application configuration (non-secret part saved in
/// `data/config.json`; PAT is stored via `flutter_secure_storage`).
class AppConfig {
  String baseUrl;
  String authMode; // "PAT" | "Basic"
  String username;
  String? projectKey;
  JiraFieldMapping fieldMapping;
  List<CustomColumnSpec> customColumns;

  AppConfig({
    this.baseUrl = '',
    this.authMode = 'PAT',
    this.username = '',
    this.projectKey,
    JiraFieldMapping? fieldMapping,
    List<CustomColumnSpec>? customColumns,
  })  : fieldMapping = fieldMapping ?? const JiraFieldMapping(),
        customColumns = customColumns ?? <CustomColumnSpec>[];

  Map<String, dynamic> toJson() => {
        'baseUrl': baseUrl,
        'authMode': authMode,
        'username': username,
        'projectKey': projectKey,
        'fieldMapping': fieldMapping.toJson(),
        'customColumns': customColumns.map((c) => c.toJson()).toList(),
      };

  factory AppConfig.fromJson(Map<String, dynamic> j) => AppConfig(
        baseUrl: (j['baseUrl'] as String?) ?? '',
        authMode: (j['authMode'] as String?) ?? 'PAT',
        username: (j['username'] as String?) ?? '',
        projectKey: j['projectKey'] as String?,
        fieldMapping: j['fieldMapping'] is Map<String, dynamic>
            ? JiraFieldMapping.fromJson(j['fieldMapping'] as Map<String, dynamic>)
            : const JiraFieldMapping(),
        customColumns: (j['customColumns'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map(CustomColumnSpec.fromJson)
                .toList() ??
            <CustomColumnSpec>[],
      );

  bool get isConfigured => baseUrl.isNotEmpty && username.isNotEmpty;
}

/// Config loader/saver bound to `data/config.json`.
class AppConfigStore {
  static const _secretsKey = 'jira_pat';
  final FlutterSecureStorage _secure;

  AppConfigStore({FlutterSecureStorage? secure})
      : _secure = secure ?? const FlutterSecureStorage();

  Future<AppConfig> load() async {
    final f = configFile();
    if (!await f.exists()) return AppConfig();
    try {
      final txt = await f.readAsString();
      final json = jsonDecode(txt) as Map<String, dynamic>;
      return AppConfig.fromJson(json);
    } catch (_) {
      return AppConfig();
    }
  }

  Future<void> save(AppConfig cfg) async {
    final f = configFile();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(const JsonEncoder.withIndent('  ').convert(cfg.toJson()));
    if (await f.exists()) {
      await f.delete();
    }
    await tmp.rename(f.path);
  }

  Future<String?> readPat() => _secure.read(key: _secretsKey);
  Future<void> writePat(String value) => _secure.write(key: _secretsKey, value: value);
  Future<void> clearPat() => _secure.delete(key: _secretsKey);
}

/// Riverpod state notifier for live config updates.
class AppConfigNotifier extends StateNotifier<AppConfig> {
  final AppConfigStore store;
  AppConfigNotifier(this.store, AppConfig initial) : super(initial);

  Future<void> update(AppConfig next) async {
    state = next;
    await store.save(next);
  }
}

/// Provider scope root — created in main.dart after an initial load.
final appConfigStoreProvider = Provider<AppConfigStore>((ref) => AppConfigStore());
final appConfigProvider =
    StateNotifierProvider<AppConfigNotifier, AppConfig>((ref) {
  throw UnimplementedError('appConfigProvider must be overridden in ProviderScope');
});
