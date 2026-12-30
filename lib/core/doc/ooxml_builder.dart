import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/ppt_models.dart';
import '../models/word_models.dart';

/// Pure-Dart OOXML builders and parsers.
///
/// Faithful port of `Fily-web/src/utils/ooxmlBuilder.ts` (CRC-32 + store-mode
/// ZIP + Word `.docx` + PowerPoint `.pptx`). The DOCX reader is a small
/// regex-based OOXML paragraph parser so it needs no extra XML dependency.

class ZipEntryInput {
  const ZipEntryInput({required this.name, required this.data});

  final String name;
  final Uint8List data;
}

final List<int> _crc32Table = () {
  final table = List<int>.filled(256, 0);
  for (var i = 0; i < 256; i++) {
    var c = i;
    for (var j = 0; j < 8; j++) {
      c = (c & 1) != 0 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    }
    table[i] = c >>> 0;
  }
  return table;
}();

/// Standard IEEE 802.3 CRC-32 (same table/polynomial as the web builder).
int computeCrc32(List<int> bytes) {
  var crc = 0xffffffff;
  for (final byte in bytes) {
    crc = _crc32Table[(crc ^ byte) & 0xff] ^ (crc >>> 8);
  }
  return (crc ^ 0xffffffff) >>> 0;
}

Uint8List utf8Bytes(String str) => Uint8List.fromList(utf8.encode(str));

/// Pure deterministic store-mode ZIP builder (PKZIP 2.0, compression method 0).
/// Produces standard `.zip`/`.docx`/`.pptx`/`.xlsx` containers.
Uint8List buildZipArchive(List<ZipEntryInput> entries, {DateTime? timestamp}) {
  final localParts = <Uint8List>[];
  final centralParts = <Uint8List>[];
  var offset = 0;

  final now = timestamp ?? DateTime.now();
  final dosTime = ((now.hour & 0x1f) << 11) |
      ((now.minute & 0x3f) << 5) |
      (((now.second >> 1) & 0x1f));
  final dosDate = (((_maxInt(1980, now.year) - 1980) & 0x7f) << 9) |
      (((now.month & 0x0f) << 5)) |
      (now.day & 0x1f);

  for (final entry in entries) {
    final cleanName = entry.name.replaceFirst(RegExp(r'^/+'), '');
    final nameBytes = utf8Bytes(cleanName);
    final data = entry.data;
    final crc = computeCrc32(data);

    // Local file header (30 bytes + name)
    final localHeader = Uint8List(30 + nameBytes.length);
    final lv = ByteData.sublistView(localHeader);
    lv.setUint32(0, 0x04034b50, Endian.little);
    lv.setUint16(4, 20, Endian.little);
    lv.setUint16(6, 0x0800, Endian.little); // UTF-8 names
    lv.setUint16(8, 0, Endian.little); // store
    lv.setUint16(10, dosTime, Endian.little);
    lv.setUint16(12, dosDate, Endian.little);
    lv.setUint32(14, crc, Endian.little);
    lv.setUint32(18, data.length, Endian.little);
    lv.setUint32(22, data.length, Endian.little);
    lv.setUint16(26, nameBytes.length, Endian.little);
    lv.setUint16(28, 0, Endian.little);
    localHeader.setRange(30, 30 + nameBytes.length, nameBytes);

    localParts.add(localHeader);
    localParts.add(data);

    // Central directory header (46 bytes + name)
    final centralHeader = Uint8List(46 + nameBytes.length);
    final cv = ByteData.sublistView(centralHeader);
    cv.setUint32(0, 0x02014b50, Endian.little);
    cv.setUint16(4, 20, Endian.little);
    cv.setUint16(6, 20, Endian.little);
    cv.setUint16(8, 0x0800, Endian.little);
    cv.setUint16(10, 0, Endian.little);
    cv.setUint16(12, dosTime, Endian.little);
    cv.setUint16(14, dosDate, Endian.little);
    cv.setUint32(16, crc, Endian.little);
    cv.setUint32(20, data.length, Endian.little);
    cv.setUint32(24, data.length, Endian.little);
    cv.setUint16(28, nameBytes.length, Endian.little);
    cv.setUint16(30, 0, Endian.little);
    cv.setUint16(32, 0, Endian.little);
    cv.setUint16(34, 0, Endian.little);
    cv.setUint16(36, 0, Endian.little);
    cv.setUint32(38, 0, Endian.little);
    cv.setUint32(42, offset, Endian.little);
    centralHeader.setRange(46, 46 + nameBytes.length, nameBytes);

    centralParts.add(centralHeader);
    offset += localHeader.length + data.length;
  }

  final centralSize =
      centralParts.fold<int>(0, (acc, part) => acc + part.length);

  // End of central directory record (22 bytes)
  final eocd = Uint8List(22);
  final ev = ByteData.sublistView(eocd);
  ev.setUint32(0, 0x06054b50, Endian.little);
  ev.setUint16(4, 0, Endian.little);
  ev.setUint16(6, 0, Endian.little);
  ev.setUint16(8, entries.length, Endian.little);
  ev.setUint16(10, entries.length, Endian.little);
  ev.setUint32(12, centralSize, Endian.little);
  ev.setUint32(16, offset, Endian.little);
  ev.setUint16(20, 0, Endian.little);

  final totalSize = offset + centralSize + eocd.length;
  final archive = Uint8List(totalSize);
  var cursor = 0;
  for (final part in localParts) {
    archive.setRange(cursor, cursor + part.length, part);
    cursor += part.length;
  }
  for (final part in centralParts) {
    archive.setRange(cursor, cursor + part.length, part);
    cursor += part.length;
  }
  archive.setRange(cursor, cursor + eocd.length, eocd);
  return archive;
}

