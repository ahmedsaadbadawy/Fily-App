import 'package:json_annotation/json_annotation.dart';

/// Top-level screens (web `AppScreen`).
enum AppScreen {
  splash,
  login,
  hub,

  @JsonValue('pdf-editor')
  pdfEditor,

  @JsonValue('ppt-viewer')
  pptViewer,

  @JsonValue('word-editor')
  wordEditor,

  @JsonValue('excel-editor')
  excelEditor;
}
