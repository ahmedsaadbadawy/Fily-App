import 'package:freezed_annotation/freezed_annotation.dart';

part 'excel_models.freezed.dart';
part 'excel_models.g.dart';

/// Web `ExcelSheet`.
@freezed
abstract class ExcelSheet with _$ExcelSheet {
  const factory ExcelSheet({
    required String name,
    @Default([]) List<String> columns,
    /// raw values or formulas like `=SUM(B2:B5)`
    @Default([]) List<List<String>> rows,
  }) = _ExcelSheet;

  factory ExcelSheet.fromJson(Map<String, dynamic> json) =>
      _$ExcelSheetFromJson(json);
}

/// Web `ExcelData` — active sheet state + optional multi-sheet book.
@freezed
abstract class ExcelData with _$ExcelData {
  const factory ExcelData({
    required String activeSheet,
    @Default([]) List<String> columns,
    /// raw values or formulas like `=SUM(B2:B5)`
    @Default([]) List<List<String>> rows,
    List<ExcelSheet>? sheets,
    int? chartColumnIdx,
    int? chartLabelColIdx,
  }) = _ExcelData;

  factory ExcelData.fromJson(Map<String, dynamic> json) =>
      _$ExcelDataFromJson(json);
}
