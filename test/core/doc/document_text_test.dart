import 'package:fily/core/doc/document_text.dart';
import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:fily/core/models/excel_models.dart';
import 'package:fily/core/models/fily_document.dart';
import 'package:fily/core/models/ppt_models.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:flutter_test/flutter_test.dart';

FilyDocument _doc({
  DocFormat format = DocFormat.word,
  WordData? word,
  ExcelData? excel,
  PptData? ppt,
}) =>
    FilyDocument(
      id: 'd1',
      name: 'Sample.$format',
      format: format,
      sizeLabel: '1 KB',
      editedLabel: 'now',
      metaExtra: '',
      drive: DriveSource.local,
      wordData: word,
      excelData: excel,
      pptData: ppt,
    );

void main() {
  group('transformWordText', () {
    test('trim collapses spacing and blank lines', () {
      expect(transformWordText('  a   b \n\n\n\n c  \n', WordTextTransform.trim),
          'a b\n\nc');
    });

    test('bulletize converts numbered/plain lines and keeps existing bullets',
        () {
      expect(
        transformWordText('1. First\n- Second\n• Third\n\nFourth',
            WordTextTransform.bulletize),
        '• First\n- Second\n• Third\n• Fourth',
      );
    });

    test('number numbers non-empty lines', () {
      expect(
        transformWordText('• A\n2) B\nC', WordTextTransform.number),
        '1. A\n2. B\n3. C',
      );
    });

    test('normalizeArabic strips tatweel, maps digits and fixes punctuation',
        () {
      expect(
        transformWordText('مـــرحبا  ١٢٣ ؟', WordTextTransform.normalizeArabic),
        'مرحبا 123؟',
      );
      expect(
        transformWordText('سلام  عليكم', WordTextTransform.normalizeArabic),
        'سلام عليكم',
      );
    });

    test('upper/lower', () {
      expect(transformWordText('Hello World', WordTextTransform.upper),
          'HELLO WORLD');
      expect(transformWordText('Hello World', WordTextTransform.lower),
          'hello world');
    });
  });

  group('Word search/replace', () {
    const data = WordData(
      title: 'Draft',
      subtitle: '',
      sections: [
        WordSection(id: 's1', heading: 'Intro', body: 'The cat sat. CAT!'),
        WordSection(id: 's2', heading: 'Cat Facts', body: 'A cat slept.'),
      ],
      comments: [],
    );

    test('count matches case-insensitively across sections and headings', () {
      expect(countWordMatches(data, 'cat'), 4);
      expect(countWordMatches(data, 'Cat', caseSensitive: true), 1);
      expect(countWordMatches(data, ''), 0);
    });

    test('replace across sections returns count and updated data', () {
      final result = replaceInWordData(data, 'cat', 'dog');
      expect(result.count, 4);
      expect(result.data.sections[0].body, 'The dog sat. dog!');
      expect(result.data.sections[1].heading, 'dog Facts');
      expect(result.data.sections[1].body, 'A dog slept.');
    });

    test('replace respects original casing of replacement', () {
      final result = replaceInWordData(data, 'cat', 'dog');
      expect(result.data.sections[1].heading, 'dog Facts');
      expect(result.data.sections[1].body, 'A dog slept.');
    });

    test('empty query is a no-op', () {
      final result = replaceInWordData(data, '', 'x');
      expect(result.count, 0);
      expect(result.data, same(data));
    });
  });

  test('countWordDataWords counts title, subtitle, footer, headings and bodies',
      () {
    const data = WordData(
      title: 'One two',
      subtitle: 'three',
      footerText: 'four five',
      sections: [
        WordSection(id: 's1', heading: 'six', body: 'seven eight'),
      ],
    );
    expect(countWordDataWords(data), 8);
  });

  group('Excel column stats', () {
    test('computes sum/avg/min/max for numeric + formula cells', () {
      final rows = [
        ['2', 'x'],
        ['=A1*2', 'y'],
        ['6', 'z'],
        ['text', 'w'],
      ];
      final stats = computeExcelColumnStats(rows, 0);
      expect(stats.count, 3);
      expect(stats.sum, 12);
      expect(stats.avg, 4);
      expect(stats.min, 2);
      expect(stats.max, 6);
    });

    test('returns empty stats for non-numeric columns', () {
      final stats = computeExcelColumnStats([
        ['a', 'b'],
      ], 1);
      expect(stats.count, 0);
      expect(stats.sum, 0);
      expect(stats.avg, 0);
      expect(stats.min, 0);
      expect(stats.max, 0);
    });
  });

  group('Document text + statistics', () {
    test('Word markdown/plain text and stats', () {
      const word = WordData(
        title: 'My Title',
        subtitle: 'Sub',
        footerText: 'Foot',
        sections: [
          WordSection(id: 's1', heading: 'Head', body: 'hello world'),
        ],
      );
      final doc = _doc(word: word);
      final md = buildMarkdownFromDocument(doc);
      expect(md, contains('# My Title'));
      expect(md, contains('## Head'));
      expect(md, contains('hello world'));
      expect(md, contains('---\nFoot'));
      final plain = buildPlainTextFromDocument(doc);
      expect(plain, isNot(contains('##')));
      expect(plain, isNot(contains('**')));

      final stats = computeDocumentStatistics(doc);
      // words: My Title Sub Head hello world + footer separator '---' and Foot = 8
      expect(stats.words, 8);
      expect(stats.unitsLabel, 'sections');
      expect(stats.unitsCount, 1);
      expect(stats.readingMinutes, 1);
    });

    test('Excel stats + markdown with evaluated formulas', () {
      const excel = ExcelData(
        activeSheet: 'S',
        columns: ['A', 'B'],
        rows: [
          ['2', '=A1*3'],
        ],
      );
      final doc = _doc(format: DocFormat.excel, excel: excel);
      final stats = computeDocumentStatistics(doc);
      expect(stats.unitsLabel, 'rows');
      expect(stats.unitsCount, 1);
      expect(buildMarkdownFromDocument(doc), contains('| 2 | 6 |'));
    });

    test('PPT stats + markdown includes notes', () {
      const ppt = PptData(
        themeName: 'Fily',
        aspectRatio: '16:9',
        currentSlide: 0,
        slides: [
          PresentationSlide(
            id: 's1',
            slideNumber: 1,
            kicker: 'K',
            title: 'Slide title',
            bullets: ['one two'],
            footerLeft: '',
            footerRight: '',
            speakerNotes: 'three four',
            themeVariant: SlideThemeVariant.indigo,
          ),
        ],
      );
      final doc = _doc(format: DocFormat.ppt, ppt: ppt);
      final stats = computeDocumentStatistics(doc);
      expect(stats.unitsLabel, 'slides');
      expect(stats.unitsCount, 1);
      final md = buildMarkdownFromDocument(doc);
      expect(md, contains('## Slide 1: Slide title'));
      expect(md, contains('> Notes: three four'));
    });
  });
}
