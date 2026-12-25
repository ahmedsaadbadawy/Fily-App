import 'dart:isolate';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/doc/document_mutations.dart';
import '../../core/doc/document_text.dart';
import '../../core/excel/csv_io.dart';
import '../../core/excel/formula_engine.dart';
import '../../core/excel/xlsx_io.dart';
import '../../core/models/excel_models.dart';
import '../../core/models/fily_document.dart';
import '../../core/storage/workspace_store.dart';

part 'excel_editor_state.dart';

/// Maximum logical grid size (100 rows x 50 columns) rendered on demand.
const int kExcelLogicalRows = 100;
const int kExcelLogicalCols = 50;

class ExcelEditorCubit extends Cubit<ExcelEditorState> {
  ExcelEditorCubit({
    required this.workspace,
    required this.docId,
  }) : super(const ExcelEditorState()) {
    _load();
  }

  final WorkspaceStore workspace;
  final String docId;

  int _computeGeneration = 0;

  FilyDocument? get _doc {
    for (final d in workspace.documents) {
      if (d.id == docId) return d;
    }
    return null;
  }

  ExcelData? get excelData => state.excelData;

  void _load() {
    final d = _doc;
    final data = d?.excelData;
    if (d == null || data == null) return;
    final normalized = _normalize(data);
    final display = evaluateWorksheetRows(normalized.rows);
    emit(state.copyWith(
      excelData: normalized,
      docName: d.name,
      displayRows: display,
      activeRow: 0,
      activeCol: 0,
    ));
  }

  ExcelData _normalize(ExcelData data) {
    final sheets = normalizeExcelSheets(data);
    final active = data.activeSheet.isEmpty ? 'Sheet1' : data.activeSheet;
    final activeSheet = sheets.where((s) => s.name == active).toList();
    if (activeSheet.isEmpty) {
      return data.copyWith(sheets: sheets);
    }
    final sheet = activeSheet.first;
    return data.copyWith(
      activeSheet: sheet.name,
      columns: List<String>.from(sheet.columns),
      rows: sheet.rows.map(List<String>.from).toList(),
      sheets: sheets,
    );
  }

  void _save(ExcelData next, {int? row, int? col}) {
    final d = _doc;
    if (d == null) return;
    workspace.updateDocument(d.copyWith(excelData: next));
    emit(state.copyWith(
      excelData: next,
      activeRow: row ?? state.activeRow,
      activeCol: col ?? state.activeCol,
    ));
    _recompute(next.rows);
  }

  /// Re-evaluates every cell on a background isolate. Results from stale
  /// generations are dropped.
  Future<void> _recompute(List<List<String>> rows) async {
    final generation = ++_computeGeneration;
    final snapshot = [for (final r in rows) List<String>.from(r)];
    emit(state.copyWith(
      isRecomputing: true,
      displayRows: snapshot,
    ));
    try {
      final result = await Isolate.run(() => evaluateWorksheetRows(snapshot));
      if (isClosed || generation != _computeGeneration) return;
      emit(state.copyWith(displayRows: result, isRecomputing: false));
    } catch (_) {
      if (isClosed || generation != _computeGeneration) return;
      emit(state.copyWith(
        displayRows: evaluateWorksheetRows(snapshot),
        isRecomputing: false,
      ));
    }
  }

  void setActiveCell(int row, int col) {
    final r = row < 0 ? 0 : row;
    final c = col < 0 ? 0 : col;
    if (r == state.activeRow && c == state.activeCol) return;
    emit(state.copyWith(activeRow: r, activeCol: c));
  }

  /// Raw stored value of the active cell (empty when out of range).
  String rawValueAt(int row, int col) {
    final data = state.excelData;
    if (data == null || row < 0 || row >= data.rows.length) return '';
    final line = data.rows[row];
    if (col < 0 || col >= line.length) return '';
    return line[col];
  }

  /// Display/evaluated value of the active cell.
  String displayValueAt(int row, int col) {
    final display = state.displayRows;
    if (row >= 0 && row < display.length) {
      final line = display[row];
      if (col >= 0 && col < line.length) return line[col];
    }
    return rawValueAt(row, col);
  }

