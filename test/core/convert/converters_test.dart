import 'dart:convert';
import 'dart:typed_data';

import 'package:fily/core/convert/converters.dart';
import 'package:fily/core/crypto/crypto_workspace.dart';
import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:fily/core/models/excel_models.dart';
import 'package:fily/core/models/fily_document.dart';
import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/models/ppt_models.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

FilyDocument _pdfFixture() {
  return const FilyDocument(
    id: 'pdf-1',
    name: 'Quarterly.pdf',
    format: DocFormat.pdf,
    sizeLabel: '120 KB',
    editedLabel: 'Just now',
    metaExtra: '2 pages',
    drive: DriveSource.local,
    pdfData: PdfData(
      totalPages: 2,
      currentPage: 1,
      signed: false,
      needsCounterSign: false,
      pages: [
        PdfPageContent(
          pageNumber: 1,
          headerLeft: 'Quarterly Report',
          headerRight: 'Q4',
          footerText: 'Confidential',
          pageWidth: 595,
          pageHeight: 842,
          sections: [
            PdfPageSection(heading: 'Summary', body: 'Revenue grew steadily.'),
          ],
          textItems: [
            PdfTextItem(
              id: 't1',
              text: 'World',
              xPct: 60,
              yPct: 20,
              wPct: 10,
              hPct: 3,
              fontSizePx: 12,
              dir: TextDir.ltr,
            ),
            PdfTextItem(
              id: 't2',
              text: 'Hello',
              xPct: 10,
              yPct: 20.4,
              wPct: 10,
              hPct: 3,
              fontSizePx: 12,
              dir: TextDir.ltr,
            ),
            PdfTextItem(
              id: 't3',
              text: 'Secret',
              redacted: true,
              xPct: 10,
              yPct: 40,
              wPct: 10,
              hPct: 3,
              fontSizePx: 12,
              dir: TextDir.ltr,
            ),
            PdfTextItem(
              id: 't4',
              text: 'Raw',
              editedText: 'Edited',
              xPct: 10,
              yPct: 60,
              wPct: 10,
              hPct: 3,
              fontSizePx: 12,
              dir: TextDir.ltr,
            ),
            PdfTextItem(
              id: 't5',
              text: 'Removed',
              deleted: true,
              xPct: 10,
              yPct: 80,
              wPct: 10,
              hPct: 3,
              fontSizePx: 12,
              dir: TextDir.ltr,
            ),
          ],
        ),
        PdfPageContent(
          pageNumber: 2,
          headerLeft: 'Quarterly Report',
          headerRight: 'Q4',
          footerText: 'Confidential',
          pageWidth: 595,
          pageHeight: 842,
          sections: [
            PdfPageSection(
              heading: 'Outlook',
              body: 'Expansion planned in EMEA and APAC.',
            ),
          ],
        ),
      ],
      notes: [
        PdfAnnotationNote(
          id: 'note-1',
          page: 1,
          author: 'Dana',
          timestamp: '2026-01-01',
          text: 'Verify figures',
          color: NoteColor.amber,
        ),
      ],
    ),
  );
}

FilyDocument _wordFixture() {
  return const FilyDocument(
    id: 'word-1',
    name: 'Proposal.docx',
    format: DocFormat.word,
    sizeLabel: '48 KB',
    editedLabel: 'Just now',
    metaExtra: '2 sections',
    drive: DriveSource.local,
    wordData: WordData(
      title: 'Project Proposal',
      subtitle: 'Prepared for review',
      footerText: 'Internal draft',
      sourceFormat: WordSourceFormat.docx,
      sections: [
        WordSection(
          id: 'w1',
          heading: 'Background',
          body: '\u2022 Problem statement\n\u2022 Market context',
        ),
        WordSection(
          id: 'w2',
          heading: 'Timeline',
          body: '\u2022 Phase 1\n\u2022 Phase 2\n\u2022 Phase 3',
        ),
      ],
    ),
  );
}

FilyDocument _excelFixture() {
  return const FilyDocument(
    id: 'excel-1',
    name: 'Budget.xlsx',
    format: DocFormat.excel,
    sizeLabel: '32 KB',
    editedLabel: 'Just now',
    metaExtra: '1 sheet',
    drive: DriveSource.local,
    excelData: ExcelData(
      activeSheet: 'Summary',
      columns: ['Item', 'Qty', 'Cost'],
      rows: [
        ['Widget', '3', '12'],
        ['Gadget', '2', '20'],
      ],
      sheets: [
        ExcelSheet(
          name: 'Summary',
          columns: ['Item', 'Qty', 'Cost'],
          rows: [
            ['Widget', '3', '12'],
            ['Gadget', '2', '20'],
          ],
        ),
        ExcelSheet(
          name: 'Notes',
          columns: ['Key', 'Value'],
          rows: [
            ['Owner', 'Finance'],
          ],
        ),
      ],
    ),
  );
}

