import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../doc/document_mutations.dart';
import '../doc/ooxml_builder.dart';
import '../models/excel_models.dart';
import 'formula_engine.dart';

/// Pure-Dart XLSX reader/writer (XLSX = ZIP of SpreadsheetML parts).
///
/// Export mirrors the web `exportExcelWorkbook` (numeric literals stored as
/// numbers, formulas stored with `=formula` + cached evaluated value). Import
/// mirrors the web XLSX branch (max 12 sheets, 20 columns, 100 rows, formulas
/// preserved as `=...` and truncated to 511 chars).
class XlsxIo {
  const XlsxIo._();

  static ExcelData _empty() => const ExcelData(
        activeSheet: 'Sheet 1',
        columns: [],
        rows: [],
        sheets: [ExcelSheet(name: 'Sheet 1', columns: [], rows: [])],
      );

  static String _colLetter(int index) => indexToColLetter(index);

  static String _attr(String xml, String name) {
    final m = RegExp('$name\\s*=\\s*"([^"]*)"').firstMatch(xml);
    return m == null ? '' : decodeXmlEntities(m.group(1)!);
  }

  static String _safeSheetName(String raw, int ordinal) {
    final cleaned = raw.replaceAll(RegExp(r'[\[\]:*?/\\]'), '').trim();
    final base = cleaned.isEmpty ? 'Sheet $ordinal' : cleaned;
    return base.length > 31 ? base.substring(0, 31) : base;
  }

  static String _t(String xml) => decodeXmlEntities(xml);

  /* --------------------------- Export --------------------------- */

