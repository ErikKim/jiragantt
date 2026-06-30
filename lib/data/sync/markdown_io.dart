import 'dart:io';

import 'package:jiragantt/domain/wbs_row.dart';

/// Result of a markdown import.
class MarkdownImportResult {
  final String? projectKey;
  final DateTime? exportedAt;
  final List<WbsRow> rows;
  final List<String> warnings;
  const MarkdownImportResult({
    required this.projectKey,
    required this.exportedAt,
    required this.rows,
    this.warnings = const [],
  });
}

class MarkdownIo {
  /// Render rows to a deterministic GFM table string.
  ///
  /// Hierarchy is encoded by indenting the `Summary` cell with `  ` per depth
  /// level. Hierarchy depth is derived from `parentKey` chains within [rows].
  static String exportString({
    required List<WbsRow> rows,
    required String projectKey,
    required DateTime exportedAt,
    required String baseUrl,
  }) {
    final depthByKey = _computeDepth(rows);

    final buf = StringBuffer();
    buf.writeln(
        '<!-- jiragantt:meta projectKey=$projectKey exportedAt=${exportedAt.toUtc().toIso8601String()} -->');
    buf.writeln();
    buf.writeln(
        '# WBS Export — $projectKey (${_isoDate(exportedAt)})');
    buf.writeln();

    // Header
    buf.writeln(
        '| Key | Summary | Type | Status | Start | Due | Progress | Assignee | Parent | Done |');
    buf.writeln('|-----|---------|------|--------|-------|-----|----------|----------|--------|------|');

    for (final r in rows) {
      final depth = depthByKey[r.key] ?? 0;
      final indent = '  ' * depth;
      final keyLink = baseUrl.isEmpty
          ? r.key
          : '[${r.key}]($baseUrl/browse/${r.key})';
      final done = r.isDone || r.progressPercent >= 100 ? '[x]' : '[ ]';
      final cells = <String>[
        keyLink,
        '$indent${_escape(r.summary)}',
        _escape(r.issueType),
        _escape(r.status),
        _isoDate(r.start),
        _isoDate(r.due),
        '${r.progressPercent}%',
        _escape(r.assigneeName ?? ''),
        _escape(r.parentKey ?? ''),
        done,
      ];
      buf.writeln('| ${cells.join(' | ')} |');
    }
    return buf.toString();
  }

  static Future<File> exportFile({
    required String path,
    required List<WbsRow> rows,
    required String projectKey,
    required DateTime exportedAt,
    required String baseUrl,
  }) async {
    final txt = exportString(
      rows: rows,
      projectKey: projectKey,
      exportedAt: exportedAt,
      baseUrl: baseUrl,
    );
    final f = File(path);
    await f.parent.create(recursive: true);
    await f.writeAsString(txt, flush: true);
    return f;
  }

  /// Parse markdown contents back into rows. The first GFM-style pipe table is
  /// taken as the source of truth; other tables/headings are ignored.
  static MarkdownImportResult importString(
    String input, {
    String defaultProjectKey = '',
  }) {
    // Force \n line endings.
    final lines = input.replaceAll('\r\n', '\n').split('\n');
    String? projectKey;
    DateTime? exportedAt;

    // Meta comment: <!-- jiragantt:meta key=value ... -->
    for (final l in lines) {
      final m = RegExp(r'<!--\s*jiragantt:meta\s+(.*?)-->').firstMatch(l);
      if (m != null) {
        final kvs = m.group(1)!.trim().split(RegExp(r'\s+'));
        for (final kv in kvs) {
          final eq = kv.indexOf('=');
          if (eq < 0) continue;
          final k = kv.substring(0, eq).trim();
          final v = kv.substring(eq + 1).trim();
          if (k == 'projectKey') projectKey = v;
          if (k == 'exportedAt') exportedAt = DateTime.tryParse(v);
        }
        break;
      }
    }

    // Find first table block.
    final tableLines = <String>[];
    var inTable = false;
    for (final l in lines) {
      final t = l.trim();
      if (t.startsWith('|') && t.endsWith('|')) {
        tableLines.add(t);
        inTable = true;
      } else if (inTable) {
        break;
      }
    }
    if (tableLines.length < 2) {
      return MarkdownImportResult(
        projectKey: projectKey,
        exportedAt: exportedAt,
        rows: const [],
        warnings: const ['No GFM table found'],
      );
    }
    final headerCells = _splitRow(tableLines[0]);
    // Second line is alignment row.
    final dataRows = tableLines.skip(2).toList();

    final colIndex = <String, int>{};
    for (var i = 0; i < headerCells.length; i++) {
      colIndex[headerCells[i].trim()] = i;
    }

    int? col(String name) => colIndex[name];

    final rows = <WbsRow>[];
    final warnings = <String>[];
    for (var rIdx = 0; rIdx < dataRows.length; rIdx++) {
      final cells = _splitRow(dataRows[rIdx]);
      String? cell(String name) {
        final i = col(name);
        if (i == null || i >= cells.length) return null;
        return cells[i].trim();
      }

      final keyRaw = cell('Key') ?? '';
      final key = _extractKey(keyRaw);
      final summary = (cell('Summary') ?? '').trimLeft();
      if (key.isEmpty && summary.isEmpty) continue;

      final status = cell('Status') ?? '';
      final done = cell('Done') ?? '[ ]';
      final progress = _parseInt(cell('Progress')) ?? 0;
      final isDone = done.contains('x') || done.contains('X');
      final cat = isDone ? 'done' : _categoryFromStatus(status);

      rows.add(WbsRow(
        key: key.isEmpty ? '__ADDED__$rIdx' : key,
        projectKey: projectKey ?? defaultProjectKey,
        summary: summary,
        issueType: cell('Type') ?? 'Task',
        status: status,
        statusCategory: cat,
        start: _parseDate(cell('Start')),
        due: _parseDate(cell('Due')),
        progressPercent: progress.clamp(0, 100),
        assigneeName: _nullIfEmpty(cell('Assignee')),
        parentKey: _nullIfEmpty(cell('Parent')),
        updatedRemote: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      ));
    }

    return MarkdownImportResult(
      projectKey: projectKey,
      exportedAt: exportedAt,
      rows: rows,
      warnings: warnings,
    );
  }

