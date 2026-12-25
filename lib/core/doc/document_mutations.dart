import '../models/excel_models.dart';
import '../models/ppt_models.dart';
import '../models/word_models.dart';

/// Pure-Dart immutable document mutations for Word, Excel, and PPT.
/// Faithful port of `Fily-web/src/utils/documentMutations.ts`.

List<T> reorderArray<T>(List<T> list, int fromIndex, int toIndex) {
  if (fromIndex < 0 ||
      toIndex < 0 ||
      fromIndex >= list.length ||
      toIndex >= list.length ||
      fromIndex == toIndex) {
    return List<T>.from(list);
  }
  final copy = List<T>.from(list);
  final moved = copy.removeAt(fromIndex);
  copy.insert(toIndex, moved);
  return copy;
}

/* ---------------- Word mutations ---------------- */

List<WordSection> moveWordSection(
  List<WordSection> sections,
  String sectionId,
  int direction,
) {
  final idx = sections.indexWhere((s) => s.id == sectionId);
  if (idx == -1) return List<WordSection>.from(sections);
  return reorderArray(sections, idx, idx + direction);
}

List<WordSection> duplicateWordSection(
  List<WordSection> sections,
  String sectionId,
  String newId, [
  String copySuffix = '(Copy)',
]) {
  final idx = sections.indexWhere((s) => s.id == sectionId);
  if (idx == -1) return List<WordSection>.from(sections);
  final source = sections[idx];
  final clone = WordSection(
    id: newId,
    heading: source.heading.isNotEmpty
        ? '${source.heading} $copySuffix'
        : copySuffix,
    body: source.body,
  );
  final next = List<WordSection>.from(sections);
  next.insert(idx + 1, clone);
  return next;
}

/* ---------------- Excel mutations ---------------- */

List<String> _copyStrings(List<String> list) => List<String>.from(list);

List<List<String>> _copyRows(List<List<String>> rows) =>
    rows.map((r) => List<String>.from(r)).toList();

List<ExcelSheet> normalizeExcelSheets(ExcelData excel) {
  final sheets = excel.sheets;
  if (sheets != null && sheets.isNotEmpty) {
    return sheets.map((sheet) {
      if (sheet.name == excel.activeSheet) {
        return ExcelSheet(
          name: sheet.name,
          columns: _copyStrings(excel.columns),
          rows: _copyRows(excel.rows),
        );
      }
      return ExcelSheet(
        name: sheet.name,
        columns: _copyStrings(sheet.columns),
        rows: _copyRows(sheet.rows),
      );
    }).toList();
  }
  return [
    ExcelSheet(
      name: excel.activeSheet.isNotEmpty ? excel.activeSheet : 'Sheet1',
      columns: _copyStrings(excel.columns),
      rows: _copyRows(excel.rows),
    ),
  ];
}

ExcelData syncActiveExcelSheet(
  ExcelData excel,
  List<String> columns,
  List<List<String>> rows,
) {
  final normalized = normalizeExcelSheets(excel);
  final updatedSheets = normalized.map((s) {
    if (s.name == excel.activeSheet) {
      return ExcelSheet(
        name: s.name,
        columns: _copyStrings(columns),
        rows: _copyRows(rows),
      );
    }
    return s;
  }).toList();
  return excel.copyWith(
    columns: _copyStrings(columns),
    rows: _copyRows(rows),
    sheets: updatedSheets,
  );
}

ExcelData addExcelSheet(ExcelData excel, [String? requestedName]) {
  final normalized = normalizeExcelSheets(excel);
  var idx = normalized.length + 1;
  final request = requestedName?.trim() ?? '';
  var candidate = request.isNotEmpty ? request : 'Sheet$idx';
  final existing = normalized.map((s) => s.name).toSet();
  while (existing.contains(candidate)) {
    idx += 1;
    candidate = 'Sheet$idx';
  }
  final newCols = ['Column A', 'Column B', 'Column C'];
  final newRows = [
    ['', '', ''],
    ['', '', ''],
  ];
  return excel.copyWith(
    activeSheet: candidate,
    columns: _copyStrings(newCols),
    rows: _copyRows(newRows),
    sheets: [
      ...normalized,
      ExcelSheet(
        name: candidate,
        columns: _copyStrings(newCols),
        rows: _copyRows(newRows),
      ),
    ],
  );
}

