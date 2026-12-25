import 'dart:math' as math;

/// Pure-Dart spreadsheet formula engine — faithful port of
/// `Fily-web/src/utils/formulaEngine.ts`.
///
/// Zero-eval deterministic parser & evaluator. Supports `+ - * / ^ &`,
/// comparisons (`= <> < <= > >=`), parentheses, unary signs, string literals
/// (with `""` escapes), cell refs, ranges, and the Web catalog functions:
/// SUM, AVERAGE/AVG, MIN, MAX, COUNT, COUNTA, MEDIAN, PRODUCT, COUNTIF, SUMIF,
/// IF, IFERROR, AND, OR, ROUND, ROUNDUP, ROUNDDOWN, ABS, SQRT, POWER, MOD,
/// CONCAT/CONCATENATE, LEN, UPPER, LOWER, TRIM, LEFT, RIGHT.
///
/// Bounds: formula length 512, recursion depth 32, range cells 5000, string
/// output length 512. Cycles return `#CYCLE!`; invalid formulas return `#ERR`.

const int _kMaxFormulaLength = 512;
const int _kMaxRecursionDepth = 32;
const int _kMaxRangeCells = 5000;
const int _kMaxStringOutputLength = 512;

const int maxFormulaLength = _kMaxFormulaLength;
const int maxRecursionDepth = _kMaxRecursionDepth;
const int maxRangeCells = _kMaxRangeCells;
const int maxStringOutputLength = _kMaxStringOutputLength;

const String errCycle = '#CYCLE!';
const String errValue = '#ERR';

enum FormulaCategory { stats, math, logic, text }

class FormulaCatalogEntry {
  const FormulaCatalogEntry({
    required this.id,
    required this.name,
    required this.syntax,
    required this.category,
    required this.descriptionEn,
    required this.descriptionAr,
    this.quickBar = false,
  });

  final String id;
  final String name;
  final String syntax;
  final FormulaCategory category;
  final String descriptionEn;
  final String descriptionAr;
  final bool quickBar;
}

const List<FormulaCatalogEntry> excelFormulaCatalog = [
  FormulaCatalogEntry(
    id: 'SUM',
    name: 'SUM',
    syntax: '=SUM(B1:B4)',
    category: FormulaCategory.stats,
    descriptionEn: 'Adds all numeric values in a range',
    descriptionAr: 'جمع جميع القيم الرقمية في نطاق',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'AVERAGE',
    name: 'AVERAGE',
    syntax: '=AVERAGE(B1:B4)',
    category: FormulaCategory.stats,
    descriptionEn: 'Calculates the arithmetic mean of numbers',
    descriptionAr: 'حساب المتوسط الحسابي للأرقام',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'MIN',
    name: 'MIN',
    syntax: '=MIN(B1:B4)',
    category: FormulaCategory.stats,
    descriptionEn: 'Finds the smallest number in a range',
    descriptionAr: 'إيجاد أصغر قيمة في النطاق',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'MAX',
    name: 'MAX',
    syntax: '=MAX(B1:B4)',
    category: FormulaCategory.stats,
    descriptionEn: 'Finds the largest number in a range',
    descriptionAr: 'إيجاد أكبر قيمة في النطاق',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'COUNT',
    name: 'COUNT',
    syntax: '=COUNT(B1:B4)',
    category: FormulaCategory.stats,
    descriptionEn: 'Counts cells containing numbers',
    descriptionAr: 'عدّ الخلايا التي تحتوي على أرقام',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'COUNTA',
    name: 'COUNTA',
    syntax: '=COUNTA(A1:A4)',
    category: FormulaCategory.stats,
    descriptionEn: 'Counts all non-empty cells (text & numbers)',
    descriptionAr: 'عدّ جميع الخلايا غير الفارغة (نص وأرقام)',
  ),
  FormulaCatalogEntry(
    id: 'MEDIAN',
    name: 'MEDIAN',
    syntax: '=MEDIAN(B1:B4)',
    category: FormulaCategory.stats,
    descriptionEn: 'Returns the middle number in a set of values',
    descriptionAr: 'إرجاع القيمة الوسيطة لمجموعة أرقام',
  ),
  FormulaCatalogEntry(
    id: 'PRODUCT',
    name: 'PRODUCT',
    syntax: '=PRODUCT(B1:C1)',
    category: FormulaCategory.stats,
    descriptionEn: 'Multiplies all numeric values in a range',
    descriptionAr: 'ضرب جميع الأرقام في النطاق ببعضها',
  ),
  FormulaCatalogEntry(
    id: 'COUNTIF',
    name: 'COUNTIF',
    syntax: '=COUNTIF(B1:B4, ">100")',
    category: FormulaCategory.stats,
    descriptionEn: 'Counts cells that meet a condition',
    descriptionAr: 'عدّ الخلايا المطابقة لشرط محدد',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'SUMIF',
    name: 'SUMIF',
    syntax: '=SUMIF(B1:B4, ">100")',
    category: FormulaCategory.stats,
    descriptionEn: 'Sums cells that satisfy a criterion',
    descriptionAr: 'جمع القيم التي تحقق شرطاً محدداً',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'IF',
    name: 'IF',
    syntax: '=IF(B1>100, "High", "Normal")',
    category: FormulaCategory.logic,
    descriptionEn: 'Returns one value if true and another if false',
    descriptionAr: 'إرجاع نتيجة عند تحقق الشرط وأخرى عند عدمه',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'IFERROR',
    name: 'IFERROR',
    syntax: '=IFERROR(B1/C1, 0)',
    category: FormulaCategory.logic,
    descriptionEn: 'Returns a fallback value when a formula errors',
    descriptionAr: 'إرجاع قيمة بديلة عند حدوث خطأ في الصيغة',
  ),
  FormulaCatalogEntry(
    id: 'AND',
    name: 'AND',
    syntax: '=AND(B1>0, C1>0)',
    category: FormulaCategory.logic,
    descriptionEn: 'Returns 1 if all conditions are true, else 0',
    descriptionAr: 'ترجع 1 إذا تحققت كل الشروط وإلا 0',
  ),
  FormulaCatalogEntry(
    id: 'OR',
    name: 'OR',
    syntax: '=OR(B1>100, C1>100)',
    category: FormulaCategory.logic,
    descriptionEn: 'Returns 1 if any condition is true, else 0',
    descriptionAr: 'ترجع 1 إذا تحقق أي شرط وإلا 0',
  ),
  FormulaCatalogEntry(
    id: 'ROUND',
    name: 'ROUND',
    syntax: '=ROUND(B1, 2)',
    category: FormulaCategory.math,
    descriptionEn: 'Rounds a number to specified decimal digits',
    descriptionAr: 'تقريب الرقم إلى عدد محدد من الخانات',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'ROUNDUP',
    name: 'ROUNDUP',
    syntax: '=ROUNDUP(B1, 0)',
    category: FormulaCategory.math,
    descriptionEn: 'Always rounds a number up away from zero',
    descriptionAr: 'تقريب الرقم لأعلى دائماً',
  ),
  FormulaCatalogEntry(
    id: 'ROUNDDOWN',
    name: 'ROUNDDOWN',
    syntax: '=ROUNDDOWN(B1, 0)',
    category: FormulaCategory.math,
    descriptionEn: 'Always rounds a number down toward zero',
    descriptionAr: 'تقريب الرقم لأسفل دائماً',
  ),
  FormulaCatalogEntry(
    id: 'ABS',
    name: 'ABS',
    syntax: '=ABS(B1)',
    category: FormulaCategory.math,
    descriptionEn: 'Returns the positive magnitude of a number',
    descriptionAr: 'إرجاع القيمة المطلقة الموجبة للرقم',
  ),
  FormulaCatalogEntry(
    id: 'SQRT',
    name: 'SQRT',
    syntax: '=SQRT(B1)',
    category: FormulaCategory.math,
    descriptionEn: 'Calculates the square root of a number',
    descriptionAr: 'حساب الجذر التربيعي للرقم',
  ),
  FormulaCatalogEntry(
    id: 'POWER',
    name: 'POWER',
    syntax: '=POWER(B1, 2)',
    category: FormulaCategory.math,
    descriptionEn: 'Raises a number to a given exponent',
    descriptionAr: 'رفع الرقم إلى أس محدد',
  ),
  FormulaCatalogEntry(
    id: 'MOD',
    name: 'MOD',
    syntax: '=MOD(B1, 2)',
    category: FormulaCategory.math,
    descriptionEn: 'Returns the remainder after division',
    descriptionAr: 'إرجاع باقي القسمة',
  ),
  FormulaCatalogEntry(
    id: 'CONCAT',
    name: 'CONCAT',
    syntax: '=CONCAT(A1, " · ", B1)',
    category: FormulaCategory.text,
    descriptionEn: 'Joins text from multiple cells or strings',
    descriptionAr: 'دمج النصوص من عدة خلايا معاً',
    quickBar: true,
  ),
  FormulaCatalogEntry(
    id: 'LEN',
    name: 'LEN',
    syntax: '=LEN(A1)',
    category: FormulaCategory.text,
    descriptionEn: 'Counts the number of characters in text',
    descriptionAr: 'حساب عدد الأحرف في النص',
  ),
  FormulaCatalogEntry(
    id: 'UPPER',
    name: 'UPPER',
    syntax: '=UPPER(A1)',
    category: FormulaCategory.text,
    descriptionEn: 'Converts text to uppercase letters',
    descriptionAr: 'تحويل النص إلى أحرف كبيرة',
  ),
  FormulaCatalogEntry(
    id: 'LOWER',
    name: 'LOWER',
    syntax: '=LOWER(A1)',
    category: FormulaCategory.text,
    descriptionEn: 'Converts text to lowercase letters',
    descriptionAr: 'تحويل النص إلى أحرف صغيرة',
  ),
  FormulaCatalogEntry(
    id: 'TRIM',
    name: 'TRIM',
    syntax: '=TRIM(A1)',
    category: FormulaCategory.text,
    descriptionEn: 'Removes extra spaces from text',
    descriptionAr: 'إزالة المسافات الزائدة من النص',
  ),
  FormulaCatalogEntry(
    id: 'LEFT',
    name: 'LEFT',
    syntax: '=LEFT(A1, 4)',
    category: FormulaCategory.text,
    descriptionEn: 'Extracts characters from the start of text',
    descriptionAr: 'استخراج عدد أحرف من بداية النص',
  ),
  FormulaCatalogEntry(
    id: 'RIGHT',
    name: 'RIGHT',
    syntax: '=RIGHT(A1, 4)',
    category: FormulaCategory.text,
    descriptionEn: 'Extracts characters from the end of text',
    descriptionAr: 'استخراج عدد أحرف من نهاية النص',
  ),
];

