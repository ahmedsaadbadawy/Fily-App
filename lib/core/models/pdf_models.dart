import 'package:freezed_annotation/freezed_annotation.dart';

part 'pdf_models.freezed.dart';
part 'pdf_models.g.dart';

/// Annotation / highlight / text-item color (web `'amber' | 'emerald'
/// | 'blue' | 'red'`).
enum NoteColor {
  @JsonValue('amber')
  amber,
  @JsonValue('emerald')
  emerald,
  @JsonValue('blue')
  blue,
  @JsonValue('red')
  red;
}

/// PdfSecurityReport.openMode (web `'as-is' | 'safe-copy'
/// | 'rasterized'`).
enum PdfOpenMode {
  @JsonValue('as-is')
  asIs,
  @JsonValue('safe-copy')
  safeCopy,
  @JsonValue('rasterized')
  rasterized;
}

/// Risk level (web `'low' | 'medium' | 'high'`).
enum RiskLevel {
  low,
  medium,
  high;
}

/// Bidirectional text direction (web `'rtl' | 'ltr'`).
enum TextDir {
  ltr,
  rtl;
}

/// Web `PdfShapeKind`.
enum PdfShapeKind {
  rect,
  circle,
  arrow,
  line,
  check,
  @JsonValue('highlight-box')
  highlightBox;
}

/// One ink point (used by [PdfStroke] and PPT ink strokes).
@freezed
abstract class PdfPoint with _$PdfPoint {
  const factory PdfPoint({
    required double x,
    required double y,
  }) = _PdfPoint;

  factory PdfPoint.fromJson(Map<String, dynamic> json) =>
      _$PdfPointFromJson(json);
}

/// Web `PdfAnnotationNote`.
@freezed
abstract class PdfAnnotationNote with _$PdfAnnotationNote {
  const factory PdfAnnotationNote({
    required String id,
    required int page,
    required String author,
    required String timestamp,
    required String text,
    required NoteColor color,
  }) = _PdfAnnotationNote;

  factory PdfAnnotationNote.fromJson(Map<String, dynamic> json) =>
      _$PdfAnnotationNoteFromJson(json);
}

/// Web `PdfStroke` — freehand ink.
@freezed
abstract class PdfStroke with _$PdfStroke {
  const factory PdfStroke({
    required String id,
    required int page,
    required String color,
    required double strokeWidth,
    required List<PdfPoint> points,
  }) = _PdfStroke;

  factory PdfStroke.fromJson(Map<String, dynamic> json) =>
      _$PdfStrokeFromJson(json);
}

/// Web `PdfTextBox`.
@freezed
abstract class PdfTextBox with _$PdfTextBox {
  const factory PdfTextBox({
    required String id,
    required int page,
    required double x,
    required double y,
    required String text,
    required String color,
    double? scale,
    double? widthPct,
    double? rotationDeg,
  }) = _PdfTextBox;

  factory PdfTextBox.fromJson(Map<String, dynamic> json) =>
      _$PdfTextBoxFromJson(json);
}

/// Web `PdfStamp`.
@freezed
abstract class PdfStamp with _$PdfStamp {
  const factory PdfStamp({
    required String id,
    required int page,
    required double x,
    required double y,
    required String label,
    String? color,
    double? scale,
    double? rotationDeg,
  }) = _PdfStamp;

  factory PdfStamp.fromJson(Map<String, dynamic> json) =>
      _$PdfStampFromJson(json);
}

/// Web `PdfShapeOverlay`.
@freezed
abstract class PdfShapeOverlay with _$PdfShapeOverlay {
  const factory PdfShapeOverlay({
    required String id,
    required int page,
    required PdfShapeKind kind,
    required double x,
    required double y,
    required double widthPct,
    required double heightPct,
    required String color,
    String? fillColor,
    double? strokeWidth,
    double? rotationDeg,
  }) = _PdfShapeOverlay;

  factory PdfShapeOverlay.fromJson(Map<String, dynamic> json) =>
      _$PdfShapeOverlayFromJson(json);
}

/// Web `PdfImageOverlay`.
@freezed
abstract class PdfImageOverlay with _$PdfImageOverlay {
  const factory PdfImageOverlay({
    required String id,
    required int page,
    required String dataUrl,
    required double x,
    required double y,
    required double widthPct,
    double? scale,
    double? rotationDeg,
    String? alt,
  }) = _PdfImageOverlay;

  factory PdfImageOverlay.fromJson(Map<String, dynamic> json) =>
      _$PdfImageOverlayFromJson(json);
}

/// Web `PdfLinkAnnotation`.
@freezed
abstract class PdfLinkAnnotation with _$PdfLinkAnnotation {
  const factory PdfLinkAnnotation({
    required String id,
    required int page,
    required String label,
    required String url,
    required double x,
    required double y,
  }) = _PdfLinkAnnotation;

  factory PdfLinkAnnotation.fromJson(Map<String, dynamic> json) =>
      _$PdfLinkAnnotationFromJson(json);
}

