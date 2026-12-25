import 'dart:convert';

import 'package:fily/core/excel/csv_io.dart';
import 'package:fily/core/excel/xlsx_io.dart';
import 'package:fily/core/models/excel_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('XlsxIo', () {
    test('round-trips multi-sheet workbook with formulas and types', () {
      const data = ExcelData(
        activeSheet: 'Summary',
        columns: ['Item', 'Qty', 'Price', 'Total'],
        rows: [
          ['Apple', '2', '3', '=B2*C2'],
          ['Pear', '5', '4.5', '=B3*C3'],
        ],
        sheets: [
          ExcelSheet(
            name: 'Summary',
            columns: ['Item', 'Qty', 'Price', 'Total'],
            rows: [
              ['Apple', '2', '3', '=B2*C2'],
              ['Pear', '5', '4.5', '=B3*C3'],
            ],
          ),
          ExcelSheet(
            name: 'بيانات',
            columns: ['Name', 'Note'],
            rows: [
              ['A & B', 'line <x>'],
              ['007', '=SUM(1, 2)'],
            ],
          ),
        ],
      );

      final bytes = XlsxIo.export(data);
      expect(bytes.sublist(0, 4), [0x50, 0x4b, 0x03, 0x04]);

      final parsed = XlsxIo.import(bytes);
      expect(parsed.activeSheet, 'Summary');
      expect(parsed.sheets!.map((s) => s.name), ['Summary', 'بيانات']);

      final summary = parsed.sheets!.first;
      expect(summary.columns, ['Item', 'Qty', 'Price', 'Total']);
      expect(summary.rows[0], ['Apple', '2', '3', '=B2*C2']);
      expect(summary.rows[1], ['Pear', '5', '4.5', '=B3*C3']);

      final second = parsed.sheets![1];
      expect(second.columns, ['Name', 'Note']);
      expect(second.rows[0], ['A & B', 'line <x>']);
      expect(second.rows[1], ['7', '=SUM(1, 2)']);

      // Active sheet top-level fields match the first sheet.
      expect(parsed.columns, summary.columns);
      expect(parsed.rows, summary.rows);
    });

    test('handles sparse sheets and caps dimensions', () {
      const data = ExcelData(
        activeSheet: 'S',
        columns: ['A', 'B'],
        rows: [
          ['', 'x'],
          ['y', ''],
        ],
        sheets: [
          ExcelSheet(
            name: 'S',
            columns: ['A', 'B'],
            rows: [
              ['', 'x'],
              ['y', ''],
            ],
          ),
        ],
      );
      final parsed = XlsxIo.import(XlsxIo.export(data));
      expect(parsed.columns, ['A', 'B']);
      expect(parsed.rows, [
        ['', 'x'],
        ['y', ''],
      ]);
    });

    test('invalid bytes fall back to an empty single-sheet workbook', () {
      final parsed = XlsxIo.import(utf8.encode('not a zip'));
      expect(parsed.activeSheet, 'Sheet 1');
      expect(parsed.columns, isEmpty);
      expect(parsed.rows, isEmpty);
      expect(parsed.sheets!.single.name, 'Sheet 1');
    });
  });

  group('CsvIo', () {
    test('export evaluates formulas and guards dangerous cells', () {
      const data = ExcelData(
        activeSheet: 'Sheet 1',
        columns: ['Item', '=Formula', 'Note'],
        rows: [
          ['=SUM(1,2)', '+cmd', '-1'],
          ['@x', '\tTab', 'line, "quoted"'],
          ['\rCR', '=A1', '3'],
          ['plain', '42', '=42*2'],
        ],
      );
      final csv = CsvIo.export(data);
      expect(csv.startsWith('\uFEFF'), isTrue);
      final lines = csv.substring(1).split('\r\n');
      expect(lines[0], "Item,'=Formula,Note");
      expect(lines[1], "3,'+cmd,'-1");
      expect(lines[2], "'@x,'\tTab,\"line, \"\"quoted\"\"\"");
      expect(lines[3], "\"'\rCR\",3,3");
      // Formula evaluation: row 4 plain/42/=B2*2 where B2 is the evaluated 42.
      expect(lines[4], 'plain,42,84');
    });

    test('formula cells are exported as computed display values', () {
      const data = ExcelData(
        activeSheet: 'S',
        columns: ['A', 'B', 'Sum'],
        rows: [
          ['2', '3', '=A1+B1'],
          ['10', '20', '=SUM(A1:B2)'],
        ],
      );
      final lines =
          CsvIo.export(data).substring(1).split('\r\n');
      expect(lines[0], 'A,B,Sum');
      expect(lines[1], '2,3,5');
      expect(lines[2], '10,20,35');
    });

    test('import handles BOM, quoted newlines and computes header fallback',
        () {
      const text =
          '\uFEFFName,Qty\r\n"Apple, red",2\r\n"multi\nline",3\r\n';
      final data = CsvIo.import(text);
      expect(data.activeSheet, 'Sheet 1');
      expect(data.columns, ['Name', 'Qty']);
      expect(data.rows, [
        ['Apple, red', '2'],
        ['multi\nline', '3'],
      ]);
      expect(data.sheets!.single.rows, data.rows);
    });

    test('import pads ragged rows and handles empty input', () {
      final ragged = CsvIo.import('A,B,C\n1,2\n');
      expect(ragged.rows, [
        ['1', '2', ''],
      ]);
      final empty = CsvIo.import('');
      expect(empty.columns, isEmpty);
      expect(empty.rows, isEmpty);

      final noHeader = CsvIo.import(',\n1,2');
      expect(noHeader.columns, ['Column 1', 'Column 2']);
      expect(noHeader.rows, [
        ['1', '2'],
      ]);
    });

    test('export bytes carry a UTF-8 BOM', () {
      const data = ExcelData(
        activeSheet: 'S',
        columns: ['A'],
        rows: [
          ['1'],
        ],
      );
      final bytes = CsvIo.exportBytes(data);
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      expect(utf8.decode(bytes).contains('A\r\n1'), isTrue);
    });
  });
}
