// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fily_document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PriorityAction _$PriorityActionFromJson(Map<String, dynamic> json) =>
    _PriorityAction(
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      ctaLabel: json['ctaLabel'] as String,
    );

Map<String, dynamic> _$PriorityActionToJson(_PriorityAction instance) =>
    <String, dynamic>{
      'title': instance.title,
      'subtitle': instance.subtitle,
      'ctaLabel': instance.ctaLabel,
    };

_FilyDocument _$FilyDocumentFromJson(Map<String, dynamic> json) =>
    _FilyDocument(
      id: json['id'] as String,
      name: json['name'] as String,
      format: $enumDecode(_$DocFormatEnumMap, json['format']),
      sizeLabel: json['sizeLabel'] as String,
      editedLabel: json['editedLabel'] as String,
      metaExtra: json['metaExtra'] as String,
      pinned: json['pinned'] as bool? ?? false,
      drive: $enumDecode(_$DriveSourceEnumMap, json['drive']),
      sha256: json['sha256'] as String?,
      priorityAction: json['priorityAction'] == null
          ? null
          : PriorityAction.fromJson(
              json['priorityAction'] as Map<String, dynamic>,
            ),
      pdfData: json['pdfData'] == null
          ? null
          : PdfData.fromJson(json['pdfData'] as Map<String, dynamic>),
      wordData: json['wordData'] == null
          ? null
          : WordData.fromJson(json['wordData'] as Map<String, dynamic>),
      excelData: json['excelData'] == null
          ? null
          : ExcelData.fromJson(json['excelData'] as Map<String, dynamic>),
      pptData: json['pptData'] == null
          ? null
          : PptData.fromJson(json['pptData'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FilyDocumentToJson(_FilyDocument instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'format': _$DocFormatEnumMap[instance.format]!,
      'sizeLabel': instance.sizeLabel,
      'editedLabel': instance.editedLabel,
      'metaExtra': instance.metaExtra,
      'pinned': instance.pinned,
      'drive': _$DriveSourceEnumMap[instance.drive]!,
      'sha256': instance.sha256,
      'priorityAction': instance.priorityAction?.toJson(),
      'pdfData': instance.pdfData?.toJson(),
      'wordData': instance.wordData?.toJson(),
      'excelData': instance.excelData?.toJson(),
      'pptData': instance.pptData?.toJson(),
    };

const _$DocFormatEnumMap = {
  DocFormat.pdf: 'pdf',
  DocFormat.word: 'word',
  DocFormat.excel: 'excel',
  DocFormat.ppt: 'ppt',
};

const _$DriveSourceEnumMap = {
  DriveSource.local: 'local',
  DriveSource.googleDrive: 'google_drive',
  DriveSource.onedrive: 'onedrive',
};
