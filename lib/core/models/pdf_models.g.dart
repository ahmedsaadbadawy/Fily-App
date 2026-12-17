// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PdfPoint _$PdfPointFromJson(Map<String, dynamic> json) => _PdfPoint(
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
);

Map<String, dynamic> _$PdfPointToJson(_PdfPoint instance) => <String, dynamic>{
  'x': instance.x,
  'y': instance.y,
};

_PdfAnnotationNote _$PdfAnnotationNoteFromJson(Map<String, dynamic> json) =>
    _PdfAnnotationNote(
      id: json['id'] as String,
      page: (json['page'] as num).toInt(),
      author: json['author'] as String,
      timestamp: json['timestamp'] as String,
      text: json['text'] as String,
      color: $enumDecode(_$NoteColorEnumMap, json['color']),
    );

Map<String, dynamic> _$PdfAnnotationNoteToJson(_PdfAnnotationNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'page': instance.page,
      'author': instance.author,
      'timestamp': instance.timestamp,
      'text': instance.text,
      'color': _$NoteColorEnumMap[instance.color]!,
    };

const _$NoteColorEnumMap = {
  NoteColor.amber: 'amber',
  NoteColor.emerald: 'emerald',
  NoteColor.blue: 'blue',
  NoteColor.red: 'red',
};