  static Uint8List export(ExcelData data, {DateTime? timestamp}) {
    final sheets = normalizeExcelSheets(data);
    final entries = <ZipEntryInput>[];
    final contentTypes = StringBuffer();
    final workbookSheets = StringBuffer();
    final workbookRels = StringBuffer();

    for (var i = 0; i < sheets.length; i++) {
      final sheet = sheets[i];
      entries.add(ZipEntryInput(
        name: 'xl/worksheets/sheet${i + 1}.xml',
        data: utf8Bytes(_buildSheetXml(sheet)),
      ));
      final safeName = _safeSheetName(sheet.name, i + 1);
      workbookSheets.write(
        '<sheet name="${escapeXml(safeName)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>',
      );
      workbookRels.write(
        '<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>',
      );
      contentTypes.write(
        '<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
      );
    }

    final workbookXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
<sheets>$workbookSheets</sheets>
</workbook>''';

    final workbookRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
$workbookRels<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

    final stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<fonts count="1"><font><sz val="11"/><name val="Calibri"/></font></fonts>
<fills count="1"><fill><patternFill patternType="none"/></fill></fills>
<borders count="1"><border/></borders>
<cellStyleXfs count="1"><xf/></cellStyleXfs>
<cellXfs count="1"><xf xfId="0"/></cellXfs>
</styleSheet>''';

    final contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
$contentTypes</Types>''';

    final rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    entries.addAll([
      ZipEntryInput(
          name: '[Content_Types].xml', data: utf8Bytes(contentTypesXml)),
      ZipEntryInput(name: '_rels/.rels', data: utf8Bytes(rootRelsXml)),
      ZipEntryInput(
          name: 'xl/workbook.xml', data: utf8Bytes(workbookXml)),
      ZipEntryInput(
          name: 'xl/_rels/workbook.xml.rels',
          data: utf8Bytes(workbookRelsXml)),
      ZipEntryInput(name: 'xl/styles.xml', data: utf8Bytes(stylesXml)),
    ]);

    return buildZipArchive(entries, timestamp: timestamp);
  }

  static String _buildSheetXml(ExcelSheet sheet) {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buf.writeln(
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">');
    buf.writeln('<sheetData>');

    var rowNum = 1;
    final allRows = <List<String>>[sheet.columns, ...sheet.rows];
    for (final row in allRows) {
      final cells = StringBuffer();
      for (var c = 0; c < row.length; c++) {
        final raw = row[c];
        if (raw.isEmpty) continue;
        final cellRef = '${_colLetter(c)}$rowNum';
        final trimmed = raw.trim();
        if (trimmed.startsWith('=')) {
          final formula = trimmed.substring(1);
          final cached =
              getNumericCellValue(rowNum - 2, c, sheet.rows);
          if (cached.isFinite) {
            cells.write('<c r="$cellRef"><f>${escapeXml(formula)}</f>'
                '<v>${_numText(cached)}</v></c>');
          } else {
            final display = evaluateCell(rowNum - 2, c, sheet.rows);
            cells.write(
                '<c r="$cellRef" t="str"><f>${escapeXml(formula)}</f>'
                '<v>${escapeXml(display)}</v></c>');
          }
        } else if (_isNumericLiteral(trimmed)) {
          cells.write(
              '<c r="$cellRef"><v>${_numText(num.parse(trimmed))}</v></c>');
        } else {
          cells.write(
              '<c r="$cellRef" t="inlineStr"><is><t xml:space="preserve">'
              '${escapeXml(raw)}</t></is></c>');
        }
      }
      buf.writeln('<row r="$rowNum">$cells</row>');
      rowNum += 1;
    }

    buf.writeln('</sheetData>');
    buf.writeln('</worksheet>');
    return buf.toString();
  }

  static bool _isNumericLiteral(String value) {
    if (value.isEmpty) return false;
    return RegExp(r'^-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?$').hasMatch(value);
  }

  static String _numText(num value) {
    if (value is int) return value.toString();
    final d = value.toDouble();
    if (d == d.roundToDouble() && d.abs() < 1e15) {
      return d.toInt().toString();
    }
    return d.toString();
  }

  /* --------------------------- Import --------------------------- */

  static ExcelData import(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      return _empty();
    }
    final files = <String, Uint8List>{
      for (final f in archive.files) f.name: f.content,
    };
    String? readText(String name) {
      final data = files[name];
      return data == null ? null : utf8.decode(data, allowMalformed: true);
    }

    final workbookXml = readText('xl/workbook.xml');
    if (workbookXml == null) return _empty();

    final relsXml = readText('xl/_rels/workbook.xml.rels') ?? '';
    final relTargets = <String, String>{};
    for (final m in RegExp(r'<Relationship\b[^>]*/?>').allMatches(relsXml)) {
      final tag = m.group(0)!;
      final id = _attr(tag, 'Id');
      final target = _attr(tag, 'Target');
      if (id.isNotEmpty && target.isNotEmpty) relTargets[id] = target;
    }

    final sharedStrings = <String>[];
    final sstXml = readText('xl/sharedStrings.xml');
    if (sstXml != null) {
      for (final m in RegExp(r'<si\b[^>]*>([\s\S]*?)</si>')
          .allMatches(sstXml)) {
        final inner = m.group(1) ?? '';
        final buffer = StringBuffer();
        for (final t in RegExp(r'<t\b[^>]*>([\s\S]*?)</t>')
            .allMatches(inner)) {
          buffer.write(_t(t.group(1) ?? ''));
        }
        sharedStrings.add(buffer.toString());
      }
    }

    final sheets = <ExcelSheet>[];
    for (final m in RegExp(r'<sheet\b[^>]*/?>').allMatches(workbookXml)) {
      if (sheets.length >= 12) break;
      final tag = m.group(0)!;
      final name = _attr(tag, 'name');
      final rId = _attr(tag, 'r:id');
      final target = relTargets[rId];
      if (name.isEmpty || target == null) continue;
      final path = target.startsWith('/')
          ? target.substring(1)
          : 'xl/${target.replaceFirst(RegExp(r'^\./'), '')}';
      final sheetXml = readText(path);
      if (sheetXml == null) continue;
      sheets.add(_parseSheet(name, sheetXml, sharedStrings));
    }

    if (sheets.isEmpty) return _empty();
    final first = sheets.first;
    return ExcelData(
      activeSheet: first.name,
      columns: first.columns,
      rows: first.rows,
      sheets: sheets,
    );
  }

  static ExcelSheet _parseSheet(
    String name,
    String sheetXml,
    List<String> sharedStrings,
  ) {
    final cellMap = <int, Map<int, String>>{};
    var maxRow = 0;
    var maxCol = 0;
    var minRow = 1;

    for (final rm in RegExp(r'<row\b([^>]*)>([\s\S]*?)</row>')
        .allMatches(sheetXml)) {
      final rowAttrs = rm.group(1) ?? '';
      final rowContent = rm.group(2) ?? '';
      final rowAttrNum = int.tryParse(_attr(rowAttrs, 'r')) ?? (maxRow + 1);
      var autoCol = 0;
      for (final cm in RegExp(r'<c\b([^>]*?)(?:/>|>([\s\S]*?)</c>)')
          .allMatches(rowContent)) {
        final attrs = cm.group(1) ?? '';
        final inner = cm.group(2) ?? '';
        final ref = _attr(attrs, 'r');
        var col = autoCol;
        if (ref.isNotEmpty) {
          final letters = RegExp(r'^[A-Za-z]+').firstMatch(ref)?.group(0) ?? '';
          if (letters.isNotEmpty) {
            col = colLetterToIndex(letters);
          }
        }
        autoCol = col + 1;
        final type = _attr(attrs, 't');
        final fMatch = RegExp(r'<f\b[^>]*>([\s\S]*?)</f>').firstMatch(inner);
        final vMatch = RegExp(r'<v\b[^>]*>([\s\S]*?)</v>').firstMatch(inner);
        final v = vMatch == null ? '' : _t(vMatch.group(1) ?? '');
        String value;
        if (fMatch != null) {
          final formula = _t(fMatch.group(1) ?? '');
          value = '=${formula.length > 511 ? formula.substring(0, 511) : formula}';
        } else if (type == 's') {
          final idx = int.tryParse(v);
          value = (idx != null && idx >= 0 && idx < sharedStrings.length)
              ? sharedStrings[idx]
              : '';
        } else if (type == 'inlineStr') {
          final buf = StringBuffer();
          for (final tm in RegExp(r'<t\b[^>]*>([\s\S]*?)</t>')
              .allMatches(inner)) {
            buf.write(_t(tm.group(1) ?? ''));
          }
          value = buf.toString();
        } else if (type == 'b') {
          value = v == '1' ? 'TRUE' : 'FALSE';
        } else {
          value = v;
        }
        cellMap.putIfAbsent(rowAttrNum, () => {})[col] = value;
        if (rowAttrNum > maxRow) maxRow = rowAttrNum;
        if (col > maxCol) maxCol = col;
      }
    }

    if (cellMap.isNotEmpty) {
      minRow = cellMap.keys.reduce((a, b) => a < b ? a : b);
    }
    final colCount = (maxCol + 1).clamp(1, 20);
    final rowCount = ((maxRow - minRow) + 1).clamp(1, 100);
    final matrix = <List<String>>[];
    for (var r = minRow; r < minRow + rowCount; r++) {
      final rowMap = cellMap[r] ?? const <int, String>{};
      final row = <String>[
        for (var c = 0; c < colCount; c++) rowMap[c] ?? '',
      ];
      matrix.add(row);
    }

    final hasHeader =
        matrix.isNotEmpty && matrix.first.any((v) => v.trim().isNotEmpty);
    final columns = hasHeader
        ? [
            for (var i = 0; i < colCount; i++)
              matrix.first[i].trim().isNotEmpty
                  ? matrix.first[i].trim()
                  : 'Column ${i + 1}',
          ]
        : [for (var i = 0; i < colCount; i++) 'Column ${i + 1}'];
    final rows = matrix.length > 1
        ? matrix.sublist(1)
        : [List<String>.filled(colCount, '')];

    return ExcelSheet(name: name, columns: columns, rows: rows);
  }
}