FilyDocument _pptFixture() {
  return const FilyDocument(
    id: 'ppt-1',
    name: 'Pitch.pptx',
    format: DocFormat.ppt,
    sizeLabel: '95 KB',
    editedLabel: 'Just now',
    metaExtra: '2 slides',
    drive: DriveSource.local,
    pptData: PptData(
      themeName: 'Launch Deck',
      aspectRatio: '16:9 HD',
      currentSlide: 1,
      slides: [
        PresentationSlide(
          id: 's1',
          slideNumber: 1,
          layout: SlideLayoutKind.cover,
          kicker: 'FILY',
          title: 'Launch Plan',
          subtitle: 'Go to market',
          bullets: ['Vision', 'Strategy'],
          metrics: [SlideMetric(label: 'ARR', value: r'$1M', delta: '+20%')],
          footerLeft: 'Pitch',
          footerRight: '1 / 2',
          speakerNotes: 'Welcome everyone.',
          themeVariant: SlideThemeVariant.indigo,
        ),
        PresentationSlide(
          id: 's2',
          slideNumber: 2,
          layout: SlideLayoutKind.bullets,
          kicker: 'ROADMAP',
          title: 'Milestones',
          bullets: ['Beta', 'GA'],
          secondaryBullets: ['Docs', 'Support'],
          footerLeft: 'Pitch',
          footerRight: '2 / 2',
          speakerNotes: 'Close with next steps.',
          themeVariant: SlideThemeVariant.emerald,
        ),
      ],
    ),
  );
}

String _dataUrl(Uint8List pngBytes) =>
    'data:image/png;base64,${base64Encode(pngBytes)}';

ImageAssetInput _asset(String id, String name, int width, int height) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(200, 60, 40));
  return ImageAssetInput(
    id: id,
    name: name,
    dataUrl: _dataUrl(Uint8List.fromList(img.encodePng(image))),
    width: width,
    height: height,
  );
}

