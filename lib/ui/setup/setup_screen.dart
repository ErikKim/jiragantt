import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../data/jira_repository.dart';
import '../../main.dart' show jiraPatProvider;

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _baseUrl;
  late final TextEditingController _username;
  late final TextEditingController _pat;
  late final TextEditingController _startDate;
  late final TextEditingController _epicLink;
  String _authMode = 'PAT';
  bool _testing = false;
  String? _testMessage;
  bool _testOk = false;

  @override
  void initState() {
    super.initState();
    final cfg = ref.read(appConfigProvider);
    _baseUrl = TextEditingController(text: cfg.baseUrl);
    _username = TextEditingController(text: cfg.username);
    _pat = TextEditingController();
    _startDate = TextEditingController(text: cfg.fieldMapping.startDateField);
    _epicLink = TextEditingController(text: cfg.fieldMapping.epicLinkField);
    _authMode = cfg.authMode;
    // Try to pre-fill PAT if saved.
    ref.read(appConfigStoreProvider).readPat().then((v) {
      if (v != null && mounted) _pat.text = v;
    });
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    _username.dispose();
    _pat.dispose();
    _startDate.dispose();
    _epicLink.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _testing = true;
      _testMessage = null;
    });
    // Persist first so the repo can read current config.
    await _persist();
    final repo = ref.read(jiraRepositoryProvider);
    final r = await repo.checkConnection();
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testMessage = r.message;
      _testOk = r.ok;
    });
  }

  Future<void> _persist() async {
    final cfg = ref.read(appConfigProvider);
    final next = AppConfig(
      baseUrl: _baseUrl.text.trim(),
      authMode: _authMode,
      username: _username.text.trim(),
      projectKey: cfg.projectKey,
      fieldMapping: cfg.fieldMapping,
    );
    await ref.read(appConfigProvider.notifier).update(next);
    if (_pat.text.isNotEmpty) {
      await ref.read(appConfigStoreProvider).writePat(_pat.text);
      // Trigger jiraRepositoryProvider rebuild with the new credentials.
      ref.read(jiraPatProvider.notifier).state = _pat.text;
    }
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;
    await _persist();
    if (!mounted) return;
    context.go('/projects');
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(appConfigProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup — Jira connection'),
        leading: cfg.isConfigured
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : context.go('/workspace'),
              )
            : null,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Jira Server / Data Center',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _baseUrl,
                    decoration: const InputDecoration(
                      labelText: 'Base URL',
                      hintText: 'https://jira.example.com',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Text('Auth mode:'),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _authMode,
                      items: const [
                        DropdownMenuItem(value: 'PAT', child: Text('Personal Access Token')),
                        DropdownMenuItem(value: 'Basic', child: Text('Basic (user + password)')),
                      ],
                      onChanged: (v) => setState(() => _authMode = v ?? 'PAT'),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _username,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pat,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: _authMode == 'PAT' ? 'Personal Access Token' : 'Password',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 24),
                  const Text('Custom field IDs',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _startDate,
                    decoration: const InputDecoration(
                      labelText: 'Start date field ID',
                      hintText: 'customfield_10015',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _epicLink,
                    decoration: const InputDecoration(
                      labelText: 'Epic Link field ID',
                      hintText: 'customfield_10008',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tip: run Test Connection then use the Project Picker to auto-detect field IDs (placeholder in mock mode).',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  if (_testMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _testOk ? Colors.green.shade50 : Colors.red.shade50,
                        border: Border.all(
                            color: _testOk ? Colors.green : Colors.red),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(_testMessage!,
                          style: TextStyle(
                              color: _testOk
                                  ? Colors.green.shade900
                                  : Colors.red.shade900)),
                    ),
                  const SizedBox(height: 16),
                  Row(children: [
                    OutlinedButton.icon(
                      onPressed: _testing ? null : _test,
                      icon: _testing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.wifi_tethering),
                      label: const Text('Test connection'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _saveAndContinue,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Save & continue'),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
