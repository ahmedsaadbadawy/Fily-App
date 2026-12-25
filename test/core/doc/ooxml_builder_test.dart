import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fily/core/doc/ooxml_builder.dart';
import 'package:fily/core/models/ppt_models.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _zip(List<ZipEntryInput> entries) {
  final bytes = buildZipArchive(entries);
  // A store-mode archive starts with a local file header and ends with EOCD.
  expect(bytes.sublist(0, 4), [0x50, 0x4b, 0x03, 0x04]);
  expect(bytes.sublist(bytes.length - 22, bytes.length - 18),
      [0x50, 0x4b, 0x05, 0x06]);
  return bytes;
}

void main() {
  group('CRC-32', () {
    test('standard check vector', () {
      expect(computeCrc32(utf8.encode('123456789')), 0xcbf43926);
      expect(computeCrc32(<int>[]), 0);
    });
  });

  group('ZIP builder', () {
    test('stores multiple UTF-8 entries readable by archive', () {
      final bytes = _zip([
        ZipEntryInput(name: 'a.txt', data: utf8Bytes('hello')),
        ZipEntryInput(name: '/dir/b.txt', data: utf8Bytes('مرحبا')),
      ]);
      final archive = ZipDecoder().decodeBytes(bytes);
      expect(archive.files.map((f) => f.name), ['a.txt', 'dir/b.txt']);
      expect(utf8.decode(archive.files[0].content), 'hello');
      expect(utf8.decode(archive.files[1].content), 'مرحبا');
    });
  });

  group('DOCX builder + parser', () {
    test('produces a valid ZIP with the OOXML parts', () {
      final bytes = _zip([
        ZipEntryInput(name: 'x', data: utf8Bytes('x')),
      ]);
      expect(bytes, isNotEmpty);

      final docx = buildDocxBinary(const DocxBuildInput(
        title: 'Report',
        subtitle: 'Q4',
        footerText: 'Confidential',
        sections: [
          WordSection(id: 's1', heading: 'Intro', body: 'Line one\nLine two'),
          WordSection(id: 's2', heading: 'تفاصيل', body: 'نص عربي'),
        ],
      ));
      expect(docx.sublist(0, 4), [0x50, 0x4b, 0x03, 0x04]);
      final archive = ZipDecoder().decodeBytes(docx);
      final names = archive.files.map((f) => f.name).toSet();
      for (final expected in [
        '[Content_Types].xml',
        '_rels/.rels',
        'word/_rels/document.xml.rels',
        'word/styles.xml',
        'word/document.xml',
      ]) {
        expect(names.contains(expected), isTrue, reason: expected);
      }
      final xml = utf8.decode(archive.files
          .firstWhere((f) => f.name == 'word/document.xml')
          .content);
      expect(xml, contains('<w:pStyle w:val="Title"/>'));
      expect(xml, contains('<w:pStyle w:val="Heading1"/>'));
      expect(xml, contains('<w:bidi/>'));
      expect(xml, contains('Confidential'));
    });

    test('round-trips title, subtitle, footer and sections', () {
      const sections = [
        WordSection(
          id: 's1',
          heading: 'Introduction & Scope',
          body: 'First paragraph\nSecond line <tag>',
        ),
        WordSection(
          id: 's2',
          heading: 'الملخص',
          body: 'محتوى تجريبي',
        ),
      ];
      final bytes = buildDocxBinary(const DocxBuildInput(
        title: 'My "Report"',
        subtitle: 'Sub — title',
        footerText: 'Footer',
        sections: sections,
      ));
      final parsed = parseDocxBinary(bytes);
      expect(parsed.title, 'My "Report"');
      expect(parsed.subtitle, 'Sub — title');
      expect(parsed.footerText, 'Footer');
      expect(parsed.sections.length, 2);
      expect(parsed.sections[0].heading, sections[0].heading);
      expect(parsed.sections[0].body, 'First paragraph\nSecond line <tag>');
      expect(parsed.sections[1].heading, sections[1].heading);
      expect(parsed.sections[1].body, sections[1].body);

      // Export -> import -> export -> import keeps sections equal.
      final second = buildDocxBinary(DocxBuildInput(
        title: parsed.title,
        subtitle: parsed.subtitle,
        footerText: parsed.footerText,
        sections: parsed.sections,
      ));
      final reparsed = parseDocxBinary(second);
      expect(reparsed.sections.map((s) => (s.heading, s.body)).toList(),
          parsed.sections.map((s) => (s.heading, s.body)).toList());
    });

    test('malformed input returns empty content', () {
      final parsed = parseDocxBinary(utf8.encode('not a zip'));
      expect(parsed.sections, isEmpty);
      expect(parsed.title, '');
    });
  });

  group('PPTX builder', () {
    test('writes slides and speaker notes', () {
      final slides = [
        const PresentationSlide(
          id: 'a',
          slideNumber: 1,
          kicker: 'Q1',
          title: 'Hello "World"',
          subtitle: 'Sub',
          bullets: ['One', 'Two'],
          metrics: [SlideMetric(label: 'Rev', value: '10', delta: '+1')],
          footerLeft: 'L',
          footerRight: 'R',
          speakerNotes: 'Speak slowly',
          themeVariant: SlideThemeVariant.indigo,
        ),
        const PresentationSlide(
          id: 'b',
          slideNumber: 2,
          kicker: 'Q2',
          title: 'مرحبا',
          footerLeft: 'L',
          footerRight: 'R',
          speakerNotes: '',
          themeVariant: SlideThemeVariant.emerald,
        ),
      ];
      final bytes = buildPptxBinary(
        PptxBuildInput(title: 'Deck', slides: slides),
      );
      final archive = ZipDecoder().decodeBytes(bytes);
      final names = archive.files.map((f) => f.name).toSet();
      expect(names, contains('ppt/presentation.xml'));
      expect(names, contains('ppt/slides/slide1.xml'));
      expect(names, contains('ppt/slides/slide2.xml'));
      expect(names, contains('ppt/notesSlides/notesSlide1.xml'));
      expect(names, isNot(contains('ppt/notesSlides/notesSlide2.xml')));
      final slide1 = utf8.decode(archive.files
          .firstWhere((f) => f.name == 'ppt/slides/slide1.xml')
          .content);
      expect(slide1, contains('Hello &quot;World&quot;'));
      expect(slide1, contains('1E1B4B'));
      final notes1 = utf8.decode(archive.files
          .firstWhere((f) => f.name == 'ppt/notesSlides/notesSlide1.xml')
          .content);
      expect(notes1, contains('Speak slowly'));
      final slide2 = utf8.decode(archive.files
          .firstWhere((f) => f.name == 'ppt/slides/slide2.xml')
          .content);
      expect(slide2, contains('064E3B'));
      expect(slide2, contains('rtl="1"'));
      final contentTypes = utf8.decode(archive.files
          .firstWhere((f) => f.name == '[Content_Types].xml')
          .content);
      expect(contentTypes, contains('/ppt/slides/slide2.xml'));
      expect(contentTypes, contains('/ppt/notesSlides/notesSlide1.xml'));
    });
  });
}
