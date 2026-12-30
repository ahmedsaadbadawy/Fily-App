import 'dart:convert';
import 'dart:typed_data';

import 'package:fily/core/crypto/crypto_workspace.dart';
import 'package:fily/core/export/export_center.dart';
import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:fily/core/models/fily_document.dart';
import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/pdf/pdf_builder.dart';
import 'package:fily/core/pdf/pdf_export_options.dart';
import 'package:fily/core/pdf/pdf_page_rasterizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

FilyDocument _pdfDoc({String name = 'Contract.pdf'}) {
  return FilyDocument(
    id: 'doc-pdf-export',
    name: name,
    format: DocFormat.pdf,
    sizeLabel: '120 KB',
    editedLabel: 'Just now',
    metaExtra: '2 pages',
    drive: DriveSource.local,
    pdfData: const PdfData(
      totalPages: 2,
      currentPage: 2,
      signed: false,
      needsCounterSign: false,
      pendingRedactions: 1,
      pages: [
        PdfPageContent(
          pageNumber: 1,
          headerLeft: 'FIRST HEADER',
          headerRight: 'DOC 1',
          footerText: 'First footer',
          pageWidth: 595,
          pageHeight: 842,
          sections: [
            PdfPageSection(heading: 'Introduction', body: 'Alpha body'),
          ],
          redactionBoxes: [
            PdfRedactionBox(id: 'r1', x: 10, y: 10, w: 20, h: 10),
          ],
        ),
        PdfPageContent(
          pageNumber: 2,
          headerLeft: 'SECOND HEADER',
          headerRight: 'DOC 2',
          footerText: 'Second footer',
          pageWidth: 595,
          pageHeight: 842,
          sections: [
            PdfPageSection(heading: 'Details', body: 'Beta body'),
          ],
        ),
      ],
      notes: [
        PdfAnnotationNote(
          id: 'n1',
          page: 2,
          author: 'Reviewer',
          timestamp: '2026-01-01',
          text: 'Check this clause',
          color: NoteColor.amber,
        ),
      ],
    ),
  );
}

int _pageObjectCount(Uint8List bytes) {
  final text = latin1.decode(bytes);
  return RegExp(r'/Type\s*/Page\b').allMatches(text).length;
}