/// Context for [buildSmartFormulaSnippet], mirroring the Web ctx object.
class FormulaSnippetContext {
  const FormulaSnippetContext({
    required this.colLetter,
    required this.rowIndex,
    required this.totalRows,
    this.prevColLetter,
    this.sampleNumericRef,
  });

  final String colLetter;

  /// 0-based row index of the cell being edited.
  final int rowIndex;
  final int totalRows;
  final String? prevColLetter;
  final String? sampleNumericRef;
}

String buildSmartFormulaSnippet(String fnId, FormulaSnippetContext ctx) {
  final endRow = math.max(1, ctx.rowIndex > 0 ? ctx.rowIndex : ctx.totalRows);
  final targetRow = math.max(1, ctx.rowIndex > 0 ? ctx.rowIndex : 1);
  final range = '${ctx.colLetter}1:${ctx.colLetter}$endRow';
  final singleRef = ctx.rowIndex == 0
      ? '${ctx.colLetter}${math.min(ctx.totalRows, 2)}'
      : '${ctx.colLetter}$targetRow';
  final textRef = 'A${ctx.rowIndex + 1}';
  final prev = ctx.prevColLetter;
  final prevRef = ctx.sampleNumericRef ??
      (prev != null && prev.isNotEmpty && prev != 'A'
          ? '$prev${ctx.rowIndex + 1}'
          : singleRef);

  switch (fnId.toUpperCase()) {
    case 'SUM':
      return '=SUM($range)';
    case 'AVERAGE':
    case 'AVG':
      return '=AVERAGE($range)';
    case 'MIN':
      return '=MIN($range)';
    case 'MAX':
      return '=MAX($range)';
    case 'COUNT':
      return '=COUNT($range)';
    case 'COUNTA':
      return '=COUNTA(A1:A$endRow)';
    case 'MEDIAN':
      return '=MEDIAN($range)';
    case 'PRODUCT':
      return '=PRODUCT($range)';
    case 'COUNTIF':
      return '=COUNTIF($range, ">0")';
    case 'SUMIF':
      return '=SUMIF($range, ">0")';
    case 'IF':
      return '=IF($prevRef>100, "High", "Normal")';
    case 'IFERROR':
      return '=IFERROR($singleRef/1, 0)';
    case 'AND':
      return '=AND($prevRef>0, $singleRef>0)';
    case 'OR':
      return '=OR($prevRef>0, $singleRef>0)';
    case 'ROUND':
      return '=ROUND($singleRef, 2)';
    case 'ROUNDUP':
      return '=ROUNDUP($singleRef, 0)';
    case 'ROUNDDOWN':
      return '=ROUNDDOWN($singleRef, 0)';
    case 'ABS':
      return '=ABS($singleRef)';
    case 'SQRT':
      return '=SQRT($singleRef)';
    case 'POWER':
      return '=POWER($singleRef, 2)';
    case 'MOD':
      return '=MOD($singleRef, 2)';
    case 'CONCAT':
    case 'CONCATENATE':
      return '=CONCAT($textRef, " - ", $prevRef)';
    case 'LEN':
      return '=LEN($textRef)';
    case 'UPPER':
      return '=UPPER($textRef)';
    case 'LOWER':
      return '=LOWER($textRef)';
    case 'TRIM':
      return '=TRIM($textRef)';
    case 'LEFT':
      return '=LEFT($textRef, 4)';
    case 'RIGHT':
      return '=RIGHT($textRef, 4)';
    default:
      return '=${fnId.toUpperCase()}($range)';
  }
}

