// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WordComment _$WordCommentFromJson(Map<String, dynamic> json) => _WordComment(
  id: json['id'] as String,
  author: json['author'] as String,
  timestamp: json['timestamp'] as String,
  text: json['text'] as String,
  resolved: json['resolved'] as bool,
);

Map<String, dynamic> _$WordCommentToJson(_WordComment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author,
      'timestamp': instance.timestamp,
      'text': instance.text,
      'resolved': instance.resolved,
    };

_WordSection _$WordSectionFromJson(Map<String, dynamic> json) => _WordSection(
  id: json['id'] as String,
  heading: json['heading'] as String,
  body: json['body'] as String,
);

Map<String, dynamic> _$WordSectionToJson(_WordSection instance) =>
    <String, dynamic>{
      'id': instance.id,
      'heading': instance.heading,
      'body': instance.body,
    };

_WordImageAttachment _$WordImageAttachmentFromJson(Map<String, dynamic> json) =>
    _WordImageAttachment(
      id: json['id'] as String,
      sectionId: json['sectionId'] as String,
      dataUrl: json['dataUrl'] as String,
      caption: json['caption'] as String?,
      widthPct: (json['widthPct'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$WordImageAttachmentToJson(
  _WordImageAttachment instance,
) => <String, dynamic>{
  'id': instance.id,
  'sectionId': instance.sectionId,
  'dataUrl': instance.dataUrl,
  'caption': instance.caption,
  'widthPct': instance.widthPct,
};

_WordData _$WordDataFromJson(Map<String, dynamic> json) => _WordData(
  title: json['title'] as String,
  subtitle: json['subtitle'] as String,
  footerText: json['footerText'] as String?,
  sourceFormat: $enumDecodeNullable(
    _$WordSourceFormatEnumMap,
    json['sourceFormat'],
  ),
  fontSize: $enumDecodeNullable(_$WordFontSizeEnumMap, json['fontSize']),
  fontFamily: $enumDecodeNullable(_$WordFontFamilyEnumMap, json['fontFamily']),
  textAlign: $enumDecodeNullable(_$WordTextAlignEnumMap, json['textAlign']),
  sections:
      (json['sections'] as List<dynamic>?)
          ?.map((e) => WordSection.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  images: (json['images'] as List<dynamic>?)
      ?.map((e) => WordImageAttachment.fromJson(e as Map<String, dynamic>))
      .toList(),
  comments:
      (json['comments'] as List<dynamic>?)
          ?.map((e) => WordComment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  wordCount: (json['wordCount'] as num?)?.toInt(),
);

Map<String, dynamic> _$WordDataToJson(_WordData instance) => <String, dynamic>{
  'title': instance.title,
  'subtitle': instance.subtitle,
  'footerText': instance.footerText,
  'sourceFormat': _$WordSourceFormatEnumMap[instance.sourceFormat],
  'fontSize': _$WordFontSizeEnumMap[instance.fontSize],
  'fontFamily': _$WordFontFamilyEnumMap[instance.fontFamily],
  'textAlign': _$WordTextAlignEnumMap[instance.textAlign],
  'sections': instance.sections.map((e) => e.toJson()).toList(),
  'images': instance.images?.map((e) => e.toJson()).toList(),
  'comments': instance.comments.map((e) => e.toJson()).toList(),
  'wordCount': instance.wordCount,
};

const _$WordSourceFormatEnumMap = {
  WordSourceFormat.docx: 'docx',
  WordSourceFormat.txt: 'txt',
  WordSourceFormat.md: 'md',
  WordSourceFormat.json: 'json',
};

const _$WordFontSizeEnumMap = {
  WordFontSize.sm: 'sm',
  WordFontSize.md: 'md',
  WordFontSize.lg: 'lg',
};

const _$WordFontFamilyEnumMap = {
  WordFontFamily.sans: 'sans',
  WordFontFamily.serif: 'serif',
  WordFontFamily.mono: 'mono',
};

const _$WordTextAlignEnumMap = {
  WordTextAlign.left: 'left',
  WordTextAlign.right: 'right',
  WordTextAlign.center: 'center',
  WordTextAlign.justify: 'justify',
};