  void setCell(int row, int col, String value, {bool select = true}) {
    final data = state.excelData;
    if (data == null || row < 0 || col < 0) return;
    final columns = List<String>.from(data.columns);
    while (columns.length <= col) {
      columns.add('Column ${columns.length + 1}');
    }
    final rows = data.rows.map(List<String>.from).toList();
    while (rows.length <= row) {
      rows.add(List<String>.filled(columns.length, ''));
    }
    for (var i = 0; i < rows.length; i++) {
      if (rows[i].length < columns.length) {
        rows[i].addAll(List<String>.filled(columns.length - rows[i].length, ''));
      }
    }
    rows[row][col] = value;
    final next = syncActiveExcelSheet(data, columns, rows);
    _save(
      next,
      row: select ? row : null,
      col: select ? col : null,
    );
  }

  void clearActiveCell() {
    setCell(state.activeRow, state.activeCol, '');
  }

  /* ----------------------------- Rows ----------------------------- */

  void insertRow({int? at}) {
    final data = state.excelData;
    if (data == null) return;
    final index = at ?? state.activeRow;
    final next = insertExcelRowAt(data, index);
    _save(next, row: index.clamp(0, next.rows.length - 1));
  }

  void deleteRow({int? at}) {
    final data = state.excelData;
    if (data == null || data.rows.length <= 1) return;
    final index = at ?? state.activeRow;
    final next = deleteExcelRowAt(data, index);
    _save(
      next,
      row: (index >= next.rows.length ? next.rows.length - 1 : index)
          .clamp(0, next.rows.length - 1),
    );
  }

  void moveRow(int index, int direction) {
    final data = state.excelData;
    if (data == null) return;
    final next = moveExcelRow(data, index, direction);
    final moved = index + direction;
    _save(
      next,
      row: moved.clamp(0, next.rows.length - 1),
    );
  }

  /* --------------------------- Columns ---------------------------- */

  void insertColumn({int? at}) {
    final data = state.excelData;
    if (data == null) return;
    final index = at ?? state.activeCol;
    final next = insertExcelColumnAt(data, index);
    _save(next, col: index.clamp(0, next.columns.length - 1));
  }

  void deleteColumn({int? at}) {
    final data = state.excelData;
    if (data == null || data.columns.length <= 1) return;
    final index = at ?? state.activeCol;
    final next = deleteExcelColumnAt(data, index);
    _save(
      next,
      col: (index >= next.columns.length ? next.columns.length - 1 : index)
          .clamp(0, next.columns.length - 1),
    );
  }

  void renameColumn(int colIndex, String header) {
    final data = state.excelData;
    if (data == null) return;
    final trimmed = header.trim();
    if (trimmed.isEmpty) return;
    _save(renameExcelColumnAt(data, colIndex, trimmed));
  }

  void moveColumn(int index, int direction) {
    final data = state.excelData;
    if (data == null) return;
    final target = index + direction;
    if (index < 0 ||
        index >= data.columns.length ||
        target < 0 ||
        target >= data.columns.length) {
      return;
    }
    final columns = List<String>.from(data.columns);
    final moved = columns.removeAt(index);
    columns.insert(target, moved);
    final rows = data.rows.map((row) {
      final copy = List<String>.from(row);
      while (copy.length < data.columns.length) {
        copy.add('');
      }
      final cell = copy.removeAt(index);
      copy.insert(target, cell);
      return copy;
    }).toList();
    _save(syncActiveExcelSheet(data, columns, rows), col: target);
  }

  void setChartColumns({int? valueCol, int? labelCol}) {
    final data = state.excelData;
    if (data == null) return;
    final next = data.copyWith(
      chartColumnIdx: valueCol ?? data.chartColumnIdx,
      chartLabelColIdx: labelCol ?? data.chartLabelColIdx,
    );
    final d = _doc;
    if (d == null) return;
    workspace.updateDocument(d.copyWith(excelData: next));
    emit(state.copyWith(excelData: next));
  }

  /* ---------------------------- Sheets ---------------------------- */

  void addSheet([String? name]) {
    final data = state.excelData;
    if (data == null) return;
    final next = _normalize(addExcelSheet(data, name));
    _save(next, row: 0, col: 0);
  }