_PdfStroke _$PdfStrokeFromJson(Map<String, dynamic> json) => _PdfStroke(
  id: json['id'] as String,
  page: (json['page'] as num).toInt(),
  color: json['color'] as String,
  strokeWidth: (json['strokeWidth'] as num).toDouble(),
  points: (json['points'] as List<dynamic>)
      .map((e) => PdfPoint.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PdfStrokeToJson(_PdfStroke instance) =>
    <String, dynamic>{
      'id': instance.id,
      'page': instance.page,
      'color': instance.color,
      'strokeWidth': instance.strokeWidth,
      'points': instance.points.map((e) => e.toJson()).toList(),
    };

_PdfTextBox _$PdfTextBoxFromJson(Map<String, dynamic> json) => _PdfTextBox(
  id: json['id'] as String,
  page: (json['page'] as num).toInt(),
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
  text: json['text'] as String,
  color: json['color'] as String,
  scale: (json['scale'] as num?)?.toDouble(),
  widthPct: (json['widthPct'] as num?)?.toDouble(),
  rotationDeg: (json['rotationDeg'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PdfTextBoxToJson(_PdfTextBox instance) =>
    <String, dynamic>{
      'id': instance.id,
      'page': instance.page,
      'x': instance.x,
      'y': instance.y,
      'text': instance.text,
      'color': instance.color,
      'scale': instance.scale,
      'widthPct': instance.widthPct,
      'rotationDeg': instance.rotationDeg,
    };

_PdfStamp _$PdfStampFromJson(Map<String, dynamic> json) => _PdfStamp(
  id: json['id'] as String,
  page: (json['page'] as num).toInt(),
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
  label: json['label'] as String,
  color: json['color'] as String?,
  scale: (json['scale'] as num?)?.toDouble(),
  rotationDeg: (json['rotationDeg'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PdfStampToJson(_PdfStamp instance) => <String, dynamic>{
  'id': instance.id,
  'page': instance.page,
  'x': instance.x,
  'y': instance.y,
  'label': instance.label,
  'color': instance.color,
  'scale': instance.scale,
  'rotationDeg': instance.rotationDeg,
};

_PdfShapeOverlay _$PdfShapeOverlayFromJson(Map<String, dynamic> json) =>
    _PdfShapeOverlay(
      id: json['id'] as String,
      page: (json['page'] as num).toInt(),
      kind: $enumDecode(_$PdfShapeKindEnumMap, json['kind']),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      widthPct: (json['widthPct'] as num).toDouble(),
      heightPct: (json['heightPct'] as num).toDouble(),
      color: json['color'] as String,
      fillColor: json['fillColor'] as String?,
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble(),
      rotationDeg: (json['rotationDeg'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PdfShapeOverlayToJson(_PdfShapeOverlay instance) =>
    <String, dynamic>{
      'id': instance.id,
      'page': instance.page,
      'kind': _$PdfShapeKindEnumMap[instance.kind]!,
      'x': instance.x,
      'y': instance.y,
      'widthPct': instance.widthPct,
      'heightPct': instance.heightPct,
      'color': instance.color,
      'fillColor': instance.fillColor,
      'strokeWidth': instance.strokeWidth,
      'rotationDeg': instance.rotationDeg,
    };

const _$PdfShapeKindEnumMap = {
  PdfShapeKind.rect: 'rect',
  PdfShapeKind.circle: 'circle',
  PdfShapeKind.arrow: 'arrow',
  PdfShapeKind.line: 'line',
  PdfShapeKind.check: 'check',
  PdfShapeKind.highlightBox: 'highlight-box',
};

_PdfImageOverlay _$PdfImageOverlayFromJson(Map<String, dynamic> json) =>
    _PdfImageOverlay(
      id: json['id'] as String,
      page: (json['page'] as num).toInt(),
      dataUrl: json['dataUrl'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      widthPct: (json['widthPct'] as num).toDouble(),
      scale: (json['scale'] as num?)?.toDouble(),
      rotationDeg: (json['rotationDeg'] as num?)?.toDouble(),
      alt: json['alt'] as String?,
    );

Map<String, dynamic> _$PdfImageOverlayToJson(_PdfImageOverlay instance) =>
    <String, dynamic>{
      'id': instance.id,
      'page': instance.page,
      'dataUrl': instance.dataUrl,
      'x': instance.x,
      'y': instance.y,
      'widthPct': instance.widthPct,
      'scale': instance.scale,
      'rotationDeg': instance.rotationDeg,
      'alt': instance.alt,
    };

_PdfLinkAnnotation _$PdfLinkAnnotationFromJson(Map<String, dynamic> json) =>
    _PdfLinkAnnotation(
      id: json['id'] as String,
      page: (json['page'] as num).toInt(),
      label: json['label'] as String,
      url: json['url'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );

Map<String, dynamic> _$PdfLinkAnnotationToJson(_PdfLinkAnnotation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'page': instance.page,
      'label': instance.label,
      'url': instance.url,
      'x': instance.x,
      'y': instance.y,
    };

_PdfSignaturePlacement _$PdfSignaturePlacementFromJson(
  Map<String, dynamic> json,
) => _PdfSignaturePlacement(
  id: json['id'] as String,
  signerName: json['signerName'] as String,
  role: json['role'] as String,
  signedAt: json['signedAt'] as String,
  imageDataUrl: json['imageDataUrl'] as String?,
  color: json['color'] as String?,
  valid: json['valid'] as bool,
  page: (json['page'] as num).toInt(),
  x: (json['x'] as num?)?.toDouble(),
  y: (json['y'] as num?)?.toDouble(),
  scale: (json['scale'] as num?)?.toDouble(),
  rotationDeg: (json['rotationDeg'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PdfSignaturePlacementToJson(
  _PdfSignaturePlacement instance,
) => <String, dynamic>{
  'id': instance.id,
  'signerName': instance.signerName,
  'role': instance.role,
  'signedAt': instance.signedAt,
  'imageDataUrl': instance.imageDataUrl,
  'color': instance.color,
  'valid': instance.valid,
  'page': instance.page,
  'x': instance.x,
  'y': instance.y,
  'scale': instance.scale,
  'rotationDeg': instance.rotationDeg,
};

_PdfPhraseHighlight _$PdfPhraseHighlightFromJson(Map<String, dynamic> json) =>
    _PdfPhraseHighlight(
      phrase: json['phrase'] as String,
      color: $enumDecode(_$NoteColorEnumMap, json['color']),
    );

Map<String, dynamic> _$PdfPhraseHighlightToJson(_PdfPhraseHighlight instance) =>
    <String, dynamic>{
      'phrase': instance.phrase,
      'color': _$NoteColorEnumMap[instance.color]!,
    };

_PdfPageSection _$PdfPageSectionFromJson(Map<String, dynamic> json) =>
    _PdfPageSection(
      heading: json['heading'] as String,
      body: json['body'] as String,
      highlightedPhrase: json['highlightedPhrase'] as String?,
      highlights: (json['highlights'] as List<dynamic>?)
          ?.map((e) => PdfPhraseHighlight.fromJson(e as Map<String, dynamic>))
          .toList(),
      strikethroughPhrase: json['strikethroughPhrase'] as String?,
      replacementPhrase: json['replacementPhrase'] as String?,
    );

Map<String, dynamic> _$PdfPageSectionToJson(_PdfPageSection instance) =>
    <String, dynamic>{
      'heading': instance.heading,
      'body': instance.body,
      'highlightedPhrase': instance.highlightedPhrase,
      'highlights': instance.highlights?.map((e) => e.toJson()).toList(),
      'strikethroughPhrase': instance.strikethroughPhrase,
      'replacementPhrase': instance.replacementPhrase,
    };

_PdfTextItem _$PdfTextItemFromJson(Map<String, dynamic> json) => _PdfTextItem(
  id: json['id'] as String,
  text: json['text'] as String,
  editedText: json['editedText'] as String?,
  editedFontScale: (json['editedFontScale'] as num?)?.toDouble(),
  deleted: json['deleted'] as bool? ?? false,
  redacted: json['redacted'] as bool? ?? false,
  highlightColor: $enumDecodeNullable(
    _$NoteColorEnumMap,
    json['highlightColor'],
  ),
  xPct: (json['xPct'] as num).toDouble(),
  yPct: (json['yPct'] as num).toDouble(),
  wPct: (json['wPct'] as num).toDouble(),
  hPct: (json['hPct'] as num).toDouble(),
  fontSizePx: (json['fontSizePx'] as num).toDouble(),
  dir: $enumDecode(_$TextDirEnumMap, json['dir']),
);

Map<String, dynamic> _$PdfTextItemToJson(_PdfTextItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'editedText': instance.editedText,
      'editedFontScale': instance.editedFontScale,
      'deleted': instance.deleted,
      'redacted': instance.redacted,
      'highlightColor': _$NoteColorEnumMap[instance.highlightColor],
      'xPct': instance.xPct,
      'yPct': instance.yPct,
      'wPct': instance.wPct,
      'hPct': instance.hPct,
      'fontSizePx': instance.fontSizePx,
      'dir': _$TextDirEnumMap[instance.dir]!,
    };

const _$TextDirEnumMap = {TextDir.ltr: 'ltr', TextDir.rtl: 'rtl'};

_PdfRedactionBox _$PdfRedactionBoxFromJson(Map<String, dynamic> json) =>
    _PdfRedactionBox(
      id: json['id'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      w: (json['w'] as num).toDouble(),
      h: (json['h'] as num).toDouble(),
    );

Map<String, dynamic> _$PdfRedactionBoxToJson(_PdfRedactionBox instance) =>
    <String, dynamic>{
      'id': instance.id,
      'x': instance.x,
      'y': instance.y,
      'w': instance.w,
      'h': instance.h,
    };

_PdfPageContent _$PdfPageContentFromJson(Map<String, dynamic> json) =>
    _PdfPageContent(
      pageNumber: (json['pageNumber'] as num).toInt(),
      headerLeft: json['headerLeft'] as String,
      headerRight: json['headerRight'] as String,
      footerText: json['footerText'] as String?,
      pageWidth: (json['pageWidth'] as num?)?.toDouble(),
      pageHeight: (json['pageHeight'] as num?)?.toDouble(),
      pageImageDataUrl: json['pageImageDataUrl'] as String?,
      textItems: (json['textItems'] as List<dynamic>?)
          ?.map((e) => PdfTextItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      redactionBoxes: (json['redactionBoxes'] as List<dynamic>?)
          ?.map((e) => PdfRedactionBox.fromJson(e as Map<String, dynamic>))
          .toList(),
      externalUrls: (json['externalUrls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      sections: (json['sections'] as List<dynamic>)
          .map((e) => PdfPageSection.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PdfPageContentToJson(
  _PdfPageContent instance,
) => <String, dynamic>{
  'pageNumber': instance.pageNumber,
  'headerLeft': instance.headerLeft,
  'headerRight': instance.headerRight,
  'footerText': instance.footerText,
  'pageWidth': instance.pageWidth,
  'pageHeight': instance.pageHeight,
  'pageImageDataUrl': instance.pageImageDataUrl,
  'textItems': instance.textItems?.map((e) => e.toJson()).toList(),
  'redactionBoxes': instance.redactionBoxes?.map((e) => e.toJson()).toList(),
  'externalUrls': instance.externalUrls,
  'sections': instance.sections.map((e) => e.toJson()).toList(),
};

_PdfSecurityReport _$PdfSecurityReportFromJson(Map<String, dynamic> json) =>
    _PdfSecurityReport(
      riskLevel: $enumDecode(_$RiskLevelEnumMap, json['riskLevel']),
      openMode: $enumDecode(_$PdfOpenModeEnumMap, json['openMode']),
      sha256: json['sha256'] as String,
      findings: (json['findings'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      removedItems: (json['removedItems'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      hasDigitalSignature: json['hasDigitalSignature'] as bool,
      isEncrypted: json['isEncrypted'] as bool,
      externalUrls: (json['externalUrls'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$PdfSecurityReportToJson(_PdfSecurityReport instance) =>
    <String, dynamic>{
      'riskLevel': _$RiskLevelEnumMap[instance.riskLevel]!,
      'openMode': _$PdfOpenModeEnumMap[instance.openMode]!,
      'sha256': instance.sha256,
      'findings': instance.findings,
      'removedItems': instance.removedItems,
      'hasDigitalSignature': instance.hasDigitalSignature,
      'isEncrypted': instance.isEncrypted,
      'externalUrls': instance.externalUrls,
    };

const _$RiskLevelEnumMap = {
  RiskLevel.low: 'low',
  RiskLevel.medium: 'medium',
  RiskLevel.high: 'high',
};

const _$PdfOpenModeEnumMap = {
  PdfOpenMode.asIs: 'as-is',
  PdfOpenMode.safeCopy: 'safe-copy',
  PdfOpenMode.rasterized: 'rasterized',
};

_PdfData _$PdfDataFromJson(Map<String, dynamic> json) => _PdfData(
  totalPages: (json['totalPages'] as num).toInt(),
  currentPage: (json['currentPage'] as num).toInt(),
  signed: json['signed'] as bool,
  needsCounterSign: json['needsCounterSign'] as bool,
  counterSignerAssigned: json['counterSignerAssigned'] as String?,
  pages: (json['pages'] as List<dynamic>)
      .map((e) => PdfPageContent.fromJson(e as Map<String, dynamic>))
      .toList(),
  notes:
      (json['notes'] as List<dynamic>?)
          ?.map((e) => PdfAnnotationNote.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  strokes:
      (json['strokes'] as List<dynamic>?)
          ?.map((e) => PdfStroke.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  textBoxes:
      (json['textBoxes'] as List<dynamic>?)
          ?.map((e) => PdfTextBox.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  stamps:
      (json['stamps'] as List<dynamic>?)
          ?.map((e) => PdfStamp.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  shapes: (json['shapes'] as List<dynamic>?)
      ?.map((e) => PdfShapeOverlay.fromJson(e as Map<String, dynamic>))
      .toList(),
  images: (json['images'] as List<dynamic>?)
      ?.map((e) => PdfImageOverlay.fromJson(e as Map<String, dynamic>))
      .toList(),
  links: (json['links'] as List<dynamic>?)
      ?.map((e) => PdfLinkAnnotation.fromJson(e as Map<String, dynamic>))
      .toList(),
  signatures:
      (json['signatures'] as List<dynamic>?)
          ?.map(
            (e) => PdfSignaturePlacement.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  highlights:
      (json['highlights'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ) ??
      const {},
  pendingRedactions: (json['pendingRedactions'] as num?)?.toInt(),
  redactionsApplied: json['redactionsApplied'] as bool?,
  hasBeenScanned: json['hasBeenScanned'] as bool?,
  securityReport: json['securityReport'] == null
      ? null
      : PdfSecurityReport.fromJson(
          json['securityReport'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$PdfDataToJson(_PdfData instance) => <String, dynamic>{
  'totalPages': instance.totalPages,
  'currentPage': instance.currentPage,
  'signed': instance.signed,
  'needsCounterSign': instance.needsCounterSign,
  'counterSignerAssigned': instance.counterSignerAssigned,
  'pages': instance.pages.map((e) => e.toJson()).toList(),
  'notes': instance.notes.map((e) => e.toJson()).toList(),
  'strokes': instance.strokes.map((e) => e.toJson()).toList(),
  'textBoxes': instance.textBoxes.map((e) => e.toJson()).toList(),
  'stamps': instance.stamps.map((e) => e.toJson()).toList(),
  'shapes': instance.shapes?.map((e) => e.toJson()).toList(),
  'images': instance.images?.map((e) => e.toJson()).toList(),
  'links': instance.links?.map((e) => e.toJson()).toList(),
  'signatures': instance.signatures.map((e) => e.toJson()).toList(),
  'highlights': instance.highlights,
  'pendingRedactions': instance.pendingRedactions,
  'redactionsApplied': instance.redactionsApplied,
  'hasBeenScanned': instance.hasBeenScanned,
  'securityReport': instance.securityReport?.toJson(),
};
