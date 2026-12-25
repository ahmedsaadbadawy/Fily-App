part of 'excel_editor_cubit.dart';

class ExcelEditorState extends Equatable {
  const ExcelEditorState({
    this.excelData,
    this.docName = '',
    this.activeRow = 0,
    this.activeCol = 0,
    this.displayRows = const [],
    this.isRecomputing = false,
  });

  final ExcelData? excelData;
  final String docName;
  final int activeRow;
  final int activeCol;

  /// Evaluated display values, computed off the UI thread in an isolate.
  final List<List<String>> displayRows;
  final bool isRecomputing;

  ExcelEditorState copyWith({
    ExcelData? excelData,
    String? docName,
    int? activeRow,
    int? activeCol,
    List<List<String>>? displayRows,
    bool? isRecomputing,
  }) =>
      ExcelEditorState(
        excelData: excelData ?? this.excelData,
        docName: docName ?? this.docName,
        activeRow: activeRow ?? this.activeRow,
        activeCol: activeCol ?? this.activeCol,
        displayRows: displayRows ?? this.displayRows,
        isRecomputing: isRecomputing ?? this.isRecomputing,
      );

  @override
  List<Object?> get props =>
      [excelData, docName, activeRow, activeCol, displayRows, isRecomputing];
}