int colLetterToIndex(String col) {
  var index = 0;
  final upper = col.toUpperCase();
  for (var i = 0; i < upper.length; i++) {
    index = index * 26 + (upper.codeUnitAt(i) - 64);
  }
  return index - 1;
}

String indexToColLetter(int index) {
  var letter = '';
  var num = index;
  while (num >= 0) {
    letter = String.fromCharCode((num % 26) + 65) + letter;
    num = (num / 26).floor() - 1;
  }
  return letter;
}

class CellRef {
  const CellRef(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is CellRef && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'CellRef($row, $col)';
}

final RegExp _cellRefPattern = RegExp(r'^([A-Za-z]{1,3})(\d{1,4})$');

CellRef? parseCellRef(String ref) {
  final match = _cellRefPattern.firstMatch(ref.trim());
  if (match == null) return null;
  final col = colLetterToIndex(match.group(1)!);
  final row = int.parse(match.group(2)!, radix: 10) - 1;
  if (row < 0 || col < 0 || row > 10000 || col > 256) return null;
  return CellRef(row, col);
}

/// Builds the `"row,col"` (0-based) lookup map, skipping empty cells.
Map<String, String> buildCellLookupMap(List<List<String>> rows) {
  final map = <String, String>{};
  for (var r = 0; r < rows.length; r++) {
    final row = rows[r];
    for (var c = 0; c < row.length; c++) {
      final val = row[c];
      if (val.isNotEmpty) {
        map['$r,$c'] = val;
      }
    }
  }
  return map;
}

// --- JS-compatible scalar helpers -------------------------------------------

double _jsRound(double x) {
  if (!x.isFinite || x == 0) return x;
  return (x + 0.5).floorToDouble();
}

String _jsNumToString(double v) {
  if (v.isNaN) return 'NaN';
  if (v.isInfinite) return v.isNegative ? '-Infinity' : 'Infinity';
  if (v == 0) return '0';
  if (v == v.truncateToDouble() && v.abs() < 1e21) {
    return BigInt.from(v).toString();
  }
  return v.toString();
}

/// JS `Number(str)` semantics (empty/whitespace -> 0, invalid -> NaN).
double _jsToNumber(String s) {
  final t = s.trim();
  if (t.isEmpty) return 0;
  final v = double.tryParse(t);
  return v ?? double.nan;
}

String _groupDigits(String intPart) {
  if (intPart.length <= 3) return intPart;
  final buf = StringBuffer();
  final first = intPart.length % 3;
  var i = 0;
  if (first > 0) {
    buf.write(intPart.substring(0, first));
    i = first;
  }
  while (i < intPart.length) {
    if (buf.isNotEmpty) buf.write(',');
    buf.write(intPart.substring(i, i + 3));
    i += 3;
  }
  return buf.toString();
}

String _formatLocaleInteger(double v) {
  if (v.abs() >= 1e21) return _jsNumToString(v);
  final digits = BigInt.from(v.abs()).toString();
  final grouped = _groupDigits(digits);
  return v < 0 && grouped != '0' ? '-$grouped' : grouped;
}

String _formatLocaleTwoDecimals(double v) {
  final fixed = v.abs().toStringAsFixed(2);
  final dot = fixed.indexOf('.');
  final intPart = _groupDigits(fixed.substring(0, dot));
  final fracPart = fixed.substring(dot);
  final sign = v < 0 ? '-' : '';
  return '$sign$intPart$fracPart';
}

Object _parsePlainCellScalar(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final cleaned =
      trimmed.replaceAll(RegExp(r'[$,%]'), '').replaceAll(',', '');
  if (cleaned.isNotEmpty &&
      RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(cleaned)) {
    final parsedNum = double.tryParse(cleaned);
    if (parsedNum != null && parsedNum.isFinite) return parsedNum;
  }
  return raw;
}

double _toNumeric(Object val) {
  if (val is num) return val.toDouble();
  final s = val as String;
  final trimmed = s.trim();
  if (trimmed.isEmpty) return 0;
  final cleaned =
      trimmed.replaceAll(RegExp(r'[$,%]'), '').replaceAll(',', '');
  if (cleaned.isEmpty) return double.nan;
  final parsed = _jsToNumber(cleaned);
  return parsed.isFinite ? parsed : double.nan;
}

String _toDisplayString(Object val) {
  if (val is String) return val;
  final number = val as num;
  final d = number.toDouble();
  if (!d.isFinite) return errValue;
  return _jsNumToString(d);
}

bool _isTruthy(Object val) {
  if (val is num) {
    final d = val.toDouble();
    return !d.isNaN && d != 0;
  }
  final upper = (val as String).trim().toUpperCase();
  if (upper.isEmpty || upper == '0' || upper == 'FALSE') return false;
  return true;
}

class _CellEntry {
  const _CellEntry({
    required this.isEmpty,
    required this.isError,
    required this.value,
  });

  final bool isEmpty;
  final bool isError;
  final Object value;
}

_CellEntry _getEvaluatedCellEntry(
  int row,
  int col,
  Map<String, String> cellMap,
  Set<String> visited,
  int depth,
) {
  if (depth > _kMaxRecursionDepth) {
    return const _CellEntry(isEmpty: false, isError: true, value: errCycle);
  }
  final key = '$row,$col';
  if (visited.contains(key)) {
    return const _CellEntry(isEmpty: false, isError: true, value: errCycle);
  }
  final raw = cellMap[key];
  if (raw == null || raw.isEmpty) {
    return const _CellEntry(isEmpty: true, isError: false, value: '');
  }
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return const _CellEntry(isEmpty: true, isError: false, value: '');
  }
  if (!trimmed.startsWith('=')) {
    return _CellEntry(
      isEmpty: false,
      isError: false,
      value: _parsePlainCellScalar(raw),
    );
  }
  final evaluated = evaluateCellRawFromMap(row, col, cellMap, visited, depth);
  if (evaluated is String &&
      (evaluated == errCycle || evaluated == errValue)) {
    return _CellEntry(isEmpty: false, isError: true, value: evaluated);
  }
  return _CellEntry(isEmpty: false, isError: false, value: evaluated);
}

