import 'package:fily/core/excel/formula_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formula engine — Web parity vectors', () {
    test('evaluates SUM/ROUND deterministically and rejects unsafe formulas',
        () {
      final rows = [
        ['Item A', '120', '30'],
        ['Item B', '80', '20'],
        ['Total', '=SUM(B1:B2)', '=ROUND(AVERAGE(C1:C2), 0)'],
      ];
      expect(evaluateCell(2, 1, rows), '200');
      expect(evaluateCell(2, 2, rows), '25');

      final unsafeRows = [
        ['Bad', '=alert(1)', '=__proto__'],
      ];
      expect(evaluateCell(0, 1, unsafeRows), '#ERR');
      expect(evaluateCell(0, 2, unsafeRows), '#ERR');
    });

    test('evaluates expanded stats, math, conditional/logic, and text fns', () {
      final rows = [
        [
          'Paid',
          '150',
          '3',
          '=IF(B1>100, "High", "Low")',
          '=CONCAT(A1, " · ", B1)',
        ],
        [
          'Draft',
          '40',
          '0',
          '=IFERROR(B2/C2, 0)',
          '=UPPER("hello world")',
        ],
        [
          'Paid',
          '210',
          '9',
          '=AND(B3>100, C3>5)',
          '=LEFT(TRIM("  Fily App  "), 4)',
        ],
        [
          '',
          '=COUNTA(A1:A3)',
          '=COUNTIF(A1:A3, "Paid")',
          '=SUMIF(A1:A3, "Paid", B1:B3)',
          '=MEDIAN(B1:B3)',
        ],
        [
          'Math',
          '=ABS(-45.5)',
          '=SQRT(C3)',
          '=POWER(2, 4)',
          '=MOD(17, 5)',
        ],
        [
          'Round',
          '=ROUNDUP(12.11, 1)',
          '=ROUNDDOWN(12.99, 1)',
          '=PRODUCT(B1, C1)',
          '=OR(B2>100, B3>200)',
        ],
      ];

      expect(evaluateCell(0, 3, rows), 'High');
      expect(evaluateCell(0, 4, rows), 'Paid · 150');
      expect(evaluateCell(1, 3, rows), '0');
      expect(evaluateCell(1, 4, rows), 'HELLO WORLD');
      expect(evaluateCell(2, 3, rows), '1');
      expect(evaluateCell(2, 4, rows), 'Fily');
      expect(evaluateCell(3, 1, rows), '3');
      expect(evaluateCell(3, 2, rows), '2');
      expect(evaluateCell(3, 3, rows), '360');
      expect(evaluateCell(3, 4, rows), '150');
      expect(evaluateCell(4, 1, rows), '45.50');
      expect(evaluateCell(4, 2, rows), '3');
      expect(evaluateCell(4, 3, rows), '16');
      expect(evaluateCell(4, 4, rows), '2');
      expect(evaluateCell(5, 1, rows), '12.20');
      expect(evaluateCell(5, 2, rows), '12.90');
      expect(evaluateCell(5, 3, rows), '450');
      expect(evaluateCell(5, 4, rows), '1');

      // Text length, lower, right, and & concatenation
      final textRows = [
        [
          '  Alpha Beta  ',
          '=LEN("Fily")',
          '=LOWER("ABC")',
          '=RIGHT("Report_2026", 4)',
          '="ID-" & 42',
        ],
      ];
      expect(evaluateCell(0, 1, textRows), '4');
      expect(evaluateCell(0, 2, textRows), 'abc');
      expect(evaluateCell(0, 3, textRows), '2026');
      expect(evaluateCell(0, 4, textRows), 'ID-42');
    });

    test('catalog & smart snippet helper', () {
      expect(excelFormulaCatalog.length, greaterThanOrEqualTo(25));
      expect(
        buildSmartFormulaSnippet(
          'SUMIF',
          const FormulaSnippetContext(
            colLetter: 'B',
            rowIndex: 4,
            totalRows: 5,
            prevColLetter: 'A',
          ),
        ),
        '=SUMIF(B1:B4, ">0")',
      );
      expect(
        buildSmartFormulaSnippet(
          'IF',
          const FormulaSnippetContext(
            colLetter: 'C',
            rowIndex: 2,
            totalRows: 5,
            prevColLetter: 'B',
          ),
        ),
        '=IF(B3>100, "High", "Normal")',
      );
      expect(
        buildSmartFormulaSnippet(
          'IF',
          const FormulaSnippetContext(
            colLetter: 'B',
            rowIndex: 0,
            totalRows: 5,
            prevColLetter: 'A',
          ),
        ),
        '=IF(B2>100, "High", "Normal")',
      );

      // Additional snippet branches
      expect(
        buildSmartFormulaSnippet(
          'SUM',
          const FormulaSnippetContext(
            colLetter: 'C',
            rowIndex: 3,
            totalRows: 10,
          ),
        ),
        '=SUM(C1:C3)',
      );
      expect(
        buildSmartFormulaSnippet(
          'COUNTA',
          const FormulaSnippetContext(
            colLetter: 'C',
            rowIndex: 3,
            totalRows: 10,
          ),
        ),
        '=COUNTA(A1:A3)',
      );
      expect(
        buildSmartFormulaSnippet(
          'CONCAT',
          const FormulaSnippetContext(
            colLetter: 'C',
            rowIndex: 2,
            totalRows: 5,
            prevColLetter: 'B',
          ),
        ),
        '=CONCAT(A3, " - ", B3)',
      );
      expect(
        buildSmartFormulaSnippet(
          'CONCATENATE',
          const FormulaSnippetContext(
            colLetter: 'B',
            rowIndex: 0,
            totalRows: 5,
            prevColLetter: 'A',
          ),
        ),
        '=CONCAT(A1, " - ", B2)',
      );
      expect(
        buildSmartFormulaSnippet(
          'AVG',
          const FormulaSnippetContext(
            colLetter: 'D',
            rowIndex: 0,
            totalRows: 8,
          ),
        ),
        '=AVERAGE(D1:D8)',
      );
      expect(
        buildSmartFormulaSnippet(
          'IFERROR',
          const FormulaSnippetContext(
            colLetter: 'B',
            rowIndex: 0,
            totalRows: 5,
          ),
        ),
        '=IFERROR(B2/1, 0)',
      );
      expect(
        buildSmartFormulaSnippet(
          'CUSTOMX',
          const FormulaSnippetContext(
            colLetter: 'E',
            rowIndex: 2,
            totalRows: 9,
          ),
        ),
        '=CUSTOMX(E1:E2)',
      );
    });
  });

  group('Formula engine — edge cases', () {
    test('column letter helpers and cell ref parsing', () {
      expect(indexToColLetter(0), 'A');
      expect(indexToColLetter(25), 'Z');
      expect(indexToColLetter(26), 'AA');
      expect(indexToColLetter(51), 'AZ');
      expect(indexToColLetter(52), 'BA');
      expect(colLetterToIndex('A'), 0);
      expect(colLetterToIndex('Z'), 25);
      expect(colLetterToIndex('AA'), 26);
      expect(colLetterToIndex('AZ'), 51);
      expect(parseCellRef('B3'), const CellRef(2, 1));
      expect(parseCellRef(' a1 '), const CellRef(0, 0));
      expect(parseCellRef('A0'), isNull);
      expect(parseCellRef('ABCD1'), isNull);
      expect(parseCellRef('A10002'), isNull);
      expect(parseCellRef('A10001'), isNull);
    });

    test('buildCellLookupMap uses "row,col" keys and skips empty cells', () {
      final map = buildCellLookupMap([
        ['a', '', 'c'],
        ['', 'e'],
      ]);
      expect(map, {
        '0,0': 'a',
        '0,2': 'c',
        '1,1': 'e',
      });
    });

    test('non-formula cells return raw text', () {
      final rows = [
        ['hello', '42', '  padded  '],
      ];
      expect(evaluateCell(0, 0, rows), 'hello');
      expect(evaluateCell(0, 1, rows), '42');
      expect(evaluateCell(0, 2, rows), '  padded  ');
      expect(evaluateCell(5, 5, rows), '');
      expect(evaluateCell(0, 0, rows, {}), 'hello');
    });

    test('formula length cap 512', () {
      // "=1+1+...+1" with 255 ones => 2*255-1 = 509 chars + '=' = 510.
      final validExpr = '=${List.filled(255, '1').join('+')}';
      expect(validExpr.length, 510);
      expect(evaluateCell(0, 0, [
        [validExpr],
      ]), '255');

      // Exactly 512 chars (formula length cap) is valid: 256 ones joined by '+'.
      final exact = '=${List.filled(256, '1').join('+')}';
      expect(exact.length, 512);
      expect(evaluateCell(0, 0, [
        [exact],
      ]), '256');

      // 514 chars -> #ERR
      final tooLong = '=${List.filled(257, '1').join('+')}';
      expect(tooLong.length, 514);
      expect(evaluateCell(0, 0, [
        [tooLong],
      ]), '#ERR');
    });

    test('deep recursion chain capped at depth 32 and cycles rejected', () {
      // Self reference and two-cell cycle never hang.
      expect(evaluateCell(0, 0, [
        ['=A1+1'],
      ]), '#ERR');
      expect(evaluateCell(0, 0, [
        ['=B1', '=A1'],
      ]), '#ERR');
      expect(evaluateCell(0, 0, [
        ['=IFERROR(A1, 0)'],
      ]), '0');

      // A1 depends on A2 ... A40 (each +1)
      final rows = <List<String>>[];
      for (var i = 0; i < 40; i++) {
        rows.add(['=A${i + 2}+1']);
      }
      rows.add(['0']);
      expect(evaluateCell(0, 0, rows), '#ERR');
      // Short chain (within depth budget) evaluates.
      expect(evaluateCell(0, 0, [
        ['=A2+1'],
        ['=A3+1'],
        ['5'],
      ]), '7');

      // Direct visited set yields #CYCLE!
      final map = buildCellLookupMap([
        ['=A2', '=A1'],
      ]);
      expect(evaluateCellRawFromMap(0, 0, map, {'0,0'}), '#CYCLE!');
    });

    test('5000 cell range cap', () {
      // Exactly 5000 cells (T=20 cols * 250 rows) is allowed.
      final okRows = <List<String>>[
        ['5', ...List.filled(20, '')],
      ];
      for (var i = 1; i < 250; i++) {
        okRows.add(List.filled(21, ''));
      }
      okRows[0][20] = '=SUM(A1:T250)';
      expect(evaluateCell(0, 20, okRows), '5');

      // 5250 cells (U * 250) exceeds the cap -> contributes nothing -> SUM 0.
      final bigRows = <List<String>>[
        ['5', ...List.filled(21, '')],
      ];
      for (var i = 1; i < 250; i++) {
        bigRows.add(List.filled(22, ''));
      }
      bigRows[0][21] = '=SUM(A1:U250)';
      expect(evaluateCell(0, 21, bigRows), '0');
    });

    test('string escapes and caps', () {
      expect(evaluateCell(0, 0, [
        ['="a""b"'],
      ]), 'a"b');
      expect(evaluateCell(0, 0, [
        ['=LEN("a""b")'],
      ]), '3');
      expect(evaluateCell(0, 0, [
        ['=UPPER("a""b")'],
      ]), 'A"B');
      expect(evaluateCell(0, 0, [
        ['="abc'],
      ]), '#ERR');
      expect(evaluateCell(0, 0, [
        ['=CONCAT("X", "Y")'],
      ]), 'XY');

      // Literal longer than the formula cap fails.
      final longStr = '"${'a' * 513}"';
      expect(evaluateCell(0, 0, [
        ['=$longStr'],
      ]), '#ERR');
      // Literal filling the 512-char formula cap is accepted.
      final exactStr = '"${'a' * 509}"';
      expect(evaluateCell(0, 0, [
        ['=$exactStr'],
      ]), 'a' * 509);

      // Concatenation truncated at 512 chars total.
      final longCell = 'a' * 300;
      final longCell2 = 'b' * 300;
      final out = evaluateCell(0, 2, [
        [longCell, longCell2, '=CONCAT(A1:B1)'],
      ]);
      expect(out.length, 512);
      expect(out, '${'a' * 300}${'b' * 212}');
    });

    test('operators, precedence, associativity, and formatting', () {
      String eval(String f) => evaluateCell(0, 0, [
            [f],
          ]);

      expect(eval('=2^3^2'), '512'); // right-associative
      expect(eval('=-2^2'), '4'); // unary binds tighter than ^
      expect(eval('=2^-2'), '0.25');
      expect(eval('=1+2*3'), '7');
      expect(eval('=(1+2)*3'), '9');
      expect(eval('=1+2&3'), '33'); // + binds tighter than &
      expect(eval('=1&2=12'), '1'); // comparison lower than &
      expect(eval('="a"="A"'), '1');
      expect(eval('="a"<"b"'), '1');
      expect(eval('=3<>3'), '0');
      expect(eval('=3>=3'), '1');
      expect(eval('=1/0'), '#ERR');
      expect(eval('=0/0'), '#ERR');
      expect(eval('=IFERROR(1/0, 9)'), '9');
      expect(eval('=IFERROR("ok", 9)'), 'ok');
      expect(eval('=IF(1, "y")'), 'y');
      expect(eval('=IF(0, "y")'), '0');
      expect(eval('=TRUE'), '1');
      expect(eval('=FALSE'), '0');
      expect(eval('=1234567'), '1,234,567');
      expect(eval('=1234567.891'), '1,234,567.89');
      expect(eval('=45.5'), '45.50');
      expect(eval('=-45.5'), '-45.50');
      expect(eval('=-0.001'), '0'); // rounds to zero
      expect(eval('=1.005'), '1'); // JS-style rounding of float
      expect(eval('=ROUND(2.5, 0)'), '3');
      expect(eval('=ROUND(-2.5, 0)'), '-2'); // JS Math.round semantics
      expect(eval('=ROUNDUP(-2.1, 0)'), '-3');
      expect(eval('=ROUNDDOWN(-2.9, 0)'), '-2');
      expect(eval('=MOD(-17, 5)'), '-2'); // JS remainder sign
      expect(eval('=ABS(-3)'), '3');
      expect(eval('=SQRT(-1)'), '#ERR');
      expect(eval('=POWER(2, 10)'), '1,024');
      expect(eval('=POWER(10, 1000)'), '#ERR');
      expect(eval('=SUM(1, 2, "3", "x")'), '#ERR');
      expect(eval('=SUM(1, "2")'), '3');
      expect(eval('=AVG(2, 4)'), '3');
      expect(eval('=MIN()'), '0');
      expect(eval('=MAX(1, 9, 4)'), '9');
      expect(eval('=COUNT(1, "a", 2)'), '#ERR');
      // Range args skip text/empty cells instead of erroring.
      expect(
          evaluateCell(3, 0, [
            ['1'],
            ['a'],
            ['2'],
            ['=COUNT(A1:A3)'],
          ]),
          '2');
      expect(eval('=PRODUCT(2, 3, 4)'), '24');
      expect(eval('=MEDIAN(1, 2, 3, 4)'), '2.50');
      expect(eval('=AND(TRUE, 1, "x")'), '1');
      expect(eval('=AND(TRUE, 0)'), '0');
      expect(eval('=OR(0, FALSE, 5)'), '1');
      expect(eval('=OR(0, FALSE)'), '0');
      expect(eval('=TRIM("  a   b  ")'), 'a b');
      expect(eval('=LEN(1234)'), '4');
      expect(eval('=LEFT("abcdef", 2)'), 'ab');
      expect(eval('=LEFT("ab", 10)'), 'ab');
      expect(eval('=RIGHT("abcdef", 2)'), 'ef');
      expect(eval('=RIGHT("abcdef", 0)'), '');
      expect(eval('=RIGHT("ab", 10)'), 'ab');
      expect(eval('=LEFT("abc", -1)'), '#ERR');
      expect(eval('=CONCAT("a", 1, TRUE)'), 'a11');
      expect(eval('=LOWER("MiXeD")'), 'mixed');
      expect(eval('="a" & "b" & "c"'), 'abc');
      expect(eval('=SUM()'), '0');
      expect(eval('="unterminated'), '#ERR');
      expect(eval('=1..2'), '#ERR');
      expect(eval('=1 +'), '#ERR');
      expect(eval('=SUM(1,'), '#ERR');
      expect(eval('=UNKNOWNFN(1)'), '#ERR');
      expect(eval('='), '#ERR');
      expect(eval('=   '), '#ERR');
      expect(eval('=B1'), ''); // empty referenced cell
      expect(eval('=SUM(B1:B2)'), '0');
    });

    test('criteria matching: operators, text, commas, currency, booleans', () {
      final rows = [
        ['Paid', '150'],
        ['paid', '40'],
        ['Draft', '210'],
        ['', '0'],
        ['Paid', '1500'],
        ['=1/0', '5'],
      ];
      List<List<String>> withFormula(String f) => [
            for (final r in rows) r,
            ['', f],
          ];
      // COUNTIF
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(A1:A6, "Paid")')),
          '3');
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(A1:A2, "p*")')),
          '0'); // no wildcard support in web engine
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(B1:B6, ">100")')),
          '3');
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(B1:B6, ">=150")')),
          '3');
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(B1:B6, "<100")')),
          '3');
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(B1:B6, "=150")')),
          '1');
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(B1:B6, "<>150")')),
          '5');
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(A1:A6, "=paid")')),
          '3');
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(A1:A6, "<>Paid")')),
          '2'); // Draft + empty cell; formula error cell ignored
      // SUMIF with and without sum range
      expect(
          evaluateCell(
              6, 1, withFormula('=SUMIF(A1:A6, "Paid", B1:B6)')), '1,690');
      expect(evaluateCell(6, 1, withFormula('=SUMIF(B1:B6, ">100")')),
          '1,860');
      // non-numeric sum range/text criteria and combined expression
      expect(
          evaluateCell(
              6,
              1,
              withFormula(
                  '=SUMIF(A1:A6, "Paid", B1:B6) + COUNTIF(B1:B6, ">0")')),
          '1,695');
      // numeric criterion expression
      expect(evaluateCell(6, 1, withFormula('=COUNTIF(B1:B6, 150)')),
          '1');
      // currency/percent parsing
      expect(evaluateCell(0, 0, [
        ['\$1,200', '15%', '50%'],
        ['=SUM(A1:C1)'],
      ]), '\$1,200'); // plain cells keep their raw text
      expect(evaluateCell(1, 0, [
        ['\$1,200', '15%', '50%'],
        ['=SUM(A1:C1)'],
      ]), '1,265');
      expect(getNumericCellValue(0, 0, [
        ['\$1,200', '15%', '50%'],
      ]), 1200);
    });

    test('getNumericCellFromMap and numeric cell values', () {
      final rows = [
        ['10', '=A1*2', '=B1+5', 'Text', '=1/0', '=A1'],
      ];
      expect(getNumericCellValue(0, 0, rows), 10);
      expect(getNumericCellValue(0, 1, rows), 20);
      expect(getNumericCellValue(0, 2, rows), 25);
      expect(getNumericCellValue(0, 3, rows).isNaN, true);
      expect(getNumericCellValue(0, 4, rows).isNaN, true);
      final map = buildCellLookupMap(rows);
      expect(getNumericCellFromMap(0, 1, map), 20);
      expect(getNumericCellFromMap(9, 9, map).isNaN, true);
      // visited guards
      expect(getNumericCellFromMap(0, 0, map, {'0,0'}).isNaN, true);
      // evaluateCellFromMap with pre-visited key on a formula -> #CYCLE!
      expect(evaluateCellFromMap(0, 1, map, {'0,1'}), '#CYCLE!');
    });

    test('bad syntax and prototype-style keys return #ERR', () {
      for (final f in [
        '=__proto__',
        '=constructor',
        '=prototype',
        '=alert(1)',
        '=SUM(1;2)',
        '=1!=2',
        '=+',
        '=*3',
        '=SUM((1)',
        '=SUM(1))',
        '=IF(1)',
        '=IF(1,2,3,4)',
        '=ROUND(1)',
        '=ABS(1, 2)',
        '=COUNTA() + ABS()',
        '=COUNTIF(A1:A2, ">0", 1)',
        '=CONCAT() & @',
      ]) {
        final out = evaluateCell(0, 0, [
          [f, '5'],
        ]);
        expect(out, '#ERR', reason: 'formula: $f');
      }
    });
  });
}
