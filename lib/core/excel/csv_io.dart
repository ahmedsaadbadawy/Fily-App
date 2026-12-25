import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';

import '../models/excel_models.dart';
import 'formula_engine.dart';

/// CSV import/export for [ExcelData] with a formula-injection guard.
class CsvIo {
  const CsvIo._();

  /// Parses CSV text into [ExcelData] (single sheet). Mirrors the web
  /// spreadsheets import caps: 20 columns, 100 rows.
  static ExcelData import(String csvText) {
    final text = csvText.startsWith('\uFEFF')
        ? csvText.substring(1)
        : csvText;
    final List<List<dynamic>> decoded;
    try {
      decoded = Csv().decode(text);
    } catch (_) {
      return const ExcelData(
        activeSheet: 'Sheet 1',
        columns: [],
        rows: [],
        sheets: [ExcelSheet(name: 'Sheet 1', columns: [], rows: [])],
      );
    }
    if (decoded.isEmpty) {
      return const ExcelData(
        activeSheet: 'Sheet 1',
        columns: [],
        rows: [],
        sheets: [ExcelSheet(name: 'Sheet 1', columns: [], rows: [])],
      );
    }

    var colCount = 0;
    for (final row in decoded) {
      if (row.length > colCount) colCount = row.length;
    }
    colCount = colCount.clamp(1, 20);
    final rowCount = decoded.length.clamp(1, 100);
    final matrix = <List<String>>[];
    for (var r = 0; r < rowCount; r++) {
      final source = decoded[r];
      matrix.add([
        for (var c = 0; c < colCount; c++)
          c < source.length ? source[c].toString() : '',
      ]);
    }

    final hasHeader = matrix.first.any((v) => v.trim().isNotEmpty);
    final columns = [
      for (var i = 0; i < colCount; i++)
        hasHeader && matrix.first[i].trim().isNotEmpty
            ? matrix.first[i].trim()
            : 'Column ${i + 1}',
    ];
    final rows = matrix.length > 1
        ? matrix.sublist(1)
        : [List<String>.filled(colCount, '')];
    return ExcelData(
      activeSheet: 'Sheet 1',
      columns: columns,
      rows: rows,
      sheets: [ExcelSheet(name: 'Sheet 1', columns: columns, rows: rows)],
    );
  }

  /// Prepends `'` to cells that could be interpreted as a spreadsheet formula
  /// (`=`, `+`, `-`, `@`, tab or carriage-return leading characters) and
  /// quotes cells containing CSV delimiters.
  static String neutralizeCsvCell(String raw) {
    final first = raw.isEmpty ? '' : raw[0];
    final safe = '=+-@\t\r'.contains(first) ? "'$raw" : raw;
    if (RegExp(r'[",\n\r]').hasMatch(safe)) {
      return '"${safe.replaceAll('"', '""')}"';
    }
    return safe;
  }

  /// Exports [ExcelData] to CSV text (`\uFEFF` BOM + CRLF line endings).
  /// Formula cells are exported as their evaluated display values.
  static String export(ExcelData data) {
    final lines = <String>[
      data.columns.map(neutralizeCsvCell).join(','),
      for (var r = 0; r < data.rows.length; r++)
        [
          for (var c = 0; c < data.rows[r].length; c++)
            neutralizeCsvCell(evaluateCell(r, c, data.rows)),
        ].join(','),
    ];
    return '\uFEFF${lines.join('\r\n')}';
  }

  /// Exports [ExcelData] to UTF-8 CSV bytes (includes BOM).
  static Uint8List exportBytes(ExcelData data) =>
      Uint8List.fromList(utf8.encode(export(data)));
}