ExcelData duplicateExcelSheet(ExcelData excel) {
  final normalized = normalizeExcelSheets(excel);
  final baseName = '${excel.activeSheet} Copy';
  var candidate = baseName;
  var suffix = 2;
  final existing = normalized.map((s) => s.name).toSet();
  while (existing.contains(candidate)) {
    candidate = '$baseName $suffix';
    suffix += 1;
  }
  final clonedCols = _copyStrings(excel.columns);
  final clonedRows = _copyRows(excel.rows);
  return excel.copyWith(
    activeSheet: candidate,
    columns: _copyStrings(clonedCols),
    rows: _copyRows(clonedRows),
    sheets: [
      ...normalized,
      ExcelSheet(
        name: candidate,
        columns: _copyStrings(clonedCols),
        rows: _copyRows(clonedRows),
      ),
    ],
  );
}

ExcelData renameExcelSheet(ExcelData excel, String newName) {
  final trimmed = newName.trim();
  if (trimmed.isEmpty || trimmed == excel.activeSheet) return excel;
  final normalized = normalizeExcelSheets(excel);
  if (normalized.any((s) => s.name == trimmed)) return excel;
  final updatedSheets = normalized
      .map((s) =>
          s.name == excel.activeSheet ? s.copyWith(name: trimmed) : s)
      .toList();
  return excel.copyWith(
    activeSheet: trimmed,
    sheets: updatedSheets,
  );
}

ExcelData deleteExcelSheet(ExcelData excel, String sheetName) {
  final normalized = normalizeExcelSheets(excel);
  if (normalized.length <= 1) return excel;
  final remaining = normalized.where((s) => s.name != sheetName).toList();
  if (remaining.length == normalized.length) return excel;
  final nextActive = remaining.first;
  return excel.copyWith(
    activeSheet: nextActive.name,
    columns: _copyStrings(nextActive.columns),
    rows: _copyRows(nextActive.rows),
    sheets: remaining,
  );
}

ExcelData insertExcelRowAt(
  ExcelData excel,
  int index, [
  List<String>? rowValues,
]) {
  final colsLen = excel.columns.isNotEmpty ? excel.columns.length : 1;
  final blank = List<String>.generate(
      colsLen, (idx) => idx < (rowValues?.length ?? 0) ? rowValues![idx] : '');
  final clampedIdx = index.clamp(0, excel.rows.length);
  final nextRows = _copyRows(excel.rows);
  nextRows.insert(clampedIdx, blank);
  return syncActiveExcelSheet(excel, _copyStrings(excel.columns), nextRows);
}

ExcelData deleteExcelRowAt(ExcelData excel, int rowIndex) {
  if (excel.rows.length <= 1) return excel;
  if (rowIndex < 0 || rowIndex >= excel.rows.length) return excel;
  final nextRows = <List<String>>[
    for (var idx = 0; idx < excel.rows.length; idx++)
      if (idx != rowIndex) List<String>.from(excel.rows[idx]),
  ];
  return syncActiveExcelSheet(excel, _copyStrings(excel.columns), nextRows);
}

ExcelData moveExcelRow(ExcelData excel, int rowIndex, int direction) {
  final nextRows = reorderArray(
    _copyRows(excel.rows),
    rowIndex,
    rowIndex + direction,
  );
  return syncActiveExcelSheet(excel, _copyStrings(excel.columns), nextRows);
}

ExcelData insertExcelColumnAt(
  ExcelData excel,
  int colIndex, [
  String? headerName,
]) {
  final clamped = colIndex.clamp(0, excel.columns.length);
  final nextCols = List<String>.from(excel.columns);
  nextCols.insert(
    clamped,
    (headerName != null && headerName.isNotEmpty)
        ? headerName
        : 'Column ${excel.columns.length + 1}',
  );
  final nextRows = excel.rows.map((row) {
    final copy = List<String>.from(row);
    copy.insert(clamped.clamp(0, copy.length), '');
    return copy;
  }).toList();
  return syncActiveExcelSheet(excel, nextCols, nextRows);
}

