import 'package:freezed_annotation/freezed_annotation.dart';

part 'word_models.freezed.dart';
part 'word_models.g.dart';

/// Web `WordData.sourceFormat`.
enum WordSourceFormat {
  docx,
  txt,
  md,
  json;
}

/// Web `WordData.fontSize`.
enum WordFontSize {
  sm,
  md,
  lg;
}

/// Web `WordData.fontFamily`.
enum WordFontFamily {
  sans,
  serif,
  mono;
}

/// Web `WordData.textAlign`.
enum WordTextAlign {
  left,
  right,
  center,
  justify;
}

/// Web `WordComment`.
@freezed
abstract class WordComment with _$WordComment {
  const factory WordComment({
    required String id,
    required String author,
    required String timestamp,
    required String text,
    required bool resolved,
  }) = _WordComment;

  factory WordComment.fromJson(Map<String, dynamic> json) =>
      _$WordCommentFromJson(json);
}

/// Web `WordSection`.
@freezed
abstract class WordSection with _$WordSection {
  const factory WordSection({
    required String id,
    required String heading,
    required String body,
  }) = _WordSection;

  factory WordSection.fromJson(Map<String, dynamic> json) =>
      _$WordSectionFromJson(json);
}

/// Web `WordImageAttachment`.
@freezed
abstract class WordImageAttachment with _$WordImageAttachment {
  const factory WordImageAttachment({
    required String id,
    required String sectionId,
    required String dataUrl,
    String? caption,
    double? widthPct,
  }) = _WordImageAttachment;

  factory WordImageAttachment.fromJson(Map<String, dynamic> json) =>
      _$WordImageAttachmentFromJson(json);
}

/// Web `WordData` — the full Word document state.
@freezed
abstract class WordData with _$WordData {
  const factory WordData({
    required String title,
    required String subtitle,
    String? footerText,
    WordSourceFormat? sourceFormat,
    WordFontSize? fontSize,
    WordFontFamily? fontFamily,
    WordTextAlign? textAlign,
    @Default([]) List<WordSection> sections,
    List<WordImageAttachment>? images,
    @Default([]) List<WordComment> comments,
    int? wordCount,
  }) = _WordData;

  factory WordData.fromJson(Map<String, dynamic> json) =>
      _$WordDataFromJson(json);
}