/// Web `PdfSignaturePlacement`.
@freezed
abstract class PdfSignaturePlacement with _$PdfSignaturePlacement {
  const factory PdfSignaturePlacement({
    required String id,
    required String signerName,
    required String role,
    required String signedAt,
    String? imageDataUrl,
    String? color,
    required bool valid,
    required int page,
    double? x,
    double? y,
    double? scale,
    double? rotationDeg,
  }) = _PdfSignaturePlacement;

  factory PdfSignaturePlacement.fromJson(Map<String, dynamic> json) =>
      _$PdfSignaturePlacementFromJson(json);
}

/// Web `PdfPhraseHighlight`.
@freezed
abstract class PdfPhraseHighlight with _$PdfPhraseHighlight {
  const factory PdfPhraseHighlight({
    required String phrase,
    required NoteColor color,
  }) = _PdfPhraseHighlight;

  factory PdfPhraseHighlight.fromJson(Map<String, dynamic> json) =>
      _$PdfPhraseHighlightFromJson(json);
}

/// Web `PdfPageSection`.
@freezed
abstract class PdfPageSection with _$PdfPageSection {
  const factory PdfPageSection({
    required String heading,
    required String body,
    String? highlightedPhrase,
    List<PdfPhraseHighlight>? highlights,
    String? strikethroughPhrase,
    String? replacementPhrase,
  }) = _PdfPageSection;

  factory PdfPageSection.fromJson(Map<String, dynamic> json) =>
      _$PdfPageSectionFromJson(json);
}

/// Web `PdfTextItem` — positioned text block on a page.
@freezed
abstract class PdfTextItem with _$PdfTextItem {
  const factory PdfTextItem({
    required String id,
    required String text,
    String? editedText,
    double? editedFontScale,
    @Default(false) bool deleted,
    @Default(false) bool redacted,
    NoteColor? highlightColor,
    /// left edge, 0..100 of page
    required double xPct,
    /// top edge, 0..100 of page
    required double yPct,
    /// width, 0..100 of page
    required double wPct,
    /// height, 0..100 of page
    required double hPct,
    required double fontSizePx,
    required TextDir dir,
  }) = _PdfTextItem;

  factory PdfTextItem.fromJson(Map<String, dynamic> json) =>
      _$PdfTextItemFromJson(json);
}

/// Web inline `{ id, x, y, w, h }` redaction rectangle on a page.
@freezed
abstract class PdfRedactionBox with _$PdfRedactionBox {
  const factory PdfRedactionBox({
    required String id,
    required double x,
    required double y,
    required double w,
    required double h,
  }) = _PdfRedactionBox;

  factory PdfRedactionBox.fromJson(Map<String, dynamic> json) =>
      _$PdfRedactionBoxFromJson(json);
}

/// Web `PdfPageContent`.
@freezed
abstract class PdfPageContent with _$PdfPageContent {
  const factory PdfPageContent({
    required int pageNumber,
    required String headerLeft,
    required String headerRight,
    String? footerText,
    double? pageWidth,
    double? pageHeight,
    String? pageImageDataUrl,
    List<PdfTextItem>? textItems,
    List<PdfRedactionBox>? redactionBoxes,
    List<String>? externalUrls,
    required List<PdfPageSection> sections,
  }) = _PdfPageContent;

  factory PdfPageContent.fromJson(Map<String, dynamic> json) =>
      _$PdfPageContentFromJson(json);
}

/// Web `PdfSecurityReport`.
@freezed
abstract class PdfSecurityReport with _$PdfSecurityReport {
  const factory PdfSecurityReport({
    required RiskLevel riskLevel,
    required PdfOpenMode openMode,
    required String sha256,
    required List<String> findings,
    required List<String> removedItems,
    required bool hasDigitalSignature,
    required bool isEncrypted,
    required List<String> externalUrls,
  }) = _PdfSecurityReport;

  factory PdfSecurityReport.fromJson(Map<String, dynamic> json) =>
      _$PdfSecurityReportFromJson(json);
}

/// Web `PdfData` — the full PDF document state.
@freezed
abstract class PdfData with _$PdfData {
  const factory PdfData({
    required int totalPages,
    required int currentPage,
    required bool signed,
    required bool needsCounterSign,
    String? counterSignerAssigned,
    required List<PdfPageContent> pages,
    @Default([]) List<PdfAnnotationNote> notes,
    @Default([]) List<PdfStroke> strokes,
    @Default([]) List<PdfTextBox> textBoxes,
    @Default([]) List<PdfStamp> stamps,
    List<PdfShapeOverlay>? shapes,
    List<PdfImageOverlay>? images,
    List<PdfLinkAnnotation>? links,
    @Default([]) List<PdfSignaturePlacement> signatures,
    /// key: "page-sectionIdx" -> highlight colors
    @Default({}) Map<String, List<String>> highlights,
    int? pendingRedactions,
    bool? redactionsApplied,
    bool? hasBeenScanned,
    PdfSecurityReport? securityReport,
  }) = _PdfData;

  factory PdfData.fromJson(Map<String, dynamic> json) =>
      _$PdfDataFromJson(json);
}