ExcelData renameExcelColumnAt(
  ExcelData excel,
  int colIndex,
  String newHeader,
) {
  if (colIndex < 0 || colIndex >= excel.columns.length) return excel;
  final nextCols = List<String>.from(excel.columns);
  nextCols[colIndex] = newHeader;
  return syncActiveExcelSheet(excel, nextCols, _copyRows(excel.rows));
}

ExcelData deleteExcelColumnAt(ExcelData excel, int colIndex) {
  if (excel.columns.length <= 1) return excel;
  if (colIndex < 0 || colIndex >= excel.columns.length) return excel;
  final nextCols = <String>[
    for (var idx = 0; idx < excel.columns.length; idx++)
      if (idx != colIndex) excel.columns[idx],
  ];
  final nextRows = excel.rows
      .map((row) => <String>[
            for (var idx = 0; idx < row.length; idx++)
              if (idx != colIndex) row[idx],
          ])
      .toList();
  return syncActiveExcelSheet(excel, nextCols, nextRows);
}

/// Switches the active sheet after syncing the current sheet's edits, copying
/// the target sheet's columns/rows into the top-level active fields.
ExcelData switchExcelSheet(ExcelData excel, String sheetName) {
  final normalized = normalizeExcelSheets(excel);
  final target = normalized.where((s) => s.name == sheetName).toList();
  if (target.isEmpty) {
    return excel.copyWith(sheets: normalized);
  }
  final sheet = target.first;
  return excel.copyWith(
    activeSheet: sheet.name,
    columns: _copyStrings(sheet.columns),
    rows: _copyRows(sheet.rows),
    sheets: normalized,
  );
}

/* ---------------- PPT mutations ---------------- */

PresentationSlide clonePresentationSlide(
  PresentationSlide slide,
  String newId,
  int slideNumber,
) {
  return slide.copyWith(
    id: newId,
    slideNumber: slideNumber,
    bullets: slide.bullets?.toList(),
    secondaryBullets: slide.secondaryBullets?.toList(),
    metrics: slide.metrics?.map((m) => m.copyWith()).toList(),
    shapes: slide.shapes?.map((s) => s.copyWith()).toList(),
  );
}

List<PresentationSlide> renumberSlides(List<PresentationSlide> slides) {
  return [
    for (var idx = 0; idx < slides.length; idx++)
      slides[idx].copyWith(slideNumber: idx + 1),
  ];
}

SlideOverlayElement createSlideOverlayElement(
  SlideOverlayKind kind,
  String id,
  String color, {
  String? text,
  String? imageDataUrl,
}) {
  if (kind == SlideOverlayKind.image) {
    return SlideOverlayElement(
      id: id,
      kind: kind,
      x: 56,
      y: 26,
      widthPct: 26,
      heightPct: 28,
      scale: 1,
      rotationDeg: 0,
      color: color,
      imageDataUrl: imageDataUrl,
    );
  }
  if (kind == SlideOverlayKind.badge) {
    return SlideOverlayElement(
      id: id,
      kind: kind,
      x: 68,
      y: 14,
      widthPct: 18,
      heightPct: 8,
      scale: 1,
      rotationDeg: 0,
      color: '#ffffff',
      fillColor: color,
      text: (text != null && text.isNotEmpty) ? text : 'KEY HIGHLIGHT',
    );
  }
  if (kind == SlideOverlayKind.callout) {
    return SlideOverlayElement(
      id: id,
      kind: kind,
      x: 14,
      y: 66,
      widthPct: 32,
      heightPct: 14,
      scale: 1,
      rotationDeg: 0,
      color: color,
      fillColor: 'rgba(255,255,255,0.92)',
      text: (text != null && text.isNotEmpty) ? text : 'Custom Slide Callout',
    );
  }
  return SlideOverlayElement(
    id: id,
    kind: kind,
    x: 42,
    y: 40,
    widthPct: kind == SlideOverlayKind.circle ? 14 : 20,
    heightPct: kind == SlideOverlayKind.circle ? 22 : 14,
    scale: 1,
    rotationDeg: 0,
    color: color,
    fillColor: '${color}24',
  );
}