  void duplicateSheet() {
    final data = state.excelData;
    if (data == null) return;
    final next = _normalize(duplicateExcelSheet(data));
    _save(next, row: 0, col: 0);
  }

  void renameSheet(String newName) {
    final data = state.excelData;
    if (data == null) return;
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final next = renameExcelSheet(data, trimmed);
    _save(next);
  }

  void deleteSheet(String sheetName) {
    final data = state.excelData;
    if (data == null) return;
    final next = _normalize(deleteExcelSheet(data, sheetName));
    _save(next, row: 0, col: 0);
  }

  void switchSheet(String sheetName) {
    final data = state.excelData;
    if (data == null || data.activeSheet == sheetName) return;
    final next = _normalize(switchExcelSheet(data, sheetName));
    _save(next, row: 0, col: 0);
  }

  /* ------------------------- Stats & chart ------------------------ */

  ExcelColumnStats columnStats([int? col]) =>
      computeExcelColumnStats(state.excelData?.rows ?? const [], col ?? state.activeCol);

  int get chartValueColumn {
    final data = state.excelData;
    if (data == null) return 0;
    final configured = data.chartColumnIdx;
    if (configured != null && configured >= 0 && configured < data.columns.length) {
      return configured;
    }
    for (var c = 1; c < data.columns.length; c++) {
      final stats = computeExcelColumnStats(data.rows, c);
      if (stats.count > 0) return c;
    }
    for (var c = 0; c < data.columns.length; c++) {
      final stats = computeExcelColumnStats(data.rows, c);
      if (stats.count > 0) return c;
    }
    return 0;
  }

  int get chartLabelColumn {
    final data = state.excelData;
    if (data == null) return 0;
    final configured = data.chartLabelColIdx;
    if (configured != null && configured >= 0 && configured < data.columns.length) {
      return configured;
    }
    final valueCol = chartValueColumn;
    for (var c = 0; c < data.columns.length; c++) {
      if (c != valueCol) return c;
    }
    return 0;
  }

  /* ----------------------- Import / Export ------------------------ */

  void importCsv(String csvText) {
    final imported = CsvIo.import(csvText);
    _save(_normalize(imported), row: 0, col: 0);
  }

  void importXlsx(Uint8List bytes) {
    final imported = XlsxIo.import(bytes);
    _save(_normalize(imported), row: 0, col: 0);
  }

  String exportCsv() => CsvIo.export(state.excelData ?? _emptyExcel());

  Uint8List exportXlsx() => XlsxIo.export(state.excelData ?? _emptyExcel());

  ExcelData _emptyExcel() => const ExcelData(
        activeSheet: 'Sheet 1',
        columns: ['Column A', 'Column B', 'Column C'],
        rows: [
          ['', '', ''],
          ['', '', ''],
        ],
        sheets: [
          ExcelSheet(
            name: 'Sheet 1',
            columns: ['Column A', 'Column B', 'Column C'],
            rows: [
              ['', '', ''],
              ['', '', ''],
            ],
          ),
        ],
      );

  /* ------------------------ Formula snippets ---------------------- */

  FormulaSnippetContext snippetContext() {
    final data = state.excelData;
    final col = indexToColLetter(state.activeCol);
    final prev = state.activeCol > 0
        ? indexToColLetter(state.activeCol - 1)
        : null;
    return FormulaSnippetContext(
      colLetter: col,
      rowIndex: state.activeRow,
      totalRows: data?.rows.length ?? 0,
      prevColLetter: prev,
    );
  }

  /// Suggestions for the function name currently typed after `=`.
  List<FormulaCatalogEntry> functionSuggestions(String input) {
    final trimmed = input.trimLeft().toUpperCase();
    if (!trimmed.startsWith('=')) return const [];
    final match = RegExp(r'^=\s*([A-Z][A-Z0-9]*)$').firstMatch(trimmed);
    if (match == null) return const [];
    final prefix = match.group(1)!;
    final exact = excelFormulaCatalog.where((e) => e.id == prefix);
    final starts = excelFormulaCatalog
        .where((e) => e.id != prefix && e.id.startsWith(prefix))
        .take(6);
    return [...exact, ...starts];
  }

  String snippetFor(FormulaCatalogEntry entry) =>
      buildSmartFormulaSnippet(entry.id, snippetContext());
}