int _maxInt(int a, int b) => a > b ? a : b;

String escapeXml(String text) {
  return text
      .replaceAll(RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F]'), '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

String decodeXmlEntities(String text) {
  return text
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
}

final RegExp _arabicTextPattern =
    RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]');

bool hasArabicText(String text) => _arabicTextPattern.hasMatch(text);

/* ------------------------------ DOCX ------------------------------ */

String _docxParagraphXml(
  String text, {
  String? styleId,
  bool bold = false,
  String? colorHex,
  int? sizeHalfPt,
  int? spaceAfterTwips,
}) {
  final rtl = hasArabicText(text);
  final styleTag =
      styleId != null && styleId != 'Normal' ? '<w:pStyle w:val="$styleId"/>' : '';
  final bidiTag = rtl ? '<w:bidi/>' : '';
  final spacingTag = spaceAfterTwips != null
      ? '<w:spacing w:after="$spaceAfterTwips"/>'
      : '<w:spacing w:after="140" w:line="276" w:lineRule="auto"/>';

  final rPrParts = <String>[];
  if (bold) rPrParts.add('<w:b/>');
  if (colorHex != null) rPrParts.add('<w:color w:val="$colorHex"/>');
  if (sizeHalfPt != null) {
    rPrParts.add('<w:sz w:val="$sizeHalfPt"/><w:szCs w:val="$sizeHalfPt"/>');
  }
  if (rtl) rPrParts.add('<w:rtl/>');
  final rPrXml = rPrParts.isNotEmpty ? '<w:rPr>${rPrParts.join()}</w:rPr>' : '';

  return '<w:p><w:pPr>$styleTag$bidiTag$spacingTag</w:pPr>'
      '<w:r>$rPrXml<w:t xml:space="preserve">${escapeXml(text)}</w:t></w:r></w:p>';
}

class DocxBuildInput {
  const DocxBuildInput({
    required this.title,
    this.subtitle,
    this.footerText,
    required this.sections,
  });

  final String title;
  final String? subtitle;
  final String? footerText;
  final List<WordSection> sections;
}

