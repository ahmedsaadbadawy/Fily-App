import 'package:fily/core/doc/page_remap.dart';
import 'package:fily/core/models/pdf_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PdfData samplePdf() => const PdfData(
        totalPages: 3,
        currentPage: 2,
        signed: false,
        needsCounterSign: false,
        pages: [
          PdfPageContent(
            pageNumber: 1,
            headerLeft: 'P1',
            headerRight: 'DOC',
            sections: [PdfPageSection(heading: 'H1', body: 'B1')],
          ),
          PdfPageContent(
            pageNumber: 2,
            headerLeft: 'P2',
            headerRight: 'DOC',
            sections: [PdfPageSection(heading: 'H2', body: 'B2')],
          ),
          PdfPageContent(
            pageNumber: 3,
            headerLeft: 'P3',
            headerRight: 'DOC',
            sections: [PdfPageSection(heading: 'H3', body: 'B3')],
          ),
        ],
        notes: [
          PdfAnnotationNote(
            id: 'n1',
            page: 2,
            author: 'A',
            timestamp: 'now',
            text: 'on page 2',
            color: NoteColor.amber,
          ),
          PdfAnnotationNote(
            id: 'n2',
            page: 3,
            author: 'A',
            timestamp: 'now',
            text: 'on page 3',
            color: NoteColor.blue,
          ),
        ],
        textBoxes: [
          PdfTextBox(
            id: 't1',
            page: 3,
            x: 10,
            y: 10,
            text: 'box',
            color: '#000',
          ),
        ],
        highlights: {
          '2-0': ['amber'],
          '3-0': ['emerald'],
        },
      );

  group('PageRemap', () {
    test('movePageUp swaps pages and atomically remaps overlays + highlights',
        () {
      final moved = PageRemap.movePageUp(samplePdf(), 3);
      expect(moved.pages.map((p) => p.headerLeft).toList(), ['P1', 'P3', 'P2']);
      expect(moved.pages.map((p) => p.pageNumber).toList(), [1, 2, 3]);
      expect(moved.notes.firstWhere((n) => n.id == 'n1').page, 3);
      expect(moved.notes.firstWhere((n) => n.id == 'n2').page, 2);
      expect(moved.textBoxes.single.page, 2);
      expect(moved.highlights['2-0'], ['emerald']);
      expect(moved.highlights['3-0'], ['amber']);
    });

    test('deletePage drops overlays on deleted page and clamps currentPage',
        () {
      final deleted = PageRemap.deletePage(samplePdf(), 2);
      expect(deleted.totalPages, 2);
      expect(deleted.notes.map((n) => n.id).toList(), ['n2']);
      expect(deleted.notes.single.page, 2);
      expect(deleted.highlights.containsKey('2-0'), isTrue);
      expect(deleted.highlights['2-0'], ['emerald']);
      expect(deleted.currentPage, inInclusiveRange(1, 2));
    });

    test('deletePage refuses to delete the last remaining page', () {
      const single = PdfData(
        totalPages: 1,
        currentPage: 1,
        signed: false,
        needsCounterSign: false,
        pages: [
          PdfPageContent(
            pageNumber: 1,
            headerLeft: 'ONLY',
            headerRight: 'DOC',
            sections: [],
          ),
        ],
      );
      expect(PageRemap.deletePage(single, 1).totalPages, 1);
    });

    test('addBlankPage and duplicatePage renumber cleanly', () {
      final added = PageRemap.addBlankPage(samplePdf(), afterPageNumber: 1);
      expect(added.totalPages, 4);
      expect(added.pages[1].headerLeft, 'NEW PAGE');
      expect(added.notes.firstWhere((n) => n.id == 'n1').page, 3);

      final dup = PageRemap.duplicatePage(samplePdf(), 2);
      expect(dup.totalPages, 4);
      expect(dup.pages[1].headerLeft, 'P2');
      expect(dup.pages[2].headerLeft, 'P2');
      expect(dup.notes.firstWhere((n) => n.id == 'n2').page, 4);
    });
  });
}
