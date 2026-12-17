// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ppt_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SlideMetric _$SlideMetricFromJson(Map<String, dynamic> json) => _SlideMetric(
  label: json['label'] as String,
  value: json['value'] as String,
  delta: json['delta'] as String,
  accent: json['accent'] as bool?,
  scale: (json['scale'] as num?)?.toDouble(),
);

Map<String, dynamic> _$SlideMetricToJson(_SlideMetric instance) =>
    <String, dynamic>{
      'label': instance.label,
      'value': instance.value,
      'delta': instance.delta,
      'accent': instance.accent,
      'scale': instance.scale,
    };

_SlideOverlayElement _$SlideOverlayElementFromJson(Map<String, dynamic> json) =>
    _SlideOverlayElement(
      id: json['id'] as String,
      kind: $enumDecode(_$SlideOverlayKindEnumMap, json['kind']),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      widthPct: (json['widthPct'] as num).toDouble(),
      heightPct: (json['heightPct'] as num?)?.toDouble(),
      scale: (json['scale'] as num?)?.toDouble(),
      rotationDeg: (json['rotationDeg'] as num?)?.toDouble(),
      color: json['color'] as String,
      fillColor: json['fillColor'] as String?,
      text: json['text'] as String?,
      imageDataUrl: json['imageDataUrl'] as String?,
    );

Map<String, dynamic> _$SlideOverlayElementToJson(
  _SlideOverlayElement instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': _$SlideOverlayKindEnumMap[instance.kind]!,
  'x': instance.x,
  'y': instance.y,
  'widthPct': instance.widthPct,
  'heightPct': instance.heightPct,
  'scale': instance.scale,
  'rotationDeg': instance.rotationDeg,
  'color': instance.color,
  'fillColor': instance.fillColor,
  'text': instance.text,
  'imageDataUrl': instance.imageDataUrl,
};

const _$SlideOverlayKindEnumMap = {
  SlideOverlayKind.callout: 'callout',
  SlideOverlayKind.badge: 'badge',
  SlideOverlayKind.rect: 'rect',
  SlideOverlayKind.circle: 'circle',
  SlideOverlayKind.arrow: 'arrow',
  SlideOverlayKind.image: 'image',
};

_PresentationSlide _$PresentationSlideFromJson(Map<String, dynamic> json) =>
    _PresentationSlide(
      id: json['id'] as String,
      slideNumber: (json['slideNumber'] as num).toInt(),
      layout: $enumDecodeNullable(_$SlideLayoutKindEnumMap, json['layout']),
      kicker: json['kicker'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      bullets: (json['bullets'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      secondaryBullets: (json['secondaryBullets'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      metrics: (json['metrics'] as List<dynamic>?)
          ?.map((e) => SlideMetric.fromJson(e as Map<String, dynamic>))
          .toList(),
      shapes: (json['shapes'] as List<dynamic>?)
          ?.map((e) => SlideOverlayElement.fromJson(e as Map<String, dynamic>))
          .toList(),
      footerLeft: json['footerLeft'] as String,
      footerRight: json['footerRight'] as String,
      speakerNotes: json['speakerNotes'] as String,
      themeVariant: $enumDecode(
        _$SlideThemeVariantEnumMap,
        json['themeVariant'],
      ),
      titleScale: (json['titleScale'] as num?)?.toDouble(),
      bodyScale: (json['bodyScale'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PresentationSlideToJson(_PresentationSlide instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slideNumber': instance.slideNumber,
      'layout': _$SlideLayoutKindEnumMap[instance.layout],
      'kicker': instance.kicker,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'bullets': instance.bullets,
      'secondaryBullets': instance.secondaryBullets,
      'metrics': instance.metrics?.map((e) => e.toJson()).toList(),
      'shapes': instance.shapes?.map((e) => e.toJson()).toList(),
      'footerLeft': instance.footerLeft,
      'footerRight': instance.footerRight,
      'speakerNotes': instance.speakerNotes,
      'themeVariant': _$SlideThemeVariantEnumMap[instance.themeVariant]!,
      'titleScale': instance.titleScale,
      'bodyScale': instance.bodyScale,
    };

const _$SlideLayoutKindEnumMap = {
  SlideLayoutKind.cover: 'cover',
  SlideLayoutKind.bullets: 'bullets',
  SlideLayoutKind.metrics: 'metrics',
  SlideLayoutKind.split: 'split',
};

const _$SlideThemeVariantEnumMap = {
  SlideThemeVariant.indigo: 'indigo',
  SlideThemeVariant.slate: 'slate',
  SlideThemeVariant.crimson: 'crimson',
  SlideThemeVariant.emerald: 'emerald',
};

_InkStroke _$InkStrokeFromJson(Map<String, dynamic> json) => _InkStroke(
  color: json['color'] as String,
  points: (json['points'] as List<dynamic>)
      .map((e) => PdfPoint.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$InkStrokeToJson(_InkStroke instance) =>
    <String, dynamic>{
      'color': instance.color,
      'points': instance.points.map((e) => e.toJson()).toList(),
    };

_PptData _$PptDataFromJson(Map<String, dynamic> json) => _PptData(
  themeName: json['themeName'] as String,
  aspectRatio: json['aspectRatio'] as String,
  currentSlide: (json['currentSlide'] as num).toInt(),
  slides:
      (json['slides'] as List<dynamic>?)
          ?.map((e) => PresentationSlide.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  inkStrokes:
      (json['inkStrokes'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          k,
          (e as List<dynamic>)
              .map((e) => InkStroke.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      ) ??
      const {},
);

Map<String, dynamic> _$PptDataToJson(_PptData instance) => <String, dynamic>{
  'themeName': instance.themeName,
  'aspectRatio': instance.aspectRatio,
  'currentSlide': instance.currentSlide,
  'slides': instance.slides.map((e) => e.toJson()).toList(),
  'inkStrokes': instance.inkStrokes.map(
    (k, e) => MapEntry(k, e.map((e) => e.toJson()).toList()),
  ),
};
