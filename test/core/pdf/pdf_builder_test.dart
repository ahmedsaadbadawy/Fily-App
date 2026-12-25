import 'dart:convert';

import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:fily/core/models/fily_document.dart';
import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/pdf/pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FilyDocument makePdf(String id, String name, int pages) => FilyDocument(
        id: id,
        name: name,
        format: DocFormat.pdf,
        sizeLabel: '100 KB',
        editedLabel: 'Just now',
        metaExtra: '$pages pages',
        drive: DriveSource.local,
        pdfData: PdfData(
          totalPages: pages,
          currentPage: 1,
          signed: false,
          needsCounterSign: false,
          pages: [
            for (var i = 1; i <= pages; i++)
              PdfPageContent(
                pageNumber: i,
                headerLeft: '$name-$i',
                headerRight: 'DOC',
                sections: [
                  PdfPageSection(heading: 'Section $i', body: 'Body text $i'),
                ],
              ),
          ],
        ),
      );

  group('PdfBuilder', () {
    test('buildBytes emits valid %PDF- bytes', () async {
      final doc = makePdf('d1', 'Sample.pdf', 2);
      final bytes = await PdfBuilder.buildBytes(
        doc.pdfData!,
        title: doc.name,
        watermarkText: 'CONFIDENTIAL',
      );
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    });

    test('mergeDocuments combines and renumbers pages', () {
      final merged = PdfBuilder.mergeDocuments([
        makePdf('d1', 'A.pdf', 2),
        makePdf('d2', 'B.pdf', 3),
      ]);
      expect(merged.pdfData!.totalPages, 5);
      expect(
        merged.pdfData!.pages.map((p) => p.pageNumber).toList(),
        [1, 2, 3, 4, 5],
      );
    });

    test('extractPageRange splits inclusive range and renumbers from 1', () {
      final split = PdfBuilder.extractPageRange(
        makePdf('d1', 'Report.pdf', 4),
        startPage: 2,
        endPage: 3,
      );
      expect(split.pdfData!.totalPages, 2);
      expect(split.pdfData!.pages.first.headerLeft, 'Report.pdf-2');
      expect(split.pdfData!.pages.last.headerLeft, 'Report.pdf-3');
      expect(split.pdfData!.pages.map((p) => p.pageNumber).toList(), [1, 2]);
    });
  });
}