Uint8List buildDocxBinary(DocxBuildInput input, {DateTime? timestamp}) {
  final bodyParagraphs = <String>[];

  if (input.title.trim().isNotEmpty) {
    bodyParagraphs.add(_docxParagraphXml(
      input.title.trim(),
      styleId: 'Title',
      bold: true,
      colorHex: '0F172A',
      sizeHalfPt: 44,
      spaceAfterTwips: 120,
    ));
  }

  final subtitle = input.subtitle?.trim() ?? '';
  if (subtitle.isNotEmpty) {
    bodyParagraphs.add(_docxParagraphXml(
      subtitle,
      styleId: 'Subtitle',
      colorHex: '475569',
      sizeHalfPt: 22,
      spaceAfterTwips: 240,
    ));
  }

  for (final sec in input.sections) {
    if (sec.heading.trim().isNotEmpty) {
      bodyParagraphs.add(_docxParagraphXml(
        sec.heading.trim(),
        styleId: 'Heading1',
        bold: true,
        colorHex: '1D4ED8',
        sizeHalfPt: 30,
        spaceAfterTwips: 120,
      ));
    }
    final paragraphs = sec.body.split(RegExp(r'\n{2,}|\r\n\r\n'));
    for (final para in paragraphs) {
      final lines = para.split('\n');
      for (final rawLine in lines) {
        final line = rawLine.trimRight();
        if (line.trim().isEmpty) continue;
        bodyParagraphs.add(_docxParagraphXml(
          line,
          styleId: 'Normal',
          colorHex: '1E293B',
          sizeHalfPt: 22,
          spaceAfterTwips: 120,
        ));
      }
    }
  }

  final footer = input.footerText?.trim() ?? '';
  if (footer.isNotEmpty) {
    bodyParagraphs.add(_docxParagraphXml(
      footer,
      styleId: 'Footer',
      colorHex: '64748B',
      sizeHalfPt: 18,
      spaceAfterTwips: 80,
    ));
  }

  final documentXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>
    ${bodyParagraphs.join('\n    ')}
    <w:sectPr>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440"/>
    </w:sectPr>
  </w:body>
</w:document>''';

  final stylesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:style w:type="paragraph" w:default="1" w:styleId="Normal">
    <w:name w:val="Normal"/>
    <w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Arial"/><w:sz w:val="22"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Title">
    <w:name w:val="Title"/>
    <w:basedOn w:val="Normal"/>
    <w:rPr><w:b/><w:sz w:val="44"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Subtitle">
    <w:name w:val="Subtitle"/>
    <w:basedOn w:val="Normal"/>
    <w:rPr><w:color w:val="475569"/><w:sz w:val="22"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading1">
    <w:name w:val="heading 1"/>
    <w:basedOn w:val="Normal"/>
    <w:pPr><w:keepNext/></w:pPr>
    <w:rPr><w:b/><w:color w:val="1D4ED8"/><w:sz w:val="30"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Footer">
    <w:name w:val="Footer"/>
    <w:basedOn w:val="Normal"/>
    <w:rPr><w:color w:val="64748B"/><w:sz w:val="18"/></w:rPr>
  </w:style>
</w:styles>''';

  final contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
</Types>''';

  final rootRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''';

  final docRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';

  return buildZipArchive([
    ZipEntryInput(
        name: '[Content_Types].xml', data: utf8Bytes(contentTypesXml)),
    ZipEntryInput(name: '_rels/.rels', data: utf8Bytes(rootRelsXml)),
    ZipEntryInput(
        name: 'word/_rels/document.xml.rels',
        data: utf8Bytes(docRelsXml)),
    ZipEntryInput(name: 'word/styles.xml', data: utf8Bytes(stylesXml)),
    ZipEntryInput(name: 'word/document.xml', data: utf8Bytes(documentXml)),
  ], timestamp: timestamp);
}

/* ------------------------------ DOCX reader ------------------------------ */

class DocxContent {
  const DocxContent({
    required this.title,
    required this.subtitle,
    this.footerText,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final String? footerText;
  final List<WordSection> sections;
}

/// Maps a ZIP entry name to its decoded UTF-8 text, or null when absent.
String? _zipEntryText(List<int> bytes, String name) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    return null;
  }
  for (final file in archive.files) {
    if (file.name == name) {
      return utf8.decode(file.content, allowMalformed: true);
    }
  }
  return null;
}

final RegExp _paragraphPattern =
    RegExp(r'<w:p(?:\s[^>]*)?>([\s\S]*?)</w:p>', caseSensitive: false);
final RegExp _stylePattern =
    RegExp(r'<w:pStyle\s+w:val="([^"]+)"', caseSensitive: false);
final RegExp _textRunPattern =
    RegExp(r'<w:t(?:\s[^>]*)?>([\s\S]*?)</w:t>', caseSensitive: false);
final RegExp _breakPattern =
    RegExp(r'<w:(?:br|cr)\b[^>]*/?>', caseSensitive: false);

String _paragraphText(String paragraphXml) {
  final buffer = StringBuffer();
  var lastEnd = 0;
  final matches = <RegExpMatch>[
    ..._textRunPattern.allMatches(paragraphXml),
  ];
  for (final m in matches) {
    final br = _breakPattern
        .allMatches(paragraphXml.substring(lastEnd, m.start))
        .isNotEmpty;
    if (br && buffer.isNotEmpty) buffer.write('\n');
    buffer.write(decodeXmlEntities(m.group(1) ?? ''));
    lastEnd = m.end;
  }
  return buffer.toString();
}

