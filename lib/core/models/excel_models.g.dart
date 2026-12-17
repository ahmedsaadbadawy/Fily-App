// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'excel_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExcelSheet _$ExcelSheetFromJson(Map<String, dynamic> json) => _ExcelSheet(
  name: json['name'] as String,
  columns:
      (json['columns'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  rows:
      (json['rows'] as List<dynamic>?)
          ?.map((e) => (e as List<dynamic>).map((e) => e as String).toList())
          .toList() ??
      const [],
);

Map<String, dynamic> _$ExcelSheetToJson(_ExcelSheet instance) =>
    <String, dynamic>{
      'name': instance.name,
      'columns': instance.columns,
      'rows': instance.rows,
    };

_ExcelData _$ExcelDataFromJson(Map<String, dynamic> json) => _ExcelData(
  activeSheet: json['activeSheet'] as String,
  columns:
      (json['columns'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  rows:
      (json['rows'] as List<dynamic>?)
          ?.map((e) => (e as List<dynamic>).map((e) => e as String).toList())
          .toList() ??
      const [],
  sheets: (json['sheets'] as List<dynamic>?)
      ?.map((e) => ExcelSheet.fromJson(e as Map<String, dynamic>))
      .toList(),
  chartColumnIdx: (json['chartColumnIdx'] as num?)?.toInt(),
  chartLabelColIdx: (json['chartLabelColIdx'] as num?)?.toInt(),
);

Map<String, dynamic> _$ExcelDataToJson(_ExcelData instance) =>
    <String, dynamic>{
      'activeSheet': instance.activeSheet,
      'columns': instance.columns,
      'rows': instance.rows,
      'sheets': instance.sheets?.map((e) => e.toJson()).toList(),
      'chartColumnIdx': instance.chartColumnIdx,
      'chartLabelColIdx': instance.chartLabelColIdx,
    };