  static Future<MarkdownImportResult> importFile(String path,
      {String defaultProjectKey = ''}) async {
    final txt = await File(path).readAsString();
    return importString(txt, defaultProjectKey: defaultProjectKey);
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  static List<String> _splitRow(String line) {
    var t = line.trim();
    if (t.startsWith('|')) t = t.substring(1);
    if (t.endsWith('|')) t = t.substring(0, t.length - 1);
    return t
        .split(RegExp(r'(?<!\\)\|'))
        .map((c) => c.replaceAll(r'\|', '|'))
        .toList();
  }

  static String _escape(String s) {
    return s
        .replaceAll('\\', r'\\')
        .replaceAll('|', r'\|')
        .replaceAll('\n', ' ')
        .replaceAll('\r', '');
  }

  static String _extractKey(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return '';
    // [PROJ-123](url) form
    final m = RegExp(r'^\[([^\]]+)\]').firstMatch(t);
    if (m != null) return m.group(1)!.trim();
    return t;
  }

  static DateTime? _parseDate(String? s) {
    if (s == null || s.isEmpty) return null;
    final t = s.trim();
    if (t.isEmpty) return null;
    return DateTime.tryParse(t);
  }

  static int? _parseInt(String? s) {
    if (s == null) return null;
    final t = s.trim();
    if (t.isEmpty) return null;
    final cleaned = t.endsWith('%') ? t.substring(0, t.length - 1) : t;
    return int.tryParse(cleaned) ?? double.tryParse(cleaned)?.toInt();
  }

  static String? _nullIfEmpty(String? s) {
    if (s == null) return null;
    final t = s.trim();
    return t.isEmpty ? null : t;
  }

  static String _isoDate(DateTime? d) {
    if (d == null) return '';
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _categoryFromStatus(String status) {
    final s = status.toLowerCase();
    if (s == 'done' || s == 'closed' || s == 'resolved') return 'done';
    if (s == 'to do' || s == 'todo' || s == 'open' || s == 'new') return 'new';
    if (s.isEmpty) return 'new';
    return 'indeterminate';
  }

  static Map<String, int> _computeDepth(List<WbsRow> rows) {
    final byKey = {for (final r in rows) r.key: r};
    final depth = <String, int>{};
    int compute(String key, Set<String> seen) {
      if (depth.containsKey(key)) return depth[key]!;
      if (seen.contains(key)) {
        depth[key] = 0;
        return 0;
      }
      final r = byKey[key];
      if (r == null || r.parentKey == null || !byKey.containsKey(r.parentKey)) {
        depth[key] = 0;
        return 0;
      }
      seen.add(key);
      final d = 1 + compute(r.parentKey!, seen);
      depth[key] = d;
      return d;
    }

    for (final r in rows) {
      compute(r.key, <String>{});
    }
    return depth;
  }
}