/// Parses a `.docx` archive back into structured Word content.
///
/// Section headings are `<w:pStyle w:val="Heading1"/>`; paragraphs until the
/// next heading become the body lines of that section. Subtitle/Title/Footer
/// styles are recognized when those styles are present.
DocxContent parseDocxBinary(List<int> bytes) {
  final xml = _zipEntryText(bytes, 'word/document.xml');
  if (xml == null) {
    return const DocxContent(title: '', subtitle: '', sections: []);
  }

  var title = '';
  var subtitle = '';
  String? footerText;
  final sections = <WordSection>[];
  String? currentHeading;
  final currentBody = <String>[];
  var sectionCounter = 0;

  void flushSection() {
    if (currentHeading == null && currentBody.isEmpty) return;
    sectionCounter += 1;
    sections.add(WordSection(
      id: 'sec-$sectionCounter',
      heading: currentHeading ?? '',
      body: currentBody.join('\n'),
    ));
    currentHeading = null;
    currentBody.clear();
  }

  for (final m in _paragraphPattern.allMatches(xml)) {
    final paragraph = m.group(1) ?? '';
    final style = _stylePattern.firstMatch(paragraph)?.group(1) ?? 'Normal';
    final text = _paragraphText(paragraph);
    if (text.trim().isEmpty) continue;

    switch (style.toLowerCase()) {
      case 'title':
        if (title.isEmpty) title = text.trim();
        break;
      case 'subtitle':
        if (subtitle.isEmpty) subtitle = text.trim();
        break;
      case 'heading1':
      case 'heading2':
      case 'heading3':
        flushSection();
        currentHeading = text.trim();
        break;
      case 'footer':
        flushSection();
        footerText = text.trim();
        break;
      default:
        currentBody.add(text);
        break;
    }
  }
  flushSection();

  return DocxContent(
    title: title,
    subtitle: subtitle,
    footerText: footerText,
    sections: sections,
  );
}

/* ------------------------------ PPTX ------------------------------ */

class PptxBuildInput {
  const PptxBuildInput({required this.title, required this.slides});

  final String title;
  final List<PresentationSlide> slides;
}

const Map<String, List<String>> _slideThemeColors = {
  'indigo': ['1E1B4B', '818CF8'],
  'slate': ['0F172A', '38BDF8'],
  'crimson': ['450A0A', 'FB7185'],
  'emerald': ['064E3B', '34D399'],
};

String _pptParagraphXml(
  String text,
  int sizeHundredPt,
  String colorHex, {
  bool bold = false,
}) {
  final rtl = hasArabicText(text);
  final pPrAttrs = rtl ? ' rtl="1" algn="r"' : ' algn="l"';
  final lang = rtl ? 'ar-SA' : 'en-US';
  final b = bold ? ' b="1"' : '';
  return '<a:p><a:pPr$pPrAttrs><a:spcAft><a:spcPts val="600"/></a:spcAft></a:pPr>'
      '<a:r><a:rPr lang="$lang" sz="$sizeHundredPt"$b>'
      '<a:solidFill><a:srgbClr val="$colorHex"/></a:solidFill></a:rPr>'
      '<a:t>${escapeXml(text)}</a:t></a:r></a:p>';
}

