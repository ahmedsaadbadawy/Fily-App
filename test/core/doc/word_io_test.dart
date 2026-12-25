import 'dart:convert';

import 'package:fily/core/doc/word_io.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const source = WordData(
    title: 'Quarterly Report',
    subtitle: 'FY26 & beyond',
    footerText: 'Confidential',
    fontSize: WordFontSize.lg,
    fontFamily: WordFontFamily.serif,
    textAlign: WordTextAlign.justify,
    sections: [
      WordSection(
        id: 's1',
        heading: 'Overview',
        body: 'First paragraph with "quotes" & <tags>.\nSecond line.',
      ),
      WordSection(
        id: 's2',
        heading: 'الملخص',
        body: 'محتوى عربي تجريبي',
      ),
    ],
    comments: [
      WordComment(
        id: 'c1',
        author: 'Reviewer',
        timestamp: '2026-01-01',
        text: 'Check numbers',
        resolved: false,
      ),
    ],
  );

  test('docx import -> export -> import keeps equal sections', () {
    final exported = WordIo.exportBytes(source, 'docx');
    expect(exported.sublist(0, 4), [0x50, 0x4b, 0x03, 0x04]);

    final first = WordIo.importBytes('Report.docx', exported);
    expect(first.title, source.title);
    expect(first.subtitle, source.subtitle);
    expect(first.footerText, source.footerText);
    expect(first.sourceFormat, WordSourceFormat.docx);
    expect(first.sections.length, 2);
    expect(first.sections[0].heading, 'Overview');
    expect(first.sections[1].heading, 'الملخص');

    final reExported = WordIo.exportBytes(first, 'docx');
    final second = WordIo.importBytes('Report.docx', reExported);
    expect(
      second.sections.map((s) => (s.heading, s.body)).toList(),
      first.sections.map((s) => (s.heading, s.body)).toList(),
    );
  });

  test('txt export/import produces sections', () {
    final exported = WordIo.exportBytes(source, 'txt');
    final text = utf8.decode(exported);
    expect(text, contains('Quarterly Report'));
    final imported = WordIo.importBytes('notes.txt', exported);
    expect(imported.title, 'notes');
    expect(imported.sourceFormat, WordSourceFormat.txt);
    expect(imported.sections, isNotEmpty);
    expect(imported.sections.first.body, contains('Quarterly Report'));
  });

  test('markdown import splits headings; markdown export keeps structure', () {
    const md = '# Doc Title\n\n## Intro\nLine one\n\n## Details\nBody';
    final imported =
        WordIo.importBytes('spec.md', utf8.encode(md));
    expect(imported.title, 'Doc Title');
    expect(imported.sourceFormat, WordSourceFormat.md);
    expect(imported.sections.map((s) => s.heading), ['Intro', 'Details']);
    expect(imported.sections[0].body, 'Line one');

    final exported = utf8.decode(WordIo.exportBytes(source, 'md'));
    expect(exported, contains('# Quarterly Report'));
    expect(exported, contains('## Overview'));
    expect(exported, contains('---\nConfidential'));
  });

  test('json export/import round-trips and rejects non-word JSON', () {
    final exported = WordIo.exportBytes(source, 'json');
    final imported = WordIo.importBytes('snapshot.json', exported);
    expect(imported.title, source.title);
    expect(imported.subtitle, source.subtitle);
    expect(imported.footerText, source.footerText);
    expect(imported.sections.length, 2);
    expect(imported.sections[0].heading, 'Overview');
    expect(imported.comments.single.text, 'Check numbers');
    expect(imported.sourceFormat, WordSourceFormat.json);

    final nested = utf8.encode(jsonEncode({'wordData': source.toJson()}));
    final fromNested = WordIo.importBytes('export.json', nested);
    expect(fromNested.sections[0].heading, 'Overview');

    final plain = WordIo.importBytes('plain.json', utf8.encode('{"a": 1}'));
    expect(plain.sourceFormat, WordSourceFormat.json);
    expect(plain.sections, isNotEmpty);
  });

  test('invalid docx falls back to a single section named after the file', () {
    final imported =
        WordIo.importBytes('Broken.docx', utf8.encode('not a zip'));
    expect(imported.title, 'Broken');
    expect(imported.sections.single.heading, 'Broken');
    expect(imported.sections.single.body, 'Document imported cleanly.');
  });
}
