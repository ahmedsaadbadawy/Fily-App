import 'package:fily/core/doc/text_document_parser.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextDocumentParser', () {
    test('strips known extension for baseTitleOf', () {
      expect(TextDocumentParser.baseTitleOf('notes.md'), 'notes');
      expect(TextDocumentParser.baseTitleOf('README.markdown'), 'README');
      expect(TextDocumentParser.baseTitleOf('log.txt'), 'log');
      expect(TextDocumentParser.baseTitleOf('data.json'), 'data');
      expect(TextDocumentParser.baseTitleOf('noext'), 'noext');
    });

    test('parses markdown H1 as title and H2/H3 as sections', () {
      const md = '''
# Project Plan
Intro line

## Goals
Ship offline

### Risks
None
''';
      final result = TextDocumentParser.parsePlainOrMarkdownDocument(
        'plan.md',
        md,
        'md',
        nowSeed: 42,
      );
      expect(result.title, 'Project Plan');
      expect(result.sourceFormat, WordSourceFormat.md);
      expect(result.sections.length, 3);
      expect(result.sections[0].id, 'md-42-0');
      expect(result.sections[0].heading, 'Overview');
      expect(result.sections[0].body, 'Intro line');
      expect(result.sections[1].heading, 'Goals');
      expect(result.sections[1].body, 'Ship offline');
      expect(result.sections[2].heading, 'Risks');
      expect(result.sections[2].body, 'None');
    });

    test('splits plain text on blank lines and caps at maxSections', () {
      final paragraphs = List.generate(70, (i) => 'Para $i').join('\n\n');
      final result = TextDocumentParser.parsePlainOrMarkdownDocument(
        'report.txt',
        paragraphs,
        'txt',
        nowSeed: 7,
      );
      expect(result.sourceFormat, WordSourceFormat.txt);
      expect(result.sections.length, TextDocumentParser.maxSections);
      expect(result.sections.first.heading, 'report');
      expect(result.sections.last.heading, 'Section 60');
    });

    test('returns single section for empty input', () {
      final result = TextDocumentParser.parsePlainOrMarkdownDocument(
        'empty.json',
        '   ',
        'json',
        nowSeed: 99,
      );
      expect(result.sourceFormat, WordSourceFormat.json);
      expect(result.sections.length, 1);
      expect(result.sections.first.id, 'txt-99-0');
      expect(result.sections.first.heading, 'empty');
    });
  });
}