Uint8List buildPptxBinary(PptxBuildInput input, {DateTime? timestamp}) {
  final slides = input.slides;
  final entries = <ZipEntryInput>[];

  final slideContentTypes = <String>[];
  final presRels = <String>[
    '<Relationship Id="rIdMaster" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="slideMasters/slideMaster1.xml"/>',
  ];
  final sldIdList = <String>[];

  for (var idx = 0; idx < slides.length; idx++) {
    final slide = slides[idx];
    final num = idx + 1;
    final rId = 'rIdSlide$num';
    final theme = _slideThemeColors[slide.themeVariant.name] ??
        _slideThemeColors['slate']!;
    final bg = theme[0];
    final accent = theme[1];

    final bodyParagraphs = <String>[];
    if (slide.subtitle != null && slide.subtitle!.isNotEmpty) {
      bodyParagraphs.add(_pptParagraphXml(slide.subtitle!, 2000, 'CBD5E1'));
    }
    for (final b in slide.bullets ?? const <String>[]) {
      bodyParagraphs.add(_pptParagraphXml('• $b', 1800, 'F8FAFC'));
    }
    for (final b in slide.secondaryBullets ?? const <String>[]) {
      bodyParagraphs.add(_pptParagraphXml('• $b', 1700, 'E2E8F0'));
    }
    for (final metric in slide.metrics ?? const <SlideMetric>[]) {
      bodyParagraphs.add(_pptParagraphXml(
        '${metric.label}: ${metric.value} (${metric.delta})',
        2000,
        'F8FAFC',
        bold: true,
      ));
    }
    for (final shape in slide.shapes ?? const <SlideOverlayElement>[]) {
      final text = shape.text?.trim() ?? '';
      if (text.isNotEmpty) {
        bodyParagraphs.add(_pptParagraphXml(text, 1600, 'E2E8F0'));
      }
    }
    if (bodyParagraphs.isEmpty) {
      bodyParagraphs.add(_pptParagraphXml(
        slide.footerLeft.isNotEmpty ? slide.footerLeft : 'Fily Presentation',
        1600,
        '94A3B8',
      ));
    }

    final slideXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld>
    <p:bg>
      <p:bgPr>
        <a:solidFill><a:srgbClr val="$bg"/></a:solidFill>
        <a:effectLst/>
      </p:bgPr>
    </p:bg>
    <p:spTree>
      <p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>
      <p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>
      <p:sp>
        <p:nvSpPr><p:cNvPr id="2" name="Kicker"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="685800" y="457200"/><a:ext cx="10820400" cy="400000"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/></p:spPr>
        <p:txBody><a:bodyPr wrap="square"/><a:lstStyle/>${_pptParagraphXml(
          slide.kicker.isNotEmpty ? slide.kicker : 'SLIDE $num',
          1300,
          accent,
          bold: true,
        )}</p:txBody>
      </p:sp>
      <p:sp>
        <p:nvSpPr><p:cNvPr id="3" name="Title"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="685800" y="900000"/><a:ext cx="10820400" cy="1000000"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/></p:spPr>
        <p:txBody><a:bodyPr wrap="square"/><a:lstStyle/>${_pptParagraphXml(
          slide.title.isNotEmpty ? slide.title : 'Slide $num',
          3200,
          'FFFFFF',
          bold: true,
        )}</p:txBody>
      </p:sp>
      <p:sp>
        <p:nvSpPr><p:cNvPr id="4" name="Content"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="685800" y="2050000"/><a:ext cx="10820400" cy="4000000"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/></p:spPr>
        <p:txBody><a:bodyPr wrap="square"/><a:lstStyle/>${bodyParagraphs.join()}</p:txBody>
      </p:sp>
      <p:sp>
        <p:nvSpPr><p:cNvPr id="5" name="Footer"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="685800" y="6200000"/><a:ext cx="10820400" cy="360000"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/></p:spPr>
        <p:txBody><a:bodyPr wrap="square"/><a:lstStyle/>${_pptParagraphXml(
          '${slide.footerLeft} — ${slide.footerRight}',
          1100,
          '94A3B8',
        )}</p:txBody>
      </p:sp>
    </p:spTree>
  </p:cSld>
  <p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>
</p:sld>''';

    final notes = slide.speakerNotes.trim();
    final slideRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rIdLayout" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
  ${notes.isNotEmpty ? '<Relationship Id="rIdNotes" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/notesSlide" Target="../notesSlides/notesSlide$num.xml"/>' : ''}
</Relationships>''';

    entries.add(ZipEntryInput(
        name: 'ppt/slides/slide$num.xml', data: utf8Bytes(slideXml)));
    entries.add(ZipEntryInput(
        name: 'ppt/slides/_rels/slide$num.xml.rels',
        data: utf8Bytes(slideRelsXml)));

    slideContentTypes.add(
      '<Override PartName="/ppt/slides/slide$num.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>',
    );

    if (notes.isNotEmpty) {
      final notesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:notes xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld>
    <p:spTree>
      <p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>
      <p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>
      <p:sp>
        <p:nvSpPr><p:cNvPr id="2" name="Notes"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="685800" y="685800"/><a:ext cx="7772400" cy="5486400"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>
        <p:txBody><a:bodyPr/><a:lstStyle/>${_pptParagraphXml(notes, 1400, '0F172A')}</p:txBody>
      </p:sp>
    </p:spTree>
  </p:cSld>
</p:notes>''';
      entries.add(ZipEntryInput(
          name: 'ppt/notesSlides/notesSlide$num.xml',
          data: utf8Bytes(notesXml)));
      slideContentTypes.add(
        '<Override PartName="/ppt/notesSlides/notesSlide$num.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.notesSlide+xml"/>',
      );
    }

    presRels.add(
      '<Relationship Id="$rId" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide$num.xml"/>',
    );
    sldIdList.add('<p:sldId id="${256 + idx}" r:id="$rId"/>');
  }

  final presentationXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rIdMaster"/></p:sldMasterIdLst>
  <p:sldIdLst>${sldIdList.join()}</p:sldIdLst>
  <p:sldSz cx="12192000" cy="6858000"/>
  <p:notesSz cx="6858000" cy="9144000"/>
</p:presentation>''';

  final presRelsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  ${presRels.join('\n  ')}
</Relationships>''';

  const slideLayoutXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldLayout xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" type="blank" preserve="1">
  <p:cSld name="Blank"><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr></p:spTree></p:cSld>
  <p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>
</p:sldLayout>''';

  const slideLayoutRelsXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rIdMaster" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="../slideMasters/slideMaster1.xml"/>
</Relationships>''';

  const slideMasterXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldMaster xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr></p:spTree></p:cSld>
  <p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" accent6="accent6" hlink="hlink" folHlink="folHlink"/>
  <p:sldLayoutIdLst><p:sldLayoutId id="2147483649" r:id="rIdLayout1"/></p:sldLayoutIdLst>
</p:sldMaster>''';

  const slideMasterRelsXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <Relationship Id="rIdLayout1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
  <Relationship Id="rIdTheme" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="../theme/theme1.xml"/>
</Relationships>''';

  const themeXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="FilyTheme">
  <a:themeElements>
    <a:clrScheme name="Fily"><a:dk1><a:srgbClr val="0F172A"/></a:dk1><a:lt1><a:srgbClr val="FFFFFF"/></a:lt1><a:dk2><a:srgbClr val="1E293B"/></a:dk2><a:lt2><a:srgbClr val="F8FAFC"/></a:lt2><a:accent1><a:srgbClr val="2563EB"/></a:accent1><a:accent2><a:srgbClr val="10B981"/></a:accent2><a:accent3><a:srgbClr val="F59E0B"/></a:accent3><a:accent4><a:srgbClr val="EF4444"/></a:accent4><a:accent5><a:srgbClr val="8B5CF6"/></a:accent5><a:accent6><a:srgbClr val="06B6D4"/></a:accent6><a:hlink><a:srgbClr val="2563EB"/></a:hlink><a:folHlink><a:srgbClr val="7C3AED"/></a:folHlink></a:clrScheme>
    <a:fontScheme name="Fily"><a:majorFont><a:latin typeface="Calibri"/></a:majorFont><a:minorFont><a:latin typeface="Calibri"/></a:minorFont></a:fontScheme>
    <a:fmtScheme name="Fily"><a:fillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:fillStyleLst><a:lnStyleLst><a:ln w="9525"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln></a:lnStyleLst><a:effectStyleLst><a:effectStyle><a:effectLst/></a:effectStyle></a:effectStyleLst><a:bgFillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:bgFillStyleLst></a:fmtScheme>
  </a:themeElements>
</a:theme>''';

  final contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>
  <Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>
  <Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>
  <Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>
  ${slideContentTypes.join('\n  ')}
</Types>''';

  const rootRelsXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>
</Relationships>''';

  entries.addAll([
    ZipEntryInput(
        name: '[Content_Types].xml', data: utf8Bytes(contentTypesXml)),
    ZipEntryInput(name: '_rels/.rels', data: utf8Bytes(rootRelsXml)),
    ZipEntryInput(
        name: 'ppt/presentation.xml', data: utf8Bytes(presentationXml)),
    ZipEntryInput(
        name: 'ppt/_rels/presentation.xml.rels',
        data: utf8Bytes(presRelsXml)),
    ZipEntryInput(
        name: 'ppt/slideMasters/slideMaster1.xml',
        data: utf8Bytes(slideMasterXml)),
    ZipEntryInput(
        name: 'ppt/slideMasters/_rels/slideMaster1.xml.rels',
        data: utf8Bytes(slideMasterRelsXml)),
    ZipEntryInput(
        name: 'ppt/slideLayouts/slideLayout1.xml',
        data: utf8Bytes(slideLayoutXml)),
    ZipEntryInput(
        name: 'ppt/slideLayouts/_rels/slideLayout1.xml.rels',
        data: utf8Bytes(slideLayoutRelsXml)),
    ZipEntryInput(
        name: 'ppt/theme/theme1.xml', data: utf8Bytes(themeXml)),
  ]);

  return buildZipArchive(entries, timestamp: timestamp);
}
