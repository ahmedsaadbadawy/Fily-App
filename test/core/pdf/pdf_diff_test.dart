import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/pdf/pdf_diff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PdfDiff identifies unchanged, removed, and added lines per page', () {
    const left = PdfData(
      totalPages: 1,
      currentPage: 1,
      signed: false,
      needsCounterSign: false,
      pages: [
        PdfPageContent(
          pageNumber: 1,
          headerLeft: 'A',
          headerRight: '1',
          sections: [
            PdfPageSection(heading: 'Terms', body: 'Line 1\nOld line\nLine 3'),
          ],
        ),
      ],
    );
    const right = PdfData(
      totalPages: 1,
      currentPage: 1,
      signed: false,
      needsCounterSign: false,
      pages: [
        PdfPageContent(
          pageNumber: 1,
          headerLeft: 'A',
          headerRight: '1',
          sections: [
            PdfPageSection(heading: 'Terms', body: 'Line 1\nNew line\nLine 3'),
          ],
        ),
      ],
    );

    final diffs = PdfDiff.compare(left, right);
    expect(diffs.length, 1);
    expect(diffs.single.hasChanges, isTrue);
    expect(diffs.single.addedCount, 1);
    expect(diffs.single.removedCount, 1);
    expect(
      diffs.single.lines
          .any((l) => l.kind == PdfDiffKind.removed && l.text == 'Old line'),
      isTrue,
    );
    expect(
      diffs.single.lines
          .any((l) => l.kind == PdfDiffKind.added && l.text == 'New line'),
      isTrue,
    );
  });
}