void main() {
  group('Export Center core', () {
    test('parses page scopes like the web export modal', () {
      const pdf = PdfData(
        totalPages: 5,
        currentPage: 3,
        signed: false,
        needsCounterSign: false,
        pages: [],
      );
      expect(
        resolveExportPageNumbers(pdf, scope: PdfExportPageScope.all),
        isNull,
      );
      expect(
        resolveExportPageNumbers(pdf, scope: PdfExportPageScope.current),
        [3],
      );
      expect(
        resolveExportPageNumbers(
          pdf,
          scope: PdfExportPageScope.custom,
          customRange: '1-2, 4, 9, x',
        ),
        [1, 2, 4],
      );
      expect(
        resolveExportPageNumbers(
          pdf,
          scope: PdfExportPageScope.custom,
          customRange: 'bad',
        ),
        isNull,
      );
    });

    test('default watermark and filenames match web behavior', () {
      expect(
        defaultWatermarkText(now: DateTime.utc(2026, 12, 25)),
        'CONFIDENTIAL · 2026-12-25',
      );
      expect(
        defaultWatermarkText(arabic: true, now: DateTime.utc(2026, 12, 25)),
        'سري للغاية · 2026-12-25',
      );
      expect(exportPdfFileName('Report.pdf', PdfExportMode.safeCopy),
          'Report_safe.pdf');
      expect(exportPdfFileName('Report.pdf', PdfExportMode.rasterized),
          'Report_raster_safe.pdf');
      expect(exportPdfFileName('Report.pdf', PdfExportMode.standard),
          'Report_edited.pdf');
    });

    test('pending redactions are surfaced as a non-blocking warning count', () {
      final doc = _pdfDoc();
      expect(pendingRedactionCount(doc), 1);
      expect(pendingRedactionCount(doc.copyWith(pdfData: doc.pdfData!.copyWith(
        pendingRedactions: 0,
      ))), 0);
    });

    test('builds a valid SHA-256-stable PDF and scrubs metadata', () async {
      final doc = _pdfDoc(name: 'TopSecretReport.pdf');
      final options = const PdfExportOptions(
        mode: PdfExportMode.safeCopy,
        stripMetadata: true,
      );
      final first = await buildPdfExport(doc, options);
      final second = await buildPdfExport(doc, options);

      expect(utf8.decode(first.bytes.sublist(0, 5)), '%PDF-');
      expect(first.bytes.length, greaterThan(500));
      expect(first.sha256, CryptoWorkspace.computeSha256Hex(first.bytes));
      expect(second.sha256, first.sha256);
      expect(second.bytes, first.bytes);
      expect(first.filename, 'TopSecretReport_safe.pdf');

      final text = latin1.decode(first.bytes);
      expect(text.contains('TopSecretReport'), isFalse);
      expect(text.contains('Fily Safe Export'), isTrue);
      expect(text.contains('/CreationDate(D:20260101000000Z)'), isTrue);
      expect(text.contains('/ID[<000000'), isTrue);
      // Two selected pages.
      expect(_pageObjectCount(first.bytes), 2);

      final unstripped = await buildPdfExport(
        doc,
        const PdfExportOptions(
          mode: PdfExportMode.standard,
          stripMetadata: false,
        ),
      );
      final unstrippedText = latin1.decode(unstripped.bytes);
      expect(unstrippedText.contains('TopSecretReport'), isTrue);
      expect(unstrippedText.contains('Fily Local Document Studio'), isTrue);
      expect(unstripped.sha256, isNot(first.sha256));
    });

    test('page scope filters selected PDF pages', () async {
      final doc = _pdfDoc();
      final onlySecond = await buildPdfExport(
        doc,
        const PdfExportOptions(pageNumbers: [2]),
      );
      expect(_pageObjectCount(onlySecond.bytes), 1);

      final both = await buildPdfExport(doc, const PdfExportOptions());
      expect(_pageObjectCount(both.bytes), 2);
    });

    test('rasterized mode is deterministic and emits a different PDF', () async {
      final doc = _pdfDoc();
      const options = PdfExportOptions(
        mode: PdfExportMode.rasterized,
        quality: PdfExportQuality.compact,
        watermarkText: 'CONFIDENTIAL · 2026-12-25',
      );
      final a = await buildPdfExport(doc, options);
      final b = await buildPdfExport(doc, options);
      expect(utf8.decode(a.bytes.sublist(0, 5)), '%PDF-');
      expect(a.sha256, b.sha256);

      final vector = await buildPdfExport(
        doc,
        const PdfExportOptions(mode: PdfExportMode.safeCopy),
      );
      expect(a.sha256, isNot(vector.sha256));
    });

    test('watermark pixels differ from clean raster and tint the page', () {
      final doc = _pdfDoc();
      final pdf = doc.pdfData!;
      final page = pdf.pages[0];

      final clean = PdfPageRasterizer.renderPage(pdf, page);
      final marked = PdfPageRasterizer.renderPage(
        pdf,
        page,
        watermarkText: 'CONFIDENTIAL · 2026-12-25',
        watermarkOpacity: 0.35,
      );

      expect(marked.width, clean.width);
      expect(marked.height, clean.height);

      var diff = 0;
      var tinted = 0;
      for (var y = 0; y < clean.height; y++) {
        for (var x = 0; x < clean.width; x++) {
          final a = clean.getPixel(x, y);
          final b = marked.getPixel(x, y);
          if (a.r != b.r || a.g != b.g || a.b != b.b) {
            diff++;
            if (b.r < 255 || b.g < 255 || b.b < 255) tinted++;
          }
        }
      }
      expect(diff, greaterThan(100));
      expect(tinted, greaterThan(50));
    });

    test('rasterizer honors page aspect ratio and redaction pixels', () {
      const pdf = PdfData(
        totalPages: 1,
        currentPage: 1,
        signed: false,
        needsCounterSign: false,
        pages: [],
      );
      const landscape = PdfPageContent(
        pageNumber: 1,
        headerLeft: 'L',
        headerRight: 'R',
        pageWidth: 1000,
        pageHeight: 500,
        sections: [],
        redactionBoxes: [
          PdfRedactionBox(id: 'r', x: 40, y: 40, w: 20, h: 20),
        ],
      );
      final image = PdfPageRasterizer.renderPage(pdf, landscape, width: 612);
      expect(image.width, 612);
      expect(image.height, 306);
      final pixel = image.getPixel(306, 153);
      expect(pixel.r, 0);
      expect(pixel.g, 0);
      expect(pixel.b, 0);
    });
  });

  group('PDF canonicalization', () {
    test('preserves byte length while neutralizing dynamic fields', () {
      final sample = Uint8List.fromList(latin1.encode(
        '%PDF-1.5\n/CreationDate (D:20261225103000Z)\n'
        '/ID [<ABCDEF012345><FEDCBA987654>]\n',
      ));
      final canonical = PdfBuilder.canonicalizePdfBytes(sample);
      expect(canonical.length, sample.length);
      expect(
        latin1.decode(canonical),
        contains('/CreationDate (D:20260101000000Z)'),
      );
      expect(
        latin1.decode(canonical),
        contains('/ID [<000000000000><000000000000>]'),
      );
    });
  });

  test('PdfBuilder.buildBytes remains backward compatible', () async {
    final doc = _pdfDoc();
    final bytes = await PdfBuilder.buildBytes(
      doc.pdfData!,
      title: 'Legacy Title',
      watermarkText: 'SAMPLE',
    );
    expect(utf8.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(img.decodeImage(bytes), isNull); // PDF, not an image
  });
}
