import 'package:freezed_annotation/freezed_annotation.dart';

import 'doc_format.dart';
import 'drive_source.dart';
import 'excel_models.dart';
import 'pdf_models.dart';
import 'ppt_models.dart';
import 'word_models.dart';

part 'fily_document.freezed.dart';
part 'fily_document.g.dart';

/// Web `FilyDocument.priorityAction`.
@freezed
abstract class PriorityAction with _$PriorityAction {
  const factory PriorityAction({
    required String title,
    required String subtitle,
    required String ctaLabel,
  }) = _PriorityAction;

  factory PriorityAction.fromJson(Map<String, dynamic> json) =>
      _$PriorityActionFromJson(json);
}

/// Web `FilyDocument` — a single document of any format.
@freezed
abstract class FilyDocument with _$FilyDocument {
  const factory FilyDocument({
    required String id,
    required String name,
    required DocFormat format,
    required String sizeLabel,
    required String editedLabel,
    required String metaExtra,
    @Default(false) bool pinned,
    required DriveSource drive,
    String? sha256,
    PriorityAction? priorityAction,
    PdfData? pdfData,
    WordData? wordData,
    ExcelData? excelData,
    PptData? pptData,
  }) = _FilyDocument;

  factory FilyDocument.fromJson(Map<String, dynamic> json) =>
      _$FilyDocumentFromJson(json);
}