List<double> _expandNumericRange(
  CellRef startRef,
  CellRef endRef,
  Map<String, String> cellMap,
  Set<String> visited,
  int depth,
) {
  final minR = math.min(startRef.row, endRef.row);
  final maxR = math.max(startRef.row, endRef.row);
  final minC = math.min(startRef.col, endRef.col);
  final maxC = math.max(startRef.col, endRef.col);
  final cellCount = (maxR - minR + 1) * (maxC - minC + 1);
  if (cellCount > _kMaxRangeCells) return <double>[];

  final values = <double>[];
  for (var r = minR; r <= maxR; r++) {
    for (var c = minC; c <= maxC; c++) {
      final val = getNumericCellFromMap(r, c, cellMap, visited, depth + 1);
      if (!val.isNaN) values.add(val);
    }
  }
  return values;
}

class _RangeEntry {
  const _RangeEntry(this.row, this.col, this.entry);

  final int row;
  final int col;
  final _CellEntry entry;
}

List<_RangeEntry> _expandRawRangeEntries(
  CellRef startRef,
  CellRef endRef,
  Map<String, String> cellMap,
  Set<String> visited,
  int depth,
) {
  final minR = math.min(startRef.row, endRef.row);
  final maxR = math.max(startRef.row, endRef.row);
  final minC = math.min(startRef.col, endRef.col);
  final maxC = math.max(startRef.col, endRef.col);
  final cellCount = (maxR - minR + 1) * (maxC - minC + 1);
  if (cellCount > _kMaxRangeCells) return <_RangeEntry>[];

  final out = <_RangeEntry>[];
  for (var r = minR; r <= maxR; r++) {
    for (var c = minC; c <= maxC; c++) {
      out.add(_RangeEntry(
        r,
        c,
        _getEvaluatedCellEntry(r, c, cellMap, visited, depth + 1),
      ));
    }
  }
  return out;
}

final RegExp _criterionOpPattern = RegExp(r'^(<>|>=|<=|=|>|<)(.*)$', dotAll: true);

bool _matchesCriterion(_CellEntry entry, Object criterion) {
  if (entry.isError) return false;
  final critStr = _toDisplayString(criterion).trim();

  final opMatch = _criterionOpPattern.firstMatch(critStr);
  if (opMatch != null) {
    final op = opMatch.group(1)!;
    final rhsRaw = opMatch.group(2)!.trim();
    final rhsNum = _jsToNumber(
        rhsRaw.replaceAll(RegExp(r'[$,%]'), '').replaceAll(',', ''));
    final entryNum =
        entry.isEmpty ? double.nan : _toNumeric(entry.value);

    if (rhsRaw.isNotEmpty && rhsNum.isFinite && entryNum.isFinite) {
      if (op == '>') return entryNum > rhsNum;
      if (op == '>=') return entryNum >= rhsNum;
      if (op == '<') return entryNum < rhsNum;
      if (op == '<=') return entryNum <= rhsNum;
      if (op == '=') return entryNum == rhsNum;
      if (op == '<>') return entryNum != rhsNum;
    }

    final lhsLower =
        _toDisplayString(entry.value).trim().toLowerCase();
    final rhsLower = rhsRaw.toLowerCase();
    if (op == '=') return lhsLower == rhsLower;
    if (op == '<>') return lhsLower != rhsLower;
    return false;
  }

  if (criterion is num && !entry.isEmpty) {
    final n = _toNumeric(entry.value);
    return n.isFinite && n == criterion.toDouble();
  }

  final entryStr =
      _toDisplayString(entry.value).trim().toLowerCase();
  final targetStr = critStr.toLowerCase();
  if (entryStr == targetStr) return true;
  if (critStr.isNotEmpty && !entry.isEmpty) {
    final n1 = _toNumeric(entry.value);
    final n2 = _toNumeric(criterion);
    if (n1.isFinite && n2.isFinite && n1 == n2) return true;
  }
  return false;
}

// --- Tokenizer --------------------------------------------------------------

enum _TokType { num, str, ident, op, cmp, lparen, rparen, comma, colon }

class _Token {
  const _Token(this.type, [this.text = '', this.numValue = 0]);

  final _TokType type;
  final String text;
  final double numValue;
}

