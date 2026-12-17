import 'package:freezed_annotation/freezed_annotation.dart';

import 'pdf_models.dart' show PdfPoint;

part 'ppt_models.freezed.dart';
part 'ppt_models.g.dart';

/// Web `SlideLayoutKind`.
enum SlideLayoutKind {
  cover,
  bullets,
  metrics,
  split;
}

/// Web `SlideOverlayKind`.
enum SlideOverlayKind {
  callout,
  badge,
  rect,
  circle,
  arrow,
  image;
}

/// Web `themeVariant` of [PresentationSlide].
enum SlideThemeVariant {
  indigo,
  slate,
  crimson,
  emerald;
}

/// Web `SlideMetric`.
@freezed
abstract class SlideMetric with _$SlideMetric {
  const factory SlideMetric({
    required String label,
    required String value,
    required String delta,
    bool? accent,
    double? scale,
  }) = _SlideMetric;

  factory SlideMetric.fromJson(Map<String, dynamic> json) =>
      _$SlideMetricFromJson(json);
}

/// Web `SlideOverlayElement`.
@freezed
abstract class SlideOverlayElement with _$SlideOverlayElement {
  const factory SlideOverlayElement({
    required String id,
    required SlideOverlayKind kind,
    required double x,
    required double y,
    required double widthPct,
    double? heightPct,
    double? scale,
    double? rotationDeg,
    required String color,
    String? fillColor,
    String? text,
    String? imageDataUrl,
  }) = _SlideOverlayElement;

  factory SlideOverlayElement.fromJson(Map<String, dynamic> json) =>
      _$SlideOverlayElementFromJson(json);
}

/// Web `PresentationSlide`.
@freezed
abstract class PresentationSlide with _$PresentationSlide {
  const factory PresentationSlide({
    required String id,
    required int slideNumber,
    SlideLayoutKind? layout,
    required String kicker,
    required String title,
    String? subtitle,
    List<String>? bullets,
    List<String>? secondaryBullets,
    List<SlideMetric>? metrics,
    List<SlideOverlayElement>? shapes,
    required String footerLeft,
    required String footerRight,
    required String speakerNotes,
    required SlideThemeVariant themeVariant,
    double? titleScale,
    double? bodyScale,
  }) = _PresentationSlide;

  factory PresentationSlide.fromJson(Map<String, dynamic> json) =>
      _$PresentationSlideFromJson(json);
}

/// One ink stroke on a slide (web `PptData.inkStrokes[pageIdx]` entry).
@freezed
abstract class InkStroke with _$InkStroke {
  const factory InkStroke({
    required String color,
    required List<PdfPoint> points,
  }) = _InkStroke;

  factory InkStroke.fromJson(Map<String, dynamic> json) =>
      _$InkStrokeFromJson(json);
}

/// Web `PptData` — the full presentation state.
@freezed
abstract class PptData with _$PptData {
  const factory PptData({
    required String themeName,
    required String aspectRatio,
    required int currentSlide,
    @Default([]) List<PresentationSlide> slides,
    /// key: slide index (JSON numbers stringify to "0", "1", …)
    @Default({}) Map<String, List<InkStroke>> inkStrokes,
  }) = _PptData;

  factory PptData.fromJson(Map<String, dynamic> json) =>
      _$PptDataFromJson(json);
}
