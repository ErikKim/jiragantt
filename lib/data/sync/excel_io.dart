import 'dart:io';

import 'package:excel/excel.dart';
import 'package:jiragantt/domain/wbs_row.dart';

/// Placeholder cell token. An Excel cell containing exactly this string means
/// "do not change this field" on import. An empty cell means "clear".
const String kKeepPlaceholder = '(keep)';

/// App version stamped into the `_Meta` sheet.
const String kExcelAppVersion = '1.0.0';

/// Canonical order of the built-in columns on the `WBS` sheet.
const List<String> kDefaultExcelColumns = [
  'Key',
  'Summary',
  'Type',
  'Status',
  'Start',
  'Due',
  'Progress',
  'Assignee',
  'Parent',
];

/// A user-defined column that should be exported alongside the defaults. We
/// deliberately avoid importing `domain/column_schema.dart` (builder-owned)
/// to keep this module testable in isolation.
class ExcelCustomColumn {
  /// Header displayed in the sheet (e.g., "Story Points").
  final String displayName;

  /// Jira field id that resolves the value (e.g., "customfield_10016").
  final String jiraFieldId;
  const ExcelCustomColumn(
      {required this.displayName, required this.jiraFieldId});
}

/// Metadata embedded in the `_Meta` sheet.
class ExcelMeta {
  final String projectKey;
  final DateTime exportedAt;
  final String appVersion;
  final String fieldMappingHash;
  const ExcelMeta({
    required this.projectKey,
    required this.exportedAt,
    required this.appVersion,
    required this.fieldMappingHash,
  });
}

/// Result of an import operation.
class ExcelImportResult {
  final ExcelMeta? meta;

  /// Parsed rows, indexed by key. Rows without a key are in [addedRows].
  final List<WbsRow> updatedRows;
  final List<WbsRow> addedRows;

  /// Rows that failed to parse, with a reason.
  final List<ExcelParseError> errors;

  /// For each updated row: which fields were explicitly marked "(keep)" in the
  /// spreadsheet and therefore must not change. Keyed by issue key.
  final Map<String, Set<String>> keepFieldsByKey;

  ExcelImportResult({
    required this.meta,
    required this.updatedRows,
    required this.addedRows,
    required this.errors,
    required this.keepFieldsByKey,
  });
}

class ExcelParseError {
  final int rowIndex;
  final String column;
  final String message;
  const ExcelParseError(
      {required this.rowIndex, required this.column, required this.message});
  @override
  String toString() => 'row=$rowIndex col=$column: $message';
}

class ExcelIo {
  /// Export [rows] to an xlsx byte buffer. The output is deterministic for a
  /// given input so that round-trip tests are stable.
  static List<int> exportBytes({
    required List<WbsRow> rows,
    required ExcelMeta meta,
    List<ExcelCustomColumn> customColumns = const [],
  }) {
    final xl = Excel.createExcel();

    // `excel` seeds the workbook with "Sheet1". Rename it to "WBS".
    final defaultSheet = xl.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != 'WBS') {
      xl.rename(defaultSheet, 'WBS');
    }
    final wbs = xl['WBS'];

    // Header
    final headers = <String>[
      ...kDefaultExcelColumns,
      ...customColumns.map((c) => c.displayName),
    ];
    for (var i = 0; i < headers.length; i++) {
      wbs
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }

    // Data rows
    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      final values = <CellValue?>[
        TextCellValue(row.key),
        TextCellValue(row.summary),
        TextCellValue(row.issueType),
        TextCellValue(row.status),
        TextCellValue(_isoDate(row.start)),
        TextCellValue(_isoDate(row.due)),
        IntCellValue(row.progressPercent),
        TextCellValue(row.assigneeName ?? ''),
        TextCellValue(row.parentKey ?? ''),
        for (final c in customColumns)
          _toCell(row.customFields[c.jiraFieldId]),
      ];
      for (var i = 0; i < values.length; i++) {
        final v = values[i];
        if (v == null) continue;
        wbs
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: r + 1))
            .value = v;
      }
    }

    // _Meta sheet
    final metaSheet = xl['_Meta'];
    final metaRows = <List<String>>[
      ['projectKey', meta.projectKey],
      ['exportedAt', meta.exportedAt.toUtc().toIso8601String()],
      ['appVersion', meta.appVersion],
      ['fieldMappingHash', meta.fieldMappingHash],
    ];
    for (var r = 0; r < metaRows.length; r++) {
      metaSheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r))
          .value = TextCellValue(metaRows[r][0]);
      metaSheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r))
          .value = TextCellValue(metaRows[r][1]);
    }

    final bytes = xl.encode();
    if (bytes == null) {
      throw StateError('Excel encode returned null');
    }
    return bytes;
  }

  /// Convenience wrapper: write bytes to [path].
  static Future<File> exportFile({
    required String path,
    required List<WbsRow> rows,
    required ExcelMeta meta,
    List<ExcelCustomColumn> customColumns = const [],
  }) async {
    final bytes = exportBytes(rows: rows, meta: meta, customColumns: customColumns);
    final f = File(path);
    await f.parent.create(recursive: true);
    await f.writeAsBytes(bytes, flush: true);
    return f;
  }

  /// Parse [bytes] into an [ExcelImportResult]. Header names drive mapping so
  /// column order is not significant. Custom columns must match the passed
  /// [customColumns] by display name.
  static ExcelImportResult importBytes(
    List<int> bytes, {
    List<ExcelCustomColumn> customColumns = const [],
    String defaultProjectKey = '',
  }) {
    final xl = Excel.decodeBytes(bytes);

    final meta = _parseMeta(xl);
    final wbs = xl.sheets['WBS'];
    if (wbs == null) {
      return ExcelImportResult(
        meta: meta,
        updatedRows: const [],
        addedRows: const [],
        errors: const [
          ExcelParseError(rowIndex: -1, column: '*', message: 'Missing WBS sheet')
        ],
        keepFieldsByKey: const {},
      );
    }

    if (wbs.maxRows == 0) {
      return ExcelImportResult(
        meta: meta,
        updatedRows: const [],
        addedRows: const [],
        errors: const [],
        keepFieldsByKey: const {},
      );
    }

    // Build header map
    final headerRow = wbs.row(0);
    final headerIndex = <String, int>{};
    for (var i = 0; i < headerRow.length; i++) {
      final cell = headerRow[i];
      final name = _cellToString(cell?.value)?.trim();
      if (name != null && name.isNotEmpty) {
        headerIndex[name] = i;
      }
    }

    int? col(String name) => headerIndex[name];

    final updated = <WbsRow>[];
    final added = <WbsRow>[];
    final errors = <ExcelParseError>[];
    final keepByKey = <String, Set<String>>{};
    final projectKey = meta?.projectKey ?? defaultProjectKey;

    for (var r = 1; r < wbs.maxRows; r++) {
      final row = wbs.row(r);
      if (row.isEmpty) continue;
      final rawKey = _cellText(row, col('Key'));
      final summary = _cellText(row, col('Summary')) ?? '';
      final isEmpty = (rawKey == null || rawKey.isEmpty) && summary.isEmpty;
      if (isEmpty) continue;

      final keeps = <String>{};
      String? readNonKeep(String header, String field) {
        final idx = col(header);
        if (idx == null) return null;
        final txt = _cellText(row, idx);
        if (txt == kKeepPlaceholder) {
          keeps.add(field);
          return null;
        }
        return txt;
      }

      final key = rawKey?.trim() ?? '';
      final wbsRow = WbsRow(
        key: key.isEmpty ? _syntheticKey(r) : key,
        projectKey: projectKey,
        summary: readNonKeep('Summary', 'summary') ?? '',
        issueType: readNonKeep('Type', 'issueType') ?? 'Task',
        status: readNonKeep('Status', 'status') ?? '',
        statusCategory: _categoryFromStatus(
            readNonKeep('Status', 'status') ?? ''),
        start: _parseDate(readNonKeep('Start', 'start')),
        due: _parseDate(readNonKeep('Due', 'due')),
        progressPercent: _parseInt(readNonKeep('Progress', 'progressPercent'))
                ?.clamp(0, 100) ??
            0,
        assigneeName: _nullIfEmpty(readNonKeep('Assignee', 'assigneeName')),
        parentKey: _nullIfEmpty(readNonKeep('Parent', 'parentKey')),
        updatedRemote: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        customFields: {
          for (final c in customColumns)
            if (headerIndex.containsKey(c.displayName))
              c.jiraFieldId: _customFieldValue(
                _cellText(row, headerIndex[c.displayName]),
                keeps,
                'customFields.${c.jiraFieldId}',
              ),
        }..removeWhere((_, v) => v == _Sentinel.keep),
      );

      if (key.isEmpty) {
        added.add(wbsRow);
      } else {
        updated.add(wbsRow);
        if (keeps.isNotEmpty) keepByKey[key] = keeps;
      }
    }

    return ExcelImportResult(
      meta: meta,
      updatedRows: updated,
      addedRows: added,
      errors: errors,
      keepFieldsByKey: keepByKey,
    );
  }

  /// Convenience: parse xlsx from disk.
  static Future<ExcelImportResult> importFile(
    String path, {
    List<ExcelCustomColumn> customColumns = const [],
    String defaultProjectKey = '',
  }) async {
    final bytes = await File(path).readAsBytes();
    return importBytes(bytes,
        customColumns: customColumns, defaultProjectKey: defaultProjectKey);
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  static String _syntheticKey(int r) => '__ADDED__$r';

  static ExcelMeta? _parseMeta(Excel xl) {
    final s = xl.sheets['_Meta'];
    if (s == null) return null;
    final kv = <String, String>{};
    for (var r = 0; r < s.maxRows; r++) {
      final row = s.row(r);
      if (row.length < 2) continue;
      final k = _cellToString(row[0]?.value);
      final v = _cellToString(row[1]?.value);
      if (k != null && v != null) kv[k] = v;
    }
    if (kv.isEmpty) return null;
    return ExcelMeta(
      projectKey: kv['projectKey'] ?? '',
      exportedAt:
          DateTime.tryParse(kv['exportedAt'] ?? '') ?? DateTime.utc(1970),
      appVersion: kv['appVersion'] ?? '',
      fieldMappingHash: kv['fieldMappingHash'] ?? '',
    );
  }

  static CellValue? _toCell(dynamic v) {
    if (v == null) return TextCellValue('');
    if (v is int) return IntCellValue(v);
    if (v is double) return DoubleCellValue(v);
    if (v is bool) return BoolCellValue(v);
    if (v is num) return DoubleCellValue(v.toDouble());
    if (v is List) return TextCellValue(v.join(', '));
    if (v is DateTime) return TextCellValue(_isoDate(v));
    return TextCellValue(v.toString());
  }

  static String? _cellText(List<Data?> row, int? idx) {
    if (idx == null || idx < 0 || idx >= row.length) return null;
    return _cellToString(row[idx]?.value);
  }

  static String? _cellToString(dynamic value) {
    if (value == null) return null;
    if (value is TextCellValue) return value.value.text;
    if (value is IntCellValue) return value.value.toString();
    if (value is DoubleCellValue) {
      final d = value.value;
      if (d == d.truncate()) return d.toInt().toString();
      return d.toString();
    }
    if (value is BoolCellValue) return value.value ? 'true' : 'false';
    if (value is DateCellValue) {
      return '${value.year.toString().padLeft(4, '0')}-'
          '${value.month.toString().padLeft(2, '0')}-'
          '${value.day.toString().padLeft(2, '0')}';
    }
    if (value is DateTimeCellValue) {
      final y = value.year.toString().padLeft(4, '0');
      final m = value.month.toString().padLeft(2, '0');
      final d = value.day.toString().padLeft(2, '0');
      return '$y-$m-$d';
    }
    return value.toString();
  }

  static String _isoDate(DateTime? d) {
    if (d == null) return '';
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? _parseDate(String? s) {
    if (s == null || s.isEmpty) return null;
    final t = s.trim();
    if (t.isEmpty) return null;
    return DateTime.tryParse(t);
  }

  static int? _parseInt(String? s) {
    if (s == null || s.isEmpty) return null;
    final t = s.trim();
    if (t.isEmpty) return null;
    // Handle "40%" and "40"
    final cleaned = t.endsWith('%') ? t.substring(0, t.length - 1) : t;
    return int.tryParse(cleaned) ?? double.tryParse(cleaned)?.toInt();
  }

  static String? _nullIfEmpty(String? s) {
    if (s == null) return null;
    final t = s.trim();
    return t.isEmpty ? null : t;
  }

  static String _categoryFromStatus(String status) {
    final s = status.toLowerCase();
    if (s == 'done' || s == 'closed' || s == 'resolved') return 'done';
    if (s == 'to do' || s == 'todo' || s == 'open' || s == 'new') return 'new';
    if (s.isEmpty) return 'new';
    return 'indeterminate';
  }

  static dynamic _customFieldValue(
      String? text, Set<String> keeps, String field) {
    if (text == kKeepPlaceholder) {
      keeps.add(field);
      return _Sentinel.keep;
    }
    if (text == null) return null;
    final t = text.trim();
    if (t.isEmpty) return null;
    final asInt = int.tryParse(t);
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(t);
    if (asDouble != null) return asDouble;
    return t;
  }
}

enum _Sentinel { keep }