List<_Token>? _tokenize(String expr) {
  final tokens = <_Token>[];
  var i = 0;
  final len = expr.length;

  bool isDigit(String c) {
    final code = c.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  bool isAlpha(String c) {
    final code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  while (i < len) {
    final ch = expr[i];
    if (ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r') {
      i++;
      continue;
    }

    if (ch == '"') {
      i++;
      final buf = StringBuffer();
      var closed = false;
      while (i < len) {
        if (expr[i] == '"') {
          if (i + 1 < len && expr[i + 1] == '"') {
            buf.write('"');
            i += 2;
            continue;
          }
          closed = true;
          i++;
          break;
        }
        buf.write(expr[i]);
        i++;
        if (buf.length > _kMaxStringOutputLength) return null;
      }
      if (!closed) return null;
      tokens.add(_Token(_TokType.str, buf.toString()));
      continue;
    }

    if (isDigit(ch) || ch == '.') {
      final buf = StringBuffer();
      var dotCount = 0;
      while (i < len && (isDigit(expr[i]) || expr[i] == '.')) {
        if (expr[i] == '.') {
          dotCount++;
          if (dotCount > 1) return null;
        }
        buf.write(expr[i]);
        i++;
      }
      final numStr = buf.toString();
      double? parsed;
      if (numStr.endsWith('.')) {
        parsed = double.tryParse(numStr.substring(0, numStr.length - 1));
      } else {
        parsed = double.tryParse(numStr);
      }
      if (parsed == null || !parsed.isFinite) return null;
      tokens.add(_Token(_TokType.num, numStr, parsed));
      continue;
    }

    if (isAlpha(ch)) {
      final buf = StringBuffer();
      while (i < len && (isAlpha(expr[i]) || isDigit(expr[i]))) {
        buf.write(expr[i]);
        i++;
      }
      tokens.add(_Token(_TokType.ident, buf.toString()));
      continue;
    }

    // Two-char comparisons first
    if (i + 1 < len) {
      final two = expr.substring(i, i + 2);
      if (two == '<>' || two == '<=' || two == '>=') {
        tokens.add(_Token(_TokType.cmp, two));
        i += 2;
        continue;
      }
    }

    if (ch == '=' || ch == '<' || ch == '>') {
      tokens.add(_Token(_TokType.cmp, ch));
      i++;
      continue;
    }

    if (ch == '+' ||
        ch == '-' ||
        ch == '*' ||
        ch == '/' ||
        ch == '^' ||
        ch == '&') {
      tokens.add(_Token(_TokType.op, ch));
      i++;
      continue;
    }

    if (ch == '(') {
      tokens.add(const _Token(_TokType.lparen, '('));
      i++;
      continue;
    }
    if (ch == ')') {
      tokens.add(const _Token(_TokType.rparen, ')'));
      i++;
      continue;
    }
    if (ch == ',') {
      tokens.add(const _Token(_TokType.comma, ','));
      i++;
      continue;
    }
    if (ch == ':') {
      tokens.add(const _Token(_TokType.colon, ':'));
      i++;
      continue;
    }

    // Reject any unexpected characters cleanly
    return null;
  }

  return tokens;
}

({CellRef start, CellRef end})? _asRangeSlice(List<_Token> slice) {
  if (slice.length == 3 &&
      slice[0].type == _TokType.ident &&
      slice[1].type == _TokType.colon &&
      slice[2].type == _TokType.ident) {
    final start = parseCellRef(slice[0].text);
    final end = parseCellRef(slice[2].text);
    if (start != null && end != null) {
      return (start: start, end: end);
    }
  }
  return null;
}

// --- Parser -----------------------------------------------------------------

class _FormulaParser {
  _FormulaParser(this.tokens, this.cellMap, this.visited, this.depth);

  final List<_Token> tokens;
  final Map<String, String> cellMap;
  final Set<String> visited;
  final int depth;
  int _pos = 0;

  _Token? _peek([int offset = 0]) {
    final idx = _pos + offset;
    return idx >= 0 && idx < tokens.length ? tokens[idx] : null;
  }

  _Token? _consume() {
    if (_pos >= tokens.length) return null;
    return tokens[_pos++];
  }

  Object parse() {
    if (depth > _kMaxRecursionDepth || tokens.isEmpty) return double.nan;
    final result = _parseComparison();
    if (_pos != tokens.length) return double.nan;
    return result;
  }

  Object _evalSubTokens(List<_Token> subTokens) {
    if (subTokens.isEmpty) return double.nan;
    final sub = _FormulaParser(subTokens, cellMap, visited, depth + 1);
    return sub.parse();
  }

  List<List<_Token>>? _collectArgSlices() {
    final open = _consume();
    if (open == null || open.type != _TokType.lparen) return null;

    final args = <List<_Token>>[];
    var current = <_Token>[];
    var parenDepth = 0;

    while (_pos < tokens.length) {
      final tok = _consume()!;
      if (tok.type == _TokType.lparen) {
        parenDepth++;
        current.add(tok);
      } else if (tok.type == _TokType.rparen) {
        if (parenDepth == 0) {
          if (current.isNotEmpty || args.isNotEmpty) {
            args.add(current);
          }
          return args;
        }
        parenDepth--;
        current.add(tok);
      } else if (tok.type == _TokType.comma && parenDepth == 0) {
        args.add(current);
        current = <_Token>[];
      } else {
        current.add(tok);
      }
    }

    return null;
  }

  Object _parseComparison() {
    var left = _parseConcat();
    while (true) {
      final tok = _peek();
      if (tok == null || tok.type != _TokType.cmp) break;
      _consume();
      final right = _parseConcat();
      if (left is num && left.toDouble().isNaN) return double.nan;
      if (right is num && right.toDouble().isNaN) return double.nan;

      final ln = _toNumeric(left);
      final rn = _toNumeric(right);
      var cmpResult = false;
      final leftDisplay = _toDisplayString(left).trim();
      final rightDisplay = _toDisplayString(right).trim();
      if (ln.isFinite &&
          rn.isFinite &&
          (left is num || leftDisplay.isNotEmpty) &&
          (right is num || rightDisplay.isNotEmpty)) {
        if (tok.text == '=') {
          cmpResult = ln == rn;
        } else if (tok.text == '<>') {
          cmpResult = ln != rn;
        } else if (tok.text == '>') {
          cmpResult = ln > rn;
        } else if (tok.text == '>=') {
          cmpResult = ln >= rn;
        } else if (tok.text == '<') {
          cmpResult = ln < rn;
        } else if (tok.text == '<=') {
          cmpResult = ln <= rn;
        }
      } else {
        final ls = _toDisplayString(left).trim().toLowerCase();
        final rs = _toDisplayString(right).trim().toLowerCase();
        if (tok.text == '=') {
          cmpResult = ls == rs;
        } else if (tok.text == '<>') {
          cmpResult = ls != rs;
        } else if (tok.text == '>') {
          cmpResult = ls.compareTo(rs) > 0;
        } else if (tok.text == '>=') {
          cmpResult = ls.compareTo(rs) >= 0;
        } else if (tok.text == '<') {
          cmpResult = ls.compareTo(rs) < 0;
        } else if (tok.text == '<=') {
          cmpResult = ls.compareTo(rs) <= 0;
        }
      }
      left = cmpResult ? 1.0 : 0.0;
    }
    return left;
  }

  Object _parseConcat() {
    var left = _parseExpression();
    while (true) {
      final tok = _peek();
      if (tok != null && tok.type == _TokType.op && tok.text == '&') {
        _consume();
        final right = _parseExpression();
        if (left is num && left.toDouble().isNaN) return double.nan;
        if (right is num && right.toDouble().isNaN) return double.nan;
        final joined = _toDisplayString(left) + _toDisplayString(right);
        left = joined.length > _kMaxStringOutputLength
            ? joined.substring(0, _kMaxStringOutputLength)
            : joined;
      } else {
        break;
      }
    }
    return left;
  }

  Object _parseExpression() {
    var left = _parseTerm();
    while (true) {
      final tok = _peek();
      if (tok != null &&
          tok.type == _TokType.op &&
          (tok.text == '+' || tok.text == '-')) {
        _consume();
        final right = _parseTerm();
        final ln = _toNumeric(left);
        final rn = _toNumeric(right);
        left = tok.text == '+' ? ln + rn : ln - rn;
      } else {
        break;
      }
    }
    return left;
  }

  Object _parseTerm() {
    var left = _parsePower();
    while (true) {
      final tok = _peek();
      if (tok != null &&
          tok.type == _TokType.op &&
          (tok.text == '*' || tok.text == '/')) {
        _consume();
        final right = _parsePower();
        final ln = _toNumeric(left);
        final rn = _toNumeric(right);
        if (tok.text == '*') {
          left = ln * rn;
        } else {
          left = rn == 0 ? double.nan : ln / rn;
        }
      } else {
        break;
      }
    }
    return left;
  }

  Object _parsePower() {
    final left = _parseFactor();
    final tok = _peek();
    if (tok != null && tok.type == _TokType.op && tok.text == '^') {
      _consume();
      final right = _parsePower();
      final base = _toNumeric(left);
      final exp = _toNumeric(right);
      if (base.isNaN || exp.isNaN) return double.nan;
      if (exp == 0) return 1.0;
      return math.pow(base, exp).toDouble();
    }
    return left;
  }

  Object _parseFactor() {
    final tok = _peek();
    if (tok == null) return double.nan;

    if (tok.type == _TokType.op && (tok.text == '+' || tok.text == '-')) {
      _consume();
      final val = _toNumeric(_parseFactor());
      return tok.text == '-' ? -val : val;
    }

    if (tok.type == _TokType.num) {
      _consume();
      return tok.numValue;
    }

    if (tok.type == _TokType.str) {
      _consume();
      return tok.text;
    }

    if (tok.type == _TokType.lparen) {
      _consume();
      final val = _parseComparison();
      final close = _consume();
      if (close == null || close.type != _TokType.rparen) return double.nan;
      return val;
    }

    if (tok.type == _TokType.ident) {
      final upperIdent = tok.text.toUpperCase();
      final next = _peek(1);
      if (upperIdent == 'TRUE' &&
          (next == null || next.type != _TokType.lparen)) {
        _consume();
        return 1.0;
      }
      if (upperIdent == 'FALSE' &&
          (next == null || next.type != _TokType.lparen)) {
        _consume();
        return 0.0;
      }
      if (next != null && next.type == _TokType.lparen) {
        return _parseFunctionCall();
      }
      _consume();
      final ref = parseCellRef(tok.text);
      if (ref == null) return double.nan;
      final entry = _getEvaluatedCellEntry(
        ref.row,
        ref.col,
        cellMap,
        visited,
        depth + 1,
      );
      if (entry.isError) return double.nan;
      return entry.isEmpty ? '' : entry.value;
    }

    return double.nan;
  }

  Object _parseFunctionCall() {
    final fnTok = _consume();
    if (fnTok == null || fnTok.type != _TokType.ident) return double.nan;
    final fn = fnTok.text.toUpperCase();

    final argSlices = _collectArgSlices();
    if (argSlices == null) return double.nan;

    // Logical / Error handling
    if (fn == 'IF') {
      if (argSlices.length < 2 || argSlices.length > 3) return double.nan;
      final cond = _evalSubTokens(argSlices[0]);
      if (cond is num && cond.toDouble().isNaN) return double.nan;
      if (_isTruthy(cond)) {
        return _evalSubTokens(argSlices[1]);
      }
      if (argSlices.length == 3) {
        return _evalSubTokens(argSlices[2]);
      }
      return 0.0;
    }

    if (fn == 'IFERROR') {
      if (argSlices.length != 2) return double.nan;
      final primary = _evalSubTokens(argSlices[0]);
      if ((primary is num && !primary.toDouble().isFinite) ||
          primary == errValue ||
          primary == errCycle) {
        return _evalSubTokens(argSlices[1]);
      }
      return primary;
    }

    if (fn == 'AND') {
      if (argSlices.isEmpty) return double.nan;
      for (final slice in argSlices) {
        final range = _asRangeSlice(slice);
        if (range != null) {
          final vals = _expandNumericRange(
              range.start, range.end, cellMap, visited, depth);
          if (vals.any((v) => v == 0)) return 0.0;
        } else {
          final val = _evalSubTokens(slice);
          if (val is num && val.toDouble().isNaN) return double.nan;
          if (!_isTruthy(val)) return 0.0;
        }
      }
      return 1.0;
    }

    if (fn == 'OR') {
      if (argSlices.isEmpty) return double.nan;
      for (final slice in argSlices) {
        final range = _asRangeSlice(slice);
        if (range != null) {
          final vals = _expandNumericRange(
              range.start, range.end, cellMap, visited, depth);
          if (vals.any((v) => v != 0)) return 1.0;
        } else {
          final val = _evalSubTokens(slice);
          if (val is num && val.toDouble().isNaN) return double.nan;
          if (_isTruthy(val)) return 1.0;
        }
      }
      return 0.0;
    }

    // Rounding & single/pair math
    if (fn == 'ROUND' || fn == 'ROUNDUP' || fn == 'ROUNDDOWN') {
      if (argSlices.length != 2) return double.nan;
      final targetVal = _toNumeric(_evalSubTokens(argSlices[0]));
      final decVal = _toNumeric(_evalSubTokens(argSlices[1]));
      if (!targetVal.isFinite || !decVal.isFinite) return double.nan;
      final decimals =
          math.max(0, math.min(8, decVal.truncate())).toInt();
      final factor = math.pow(10, decimals).toDouble();
      if (fn == 'ROUND') return _jsRound(targetVal * factor) / factor;
      if (fn == 'ROUNDUP') {
        return targetVal >= 0
            ? (targetVal * factor).ceilToDouble() / factor
            : (targetVal * factor).floorToDouble() / factor;
      }
      return (targetVal * factor).truncateToDouble() / factor;
    }

    if (fn == 'ABS') {
      if (argSlices.length != 1) return double.nan;
      final val = _toNumeric(_evalSubTokens(argSlices[0]));
      return val.isFinite ? val.abs() : double.nan;
    }

    if (fn == 'SQRT') {
      if (argSlices.length != 1) return double.nan;
      final val = _toNumeric(_evalSubTokens(argSlices[0]));
      return val.isFinite && val >= 0 ? math.sqrt(val) : double.nan;
    }

    if (fn == 'POWER') {
      if (argSlices.length != 2) return double.nan;
      final base = _toNumeric(_evalSubTokens(argSlices[0]));
      final exp = _toNumeric(_evalSubTokens(argSlices[1]));
      if (base.isNaN || exp.isNaN) return double.nan;
      final out = math.pow(base, exp).toDouble();
      return out.isFinite ? out : double.nan;
    }

    if (fn == 'MOD') {
      if (argSlices.length != 2) return double.nan;
      final dividend = _toNumeric(_evalSubTokens(argSlices[0]));
      final div = _toNumeric(_evalSubTokens(argSlices[1]));
      if (!dividend.isFinite || !div.isFinite || div == 0) return double.nan;
      return dividend.remainder(div);
    }

    // Conditional aggregation: COUNTIF / SUMIF
    if (fn == 'COUNTIF') {
      if (argSlices.length != 2) return double.nan;
      final range = _asRangeSlice(argSlices[0]);
      if (range == null) return double.nan;
      final criterion = _evalSubTokens(argSlices[1]);
      if (criterion is num && criterion.toDouble().isNaN) return double.nan;
      final items = _expandRawRangeEntries(
          range.start, range.end, cellMap, visited, depth);
      return items
          .where((item) => _matchesCriterion(item.entry, criterion))
          .length
          .toDouble();
    }

    if (fn == 'SUMIF') {
      if (argSlices.length < 2 || argSlices.length > 3) return double.nan;
      final condRange = _asRangeSlice(argSlices[0]);
      if (condRange == null) return double.nan;
      final criterion = _evalSubTokens(argSlices[1]);
      if (criterion is num && criterion.toDouble().isNaN) return double.nan;
      final condItems = _expandRawRangeEntries(
          condRange.start, condRange.end, cellMap, visited, depth);
      final sumRange =
          argSlices.length > 2 ? _asRangeSlice(argSlices[2]) : null;
      if (argSlices.length > 2 && sumRange == null) return double.nan;
      final sumItems = sumRange != null
          ? _expandRawRangeEntries(
              sumRange.start, sumRange.end, cellMap, visited, depth)
          : condItems;

      var total = 0.0;
      for (var i = 0; i < condItems.length; i++) {
        if (_matchesCriterion(condItems[i].entry, criterion)) {
          final targetEntry =
              i < sumItems.length ? sumItems[i].entry : null;
          if (targetEntry != null &&
              !targetEntry.isEmpty &&
              !targetEntry.isError) {
            final targetNum = _toNumeric(targetEntry.value);
            if (targetNum.isFinite) total += targetNum;
          }
        }
      }
      return total;
    }

    // COUNTA counts non-empty cells (numbers + text)
    if (fn == 'COUNTA') {
      var count = 0;
      for (final slice in argSlices) {
        final range = _asRangeSlice(slice);
        if (range != null) {
          final items = _expandRawRangeEntries(
              range.start, range.end, cellMap, visited, depth);
          count += items.where((it) => !it.entry.isEmpty).length;
        } else {
          final val = _evalSubTokens(slice);
          if (val is num && val.toDouble().isNaN) return double.nan;
          if (_toDisplayString(val) != '') count += 1;
        }
      }
      return count.toDouble();
    }

    // Text functions
    if (fn == 'CONCAT' || fn == 'CONCATENATE') {
      var acc = '';
      for (final slice in argSlices) {
        final range = _asRangeSlice(slice);
        if (range != null) {
          final items = _expandRawRangeEntries(
              range.start, range.end, cellMap, visited, depth);
          for (final it in items) {
            if (it.entry.isError) return double.nan;
            acc += _toDisplayString(it.entry.value);
          }
        } else {
          final val = _evalSubTokens(slice);
          if (val is num && val.toDouble().isNaN) return double.nan;
          acc += _toDisplayString(val);
        }
        if (acc.length > _kMaxStringOutputLength) {
          return acc.substring(0, _kMaxStringOutputLength);
        }
      }
      return acc;
    }

    if (fn == 'LEN' || fn == 'UPPER' || fn == 'LOWER' || fn == 'TRIM') {
      if (argSlices.length != 1) return double.nan;
      final val = _evalSubTokens(argSlices[0]);
      if (val is num && val.toDouble().isNaN) return double.nan;
      final text = _toDisplayString(val);
      if (fn == 'LEN') return text.length.toDouble();
      if (fn == 'UPPER') return text.toUpperCase();
      if (fn == 'LOWER') return text.toLowerCase();
      return text.trim().replaceAll(RegExp(r'\s+'), ' ');
    }

    if (fn == 'LEFT' || fn == 'RIGHT') {
      if (argSlices.length != 2) return double.nan;
      final val = _evalSubTokens(argSlices[0]);
      final countVal = _toNumeric(_evalSubTokens(argSlices[1]));
      if ((val is num && val.toDouble().isNaN) ||
          !countVal.isFinite ||
          countVal < 0) {
        return double.nan;
      }
      final n = countVal.truncate();
      final text = _toDisplayString(val);
      if (fn == 'LEFT') {
        return n >= text.length ? text : text.substring(0, n);
      }
      if (n == 0) return '';
      return n >= text.length
          ? text
          : text.substring(text.length - n);
    }

    // Standard numeric range functions:
    // SUM, AVERAGE/AVG, MIN, MAX, COUNT, MEDIAN, PRODUCT
    final nums = <double>[];
    for (final slice in argSlices) {
      final range = _asRangeSlice(slice);
      if (range != null) {
        nums.addAll(_expandNumericRange(
            range.start, range.end, cellMap, visited, depth));
      } else {
        final val = _evalSubTokens(slice);
        if (val is num && val.toDouble().isNaN) return double.nan;
        final parsedNum = _toNumeric(val);
        if (parsedNum.isFinite) {
          nums.add(parsedNum);
        } else {
          return double.nan;
        }
      }
    }

    if (nums.isEmpty) return 0.0;
    if (fn == 'SUM') return nums.fold<double>(0, (a, b) => a + b);
    if (fn == 'AVERAGE' || fn == 'AVG') {
      return nums.fold<double>(0, (a, b) => a + b) / nums.length;
    }
    if (fn == 'MIN') return nums.reduce(math.min);
    if (fn == 'MAX') return nums.reduce(math.max);
    if (fn == 'COUNT') return nums.length.toDouble();
    if (fn == 'PRODUCT') return nums.fold<double>(1, (a, b) => a * b);
    if (fn == 'MEDIAN') {
      final sorted = List<double>.from(nums)..sort();
      final mid = sorted.length ~/ 2;
      return sorted.length.isEven
          ? (sorted[mid - 1] + sorted[mid]) / 2
          : sorted[mid];
    }

    return double.nan;
  }
}

// --- Public evaluation API --------------------------------------------------

/// Evaluates any raw cell at `(row, col)` (0-based) and returns either a double
/// or a String (raw value for non-formulas; `#ERR` / `#CYCLE!` for failures).
Object evaluateCellRawFromMap(
  int row,
  int col,
  Map<String, String> cellMap, [
  Set<String>? visited,
  int depth = 0,
]) {
  final key = '$row,$col';
  final raw = cellMap[key] ?? '';
  final trimmed = raw.trim();
  if (!trimmed.startsWith('=')) return raw;
  if (trimmed.length > _kMaxFormulaLength) return errValue;
  if (depth > _kMaxRecursionDepth) return errCycle;

  final seen = visited ?? <String>{};
  if (seen.contains(key)) return errCycle;
  final nextVisited = <String>{...seen, key};

  final expr = trimmed.substring(1).trim();
  final tokens = _tokenize(expr);
  if (tokens == null) return errValue;

  final parser = _FormulaParser(tokens, cellMap, nextVisited, depth + 1);
  final result = parser.parse();
  if (result is String) return result;
  final d = (result as num).toDouble();
  if (!d.isFinite) return errValue;
  return d;
}

/// Display string for a cell: `#ERR`/`#CYCLE!`/plain text as-is, numbers
/// rounded to 2 decimals then formatted with `en-US` grouping (integers with
/// separators, non-integers with exactly 2 fraction digits).
String evaluateCellFromMap(
  int row,
  int col,
  Map<String, String> cellMap, [
  Set<String>? visited,
  int depth = 0,
]) {
  final rawResult =
      evaluateCellRawFromMap(row, col, cellMap, visited, depth);
  if (rawResult is String) return rawResult;

  final raw = (rawResult as num).toDouble();
  final rounded = _jsRound(raw * 100) / 100;
  if (rounded == rounded.truncateToDouble()) {
    return _formatLocaleInteger(rounded);
  }
  return _formatLocaleTwoDecimals(rounded);
}

double getNumericCellFromMap(
  int row,
  int col,
  Map<String, String> cellMap, [
  Set<String>? visited,
  int depth = 0,
]) {
  if (depth > _kMaxRecursionDepth) return double.nan;
  final key = '$row,$col';
  final seen = visited ?? <String>{};
  if (seen.contains(key)) return double.nan;
  final raw = cellMap[key];
  if (raw == null || raw.trim().isEmpty) return double.nan;

  final trimmed = raw.trim();
  if (!trimmed.startsWith('=')) {
    final cleaned =
        trimmed.replaceAll(RegExp(r'[$,%]'), '').replaceAll(',', '');
    final parsed = _jsToNumber(cleaned);
    return parsed.isFinite ? parsed : double.nan;
  }

  final evaluated = evaluateCellRawFromMap(row, col, cellMap, seen, depth);
  if (evaluated == errCycle || evaluated == errValue) return double.nan;
  if (evaluated is num) {
    final d = evaluated.toDouble();
    return d.isFinite ? d : double.nan;
  }
  final cleaned =
      evaluated.toString().replaceAll(RegExp(r'[$,%]'), '').replaceAll(',', '');
  if (cleaned.isEmpty) return double.nan;
  final parsed = _jsToNumber(cleaned);
  return parsed.isFinite ? parsed : double.nan;
}

double getNumericCellValue(
  int row,
  int col,
  List<List<String>> rows, [
  Set<String>? visited,
  int depth = 0,
]) {
  return getNumericCellFromMap(
      row, col, buildCellLookupMap(rows), visited, depth);
}

String evaluateCell(
  int row,
  int col,
  List<List<String>> rows, [
  Set<String>? visited,
  int depth = 0,
]) {
  return evaluateCellFromMap(row, col, buildCellLookupMap(rows), visited, depth);
}

/// Static facade preserving the `FormulaEngine.*` call sites (constants,
/// helpers and evaluation entry points).
abstract final class FormulaEngine {
  static const int maxFormulaLength = _kMaxFormulaLength;
  static const int maxRecursionDepth = _kMaxRecursionDepth;
  static const int maxRangeCells = _kMaxRangeCells;
  static const int maxStringOutputLength = _kMaxStringOutputLength;

  static const String errCycle = '#CYCLE!';
  static const String errValue = '#ERR';

  static const List<FormulaCatalogEntry> catalog = excelFormulaCatalog;

  static int colLetterToIndex(String col) => _colLetterToIndexImpl(col);
  static String indexToColLetter(int index) => _indexToColLetterImpl(index);
  static Map<String, String> buildCellLookupMap(List<List<String>> rows) =>
      _buildCellLookupMapImpl(rows);
  static CellRef? parseCellRef(String ref) => _parseCellRefImpl(ref);
  static String buildSmartFormulaSnippet(
          String fnId, FormulaSnippetContext ctx) =>
      _buildSmartFormulaSnippetImpl(fnId, ctx);
  static String evaluateCellFromMap(
          int row, int col, Map<String, String> cellMap,
          [Set<String>? visited, int depth = 0]) =>
      _evaluateCellFromMapImpl(row, col, cellMap, visited, depth);
  static Object evaluateCellRawFromMap(
          int row, int col, Map<String, String> cellMap,
          [Set<String>? visited, int depth = 0]) =>
      _evaluateCellRawFromMapImpl(row, col, cellMap, visited, depth);
  static double getNumericCellFromMap(
          int row, int col, Map<String, String> cellMap,
          [Set<String>? visited, int depth = 0]) =>
      _getNumericCellFromMapImpl(row, col, cellMap, visited, depth);
  static double getNumericCellValue(
          int row, int col, List<List<String>> rows,
          [Set<String>? visited, int depth = 0]) =>
      _getNumericCellValueImpl(row, col, rows, visited, depth);
  static String evaluateCell(
          int row, int col, List<List<String>> rows,
          [Set<String>? visited, int depth = 0]) =>
      _evaluateCellImpl(row, col, rows, visited, depth);
}

/// Evaluates every cell of a worksheet into display strings using a single
/// shared lookup map. Pure/sendable so it can run inside `Isolate.run`.
List<List<String>> evaluateWorksheetRows(List<List<String>> rows) {
  final cellMap = buildCellLookupMap(rows);
  return [
    for (var r = 0; r < rows.length; r++)
      [
        for (var c = 0; c < rows[r].length; c++)
          evaluateCellFromMap(r, c, cellMap),
      ],
  ];
}

int _colLetterToIndexImpl(String col) => colLetterToIndex(col);
String _indexToColLetterImpl(int index) => indexToColLetter(index);
Map<String, String> _buildCellLookupMapImpl(List<List<String>> rows) =>
    buildCellLookupMap(rows);
CellRef? _parseCellRefImpl(String ref) => parseCellRef(ref);
String _buildSmartFormulaSnippetImpl(
        String fnId, FormulaSnippetContext ctx) =>
    buildSmartFormulaSnippet(fnId, ctx);
String _evaluateCellFromMapImpl(
        int row, int col, Map<String, String> cellMap,
        Set<String>? visited, int depth) =>
    evaluateCellFromMap(row, col, cellMap, visited, depth);
Object _evaluateCellRawFromMapImpl(
        int row, int col, Map<String, String> cellMap,
        Set<String>? visited, int depth) =>
    evaluateCellRawFromMap(row, col, cellMap, visited, depth);
double _getNumericCellFromMapImpl(
        int row, int col, Map<String, String> cellMap,
        Set<String>? visited, int depth) =>
    getNumericCellFromMap(row, col, cellMap, visited, depth);
double _getNumericCellValueImpl(
        int row, int col, List<List<String>> rows,
        Set<String>? visited, int depth) =>
    getNumericCellValue(row, col, rows, visited, depth);
String _evaluateCellImpl(
        int row, int col, List<List<String>> rows,
        Set<String>? visited, int depth) =>
    evaluateCell(row, col, rows, visited, depth);