void main() {
  group('conversion matrix', () {
    test('available conversions match the Phase 4 matrix', () {
      expect(availableConversions(DocFormat.pdf), [
        ConvertTargetFormat.docx,
        ConvertTargetFormat.xlsx,
        ConvertTargetFormat.pptx,
        ConvertTargetFormat.png,
        ConvertTargetFormat.jpeg,
        ConvertTargetFormat.webp,
        ConvertTargetFormat.md,
        ConvertTargetFormat.txt,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ]);
      expect(availableConversions(DocFormat.word), [
        ConvertTargetFormat.pdf,
        ConvertTargetFormat.docx,
        ConvertTargetFormat.pptx,
        ConvertTargetFormat.md,
        ConvertTargetFormat.txt,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ]);
      expect(availableConversions(DocFormat.excel), [
        ConvertTargetFormat.pdf,
        ConvertTargetFormat.xlsx,
        ConvertTargetFormat.csv,
        ConvertTargetFormat.docx,
        ConvertTargetFormat.md,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ]);
      expect(availableConversions(DocFormat.ppt), [
        ConvertTargetFormat.pdf,
        ConvertTargetFormat.pptx,
        ConvertTargetFormat.docx,
        ConvertTargetFormat.md,
        ConvertTargetFormat.txt,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ]);
      expect(canOpenFormatInFily(ConvertTargetFormat.pdf), isTrue);
      expect(canOpenFormatInFily(ConvertTargetFormat.docx), isTrue);
      expect(canOpenFormatInFily(ConvertTargetFormat.xlsx), isTrue);
      expect(canOpenFormatInFily(ConvertTargetFormat.pptx), isTrue);
      expect(canOpenFormatInFily(ConvertTargetFormat.png), isFalse);
      expect(canOpenFormatInFily(ConvertTargetFormat.txt), isFalse);
    });

    final sources = <String, FilyDocument>{
      'pdf': _pdfFixture(),
      'word': _wordFixture(),
      'excel': _excelFixture(),
      'ppt': _pptFixture(),
    };

    for (final entry in sources.entries) {
      final sourceName = entry.key;
      final doc = entry.value;
      for (final target in availableConversions(doc.format)) {
        test('$sourceName -> ${target.name} is well-formed and hash-stable',
            () async {
          final options =
              ConversionOptions(exportedAt: DateTime.utc(2026, 1, 1));
          final first = await executeFormatConversion(
            doc,
            target,
            options: options,
          );
          final second = await executeFormatConversion(
            doc,
            target,
            options: options,
          );

          expect(first.files, isNotEmpty);
          expect(first.summary, isNotEmpty);
          expect(first.files.map((f) => f.sha256).toList(),
              second.files.map((f) => f.sha256).toList());
          expect(first.files.map((f) => f.bytes).toList(),
              second.files.map((f) => f.bytes).toList());

          for (final out in first.files) {
            expect(out.bytes, isNotEmpty);
            expect(out.sha256,
                CryptoWorkspace.computeSha256Hex(out.bytes));
            expect(out.format, target);
            expect(out.filename.toLowerCase(),
                endsWith('.${target.extension}'));
            expect(out.metaLabel, contains(target.extension.toUpperCase()));
          }

          final out = first.files.first;
          final bytes = out.bytes;
          final ext = target.extension;
          if (ext == 'pdf') {
            expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
          } else if (ext == 'docx' || ext == 'xlsx' || ext == 'pptx') {
            expect(bytes[0], 0x50);
            expect(bytes[1], 0x4b);
          } else if (ext == 'png') {
            expect(bytes.sublist(0, 8),
                [137, 80, 78, 71, 13, 10, 26, 10]);
          } else if (ext == 'jpg') {
            expect(bytes.sublist(0, 3), [0xff, 0xd8, 0xff]);
          } else if (ext == 'webp') {
            expect(latin1.decode(bytes.sublist(0, 4)), 'RIFF');
            expect(latin1.decode(bytes.sublist(8, 12)), 'WEBP');
          } else if (ext == 'json') {
            final decoded =
                jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
            expect(decoded['name'], doc.name);
            expect(decoded['format'], doc.format.name);
            expect(decoded['exportedAt'], '2026-01-01T00:00:00.000Z');
            expect(decoded['content'], isA<Map<String, dynamic>>());
          } else if (ext == 'html') {
            final html = utf8.decode(bytes);
            expect(html, contains('<!doctype html>'));
            expect(html, contains('<html'));
          } else if (ext == 'csv') {
            expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
            expect(
                utf8.decode(bytes.sublist(3)),
                'Item,Qty,Cost\r\nWidget,3,12\r\nGadget,2,20');
          } else if (ext == 'md') {
            expect(utf8.decode(bytes), contains('# '));
          } else if (ext == 'txt') {
            expect(utf8.decode(bytes), isNotEmpty);
          }
        });
      }
    }
  });

  group('PDF extraction and format specifics', () {
    test('extracts text blocks honoring deletion, redaction, and edits', () {
      final page = _pdfFixture().pdfData!.pages.first;
      final extracted = extractPdfPageTextBlocks(page);
      expect(extracted['heading'], 'Summary');
      expect(extracted['lines'],
          ['Hello World', '\u2588\u2588\u2588\u2588\u2588\u2588\u2588\u2588', 'Edited']);
    });

    test('PDF -> docs keeps converted content and page notes', () async {
      const block = '\u2588\u2588\u2588\u2588\u2588\u2588\u2588\u2588';
      final doc = _pdfFixture();
      final word =
          await executeFormatConversion(doc, ConvertTargetFormat.docx);
      expect(word.workspaceDoc, isNotNull);
      expect(word.workspaceDoc!.format, DocFormat.word);
      expect(word.workspaceDoc!.wordData!.sections.length, 2);
      expect(word.workspaceDoc!.wordData!.sections.first.body,
          contains('Hello World'));
      expect(word.workspaceDoc!.wordData!.sections.first.body,
          contains(block));
      expect(word.workspaceDoc!.wordData!.sections.first.body,
          contains('Verify figures'));

      final markdown =
          await executeFormatConversion(doc, ConvertTargetFormat.md);
      final md = utf8.decode(markdown.bytes);
      expect(md, contains('## Page 1: Summary'));
      expect(md, contains('Hello World'));
      expect(md, contains(block));
      expect(md, isNot(contains('Removed')));

      final plain = utf8.decode(
        (await executeFormatConversion(doc, ConvertTargetFormat.txt)).bytes,
      );
      expect(plain, isNot(contains('## ')));
      expect(plain, contains('Hello World'));
    });

    test('Word, Excel, PPT -> PDF produce readable page content', () async {
      for (final doc in [_wordFixture(), _excelFixture(), _pptFixture()]) {
        final result =
            await executeFormatConversion(doc, ConvertTargetFormat.pdf);
        final pdfDoc = result.workspaceDoc!;
        expect(pdfDoc.format, DocFormat.pdf);
        expect(pdfDoc.pdfData!.pages, isNotEmpty);
        expect(latin1.decode(result.bytes.sublist(0, 5)), '%PDF-');
        expect(result.filename, endsWith('.pdf'));
      }
      final wordPdf = await executeFormatConversion(
        _wordFixture(),
        ConvertTargetFormat.pdf,
      );
      expect(wordPdf.workspaceDoc!.pdfData!.pages.length, 1);
      final pageBodies =
          wordPdf.workspaceDoc!.pdfData!.pages.first.sections.map((s) => s.body);
      expect(
          pageBodies.where((b) => b.contains('Problem statement')).length, 1);
      expect(pageBodies.where((b) => b.contains('Phase 2')).length, 1);

      final skips =
          await executeFormatConversion(_pptFixture(), ConvertTargetFormat.docx);
      expect(skips.workspaceDoc!.wordData!.sections.length, 2);
      expect(skips.workspaceDoc!.wordData!.sections.first.body,
          contains('Go to market'));
      expect(skips.workspaceDoc!.wordData!.sections.first.body,
          contains('Speaker Notes: Welcome everyone.'));

      final excelWord = await executeFormatConversion(
        _excelFixture(),
        ConvertTargetFormat.docx,
      );
      expect(excelWord.workspaceDoc!.wordData!.sections.length, 2);
      expect(excelWord.workspaceDoc!.wordData!.sections.first.heading,
          'Summary');
      expect(excelWord.workspaceDoc!.wordData!.sections.first.body,
          contains('Widget | 3 | 12'));
    });

    test('PDF page rows become spreadsheet sheets', () async {
      const block = '\u2588\u2588\u2588\u2588\u2588\u2588\u2588\u2588';
      final result = await executeFormatConversion(
        _pdfFixture(),
        ConvertTargetFormat.xlsx,
      );
      final excel = result.workspaceDoc!.excelData!;
      expect(excel.sheets!.length, 2);
      expect(excel.sheets!.first.name, 'Page 1');
      expect(excel.sheets!.last.name, 'Page 2');
      final rows =
          excel.sheets!.first.rows.map((r) => r.join(' ')).join('\n');
      expect(rows, contains('Hello World'));
      expect(rows, contains(block));
    });
  });

  group('CSV safety', () {
    test('neutralizes formula injection and quotes special cells', () {
      const doc = FilyDocument(
        id: 'csv-doc',
        name: 'Export.xlsx',
        format: DocFormat.excel,
        sizeLabel: '1 KB',
        editedLabel: 'Just now',
        metaExtra: '1 sheet',
        drive: DriveSource.local,
        excelData: ExcelData(
          activeSheet: 'Sheet1',
          columns: ['=SUM(A1)', 'plain', 'with,comma', 'say "hi"'],
          rows: [
            ['+1', '-2', '@cmd', 'ok'],
            ['  +a', 'has, comma', 'line\nbreak', ''],
          ],
        ),
      );
      final csv = buildCsvStringFromExcel(doc);
      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv,
          contains("'=SUM(A1),plain,\"with,comma\",\"say \"\"hi\"\"\""));
      expect(csv, contains("'+1,'-2,'@cmd,ok\r\n"));
      expect(csv, contains("'  +a,\"has, comma\",\"line\nbreak\","));
      expect(neutralizeCsvCell('  =2+2'), "'  =2+2");
      expect(neutralizeCsvCell('normal'), 'normal');
      expect(neutralizeCsvCell('=1+1'), "'=1+1");
    });
  });

  group('images to PDF', () {
    test('page dimensions follow fit, A4, and Letter rules', () {
      expect(getPageDimensionsForImage(1000, 500, ImagePageSize.fit),
          {'width': 840, 'height': 420});
      expect(getPageDimensionsForImage(500, 1000, ImagePageSize.fit),
          {'width': 640, 'height': 1280});
      expect(getPageDimensionsForImage(100, 1000, ImagePageSize.fit),
          {'width': 640, 'height': 1800});
      expect(getPageDimensionsForImage(2000, 200, ImagePageSize.fit),
          {'width': 840, 'height': 240});
      expect(getPageDimensionsForImage(1000, 500, ImagePageSize.a4),
          {'width': 842, 'height': 595});
      expect(getPageDimensionsForImage(500, 1000, ImagePageSize.a4),
          {'width': 595, 'height': 842});
      expect(getPageDimensionsForImage(1000, 500, ImagePageSize.letter),
          {'width': 792, 'height': 612});
      expect(getPageDimensionsForImage(500, 1000, ImagePageSize.letter),
          {'width': 612, 'height': 792});
    });

    test('builds deterministic one-image-per-page PDF', () async {
      final images = [
        _asset('img-1', 'wide.png', 320, 160),
        _asset('img-2', 'tall.png', 160, 320),
      ];
      final doc = convertImagesToPdfDocument(
        images,
        outputName: 'Scans',
        pageSize: ImagePageSize.a4,
      );
      expect(doc.name, 'Scans.pdf');
      expect(doc.format, DocFormat.pdf);
      expect(doc.pdfData!.pages.length, 2);
      expect(doc.pdfData!.pages.first.pageWidth, 842);
      expect(doc.pdfData!.pages.first.pageHeight, 595);
      expect(doc.pdfData!.pages.last.pageWidth, 595);
      expect(doc.pdfData!.pages.last.pageHeight, 842);
      expect(doc.pdfData!.pages.first.pageImageDataUrl, images.first.dataUrl);

      final a = await convertImagesToPdf(
        images,
        outputName: 'Scans',
        pageSize: ImagePageSize.a4,
      );
      final b = await convertImagesToPdf(
        images,
        outputName: 'Scans',
        pageSize: ImagePageSize.a4,
      );
      expect(a.files.single.filename, 'Scans.pdf');
      expect(latin1.decode(a.bytes.sublist(0, 5)), '%PDF-');
      expect(a.bytes.length, greaterThan(1000));
      expect(a.sha256, b.sha256);
      expect(a.bytes, b.bytes);
      expect(a.workspaceDoc, isNotNull);
    });

    test('rejects empty image lists', () {
      expect(() => convertImagesToPdfDocument([]), throwsStateError);
    });
  });

  group('standalone builders', () {
    test('HTML is escaped and RTL when Arabic content is present', () {
      const doc = FilyDocument(
        id: 'ar-word',
        name: 'Arabisch.docx',
        format: DocFormat.word,
        sizeLabel: '10 KB',
        editedLabel: 'Just now',
        metaExtra: '1 section',
        drive: DriveSource.local,
        wordData: WordData(
          title: '\u062A\u0642\u0631\u064A\u0631 <\u0633\u0631\u064A>',
          subtitle: '',
          footerText: '',
          sections: [
            WordSection(
              id: 's1',
              heading: '\u0645\u0642\u062F\u0645\u0629',
              body: '\u0646\u0635 & \u062A\u0641\u0627\u0635\u064A\u0644',
            ),
          ],
        ),
      );
      final html = buildSafeHtmlDocument(doc);
      expect(html, contains('dir="rtl"'));
      expect(html, contains('lang="ar"'));
      expect(html, contains('&lt;\u0633\u0631\u064A&gt;'));
      expect(html, contains('\u0646\u0635 &amp; \u062A\u0641\u0627\u0635\u064A\u0644'));
      expect(html, isNot(contains('<\u0633\u0631\u064A>')));
    });

    test('markdown/plain/html for Excel and PPT include content', () {
      final excel = _excelFixture();
      expect(buildMarkdownFromDocument(excel),
          contains('| Item | Qty | Cost |'));
      expect(buildMarkdownFromDocument(excel),
          contains('| Widget | 3 | 12 |'));
      expect(buildSafeHtmlDocument(excel), contains('<table>'));

      final ppt = _pptFixture();
      expect(buildMarkdownFromDocument(ppt), contains('## Slide 1: Launch Plan'));
      expect(buildMarkdownFromDocument(ppt), contains('- Vision'));
      expect(
          buildMarkdownFromDocument(ppt),
          contains('- **ARR**: \$1M (+20%)'));
      expect(buildSafeHtmlDocument(ppt), contains('class="slide"'));
      expect(buildPlainTextFromDocument(ppt), isNot(contains('## ')));
    });
  });
}
