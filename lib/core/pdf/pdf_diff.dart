import '../models/pdf_models.dart';

/// Classification of one line in a page-by-page PDF text diff.
enum PdfDiffKind {
  unchanged,
  added,
  removed;
}

/// One diff line produced by [PdfDiff.comparePages].
final class PdfDiffLine {
  const PdfDiffLine({
    required this.kind,
    required this.text,
  });

  final PdfDiffKind kind;
  final String text;
}

/// Diff result for a single page index.
final class PdfPageDiff {
  const PdfPageDiff({
    required this.pageNumber,
    required this.lines,
    required this.addedCount,
    required this.removedCount,
  });

  final int pageNumber;
  final List<PdfDiffLine> lines;
  final int addedCount;
  final int removedCount;

  bool get hasChanges => addedCount > 0 || removedCount > 0;
}

/// Pure-Dart page-by-page text diff engine for PDF Compare in Tools.
abstract final class PdfDiff {
  /// Compares [left] and [right] page by page, returning one [PdfPageDiff]
  /// per page index up to `max(left.pages.length, right.pages.length)`.
  static List<PdfPageDiff> compare(PdfData left, PdfData right) {
    final maxPages = left.pages.length > right.pages.length
        ? left.pages.length
        : right.pages.length;
    final results = <PdfPageDiff>[];
    for (var i = 0; i < maxPages; i++) {
      final aText = i < left.pages.length ? _extractPageText(left.pages[i]) : '';
      final bText =
          i < right.pages.length ? _extractPageText(right.pages[i]) : '';
      final diffLines = diffTextLines(aText, bText);
      var added = 0;
      var removed = 0;
      for (final line in diffLines) {
        if (line.kind == PdfDiffKind.added) added++;
        if (line.kind == PdfDiffKind.removed) removed++;
      }
      results.add(
        PdfPageDiff(
          pageNumber: i + 1,
          lines: diffLines,
          addedCount: added,
          removedCount: removed,
        ),
      );
    }
    return results;
  }

  /// Line-level LCS diff between [before] and [after].
  static List<PdfDiffLine> diffTextLines(String before, String after) {
    final a = before.isEmpty ? const <String>[] : before.split('\n');
    final b = after.isEmpty ? const <String>[] : after.split('\n');

    final m = a.length;
    final n = b.length;
    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));

    for (var i = m - 1; i >= 0; i--) {
      for (var j = n - 1; j >= 0; j--) {
        if (a[i] == b[j]) {
          dp[i][j] = dp[i + 1][j + 1] + 1;
        } else {
          dp[i][j] = dp[i + 1][j] >= dp[i][j + 1]
              ? dp[i + 1][j]
              : dp[i][j + 1];
        }
      }
    }

    final out = <PdfDiffLine>[];
    var i = 0;
    var j = 0;
    while (i < m && j < n) {
      if (a[i] == b[j]) {
        out.add(PdfDiffLine(kind: PdfDiffKind.unchanged, text: a[i]));
        i++;
        j++;
      } else if (dp[i + 1][j] >= dp[i][j + 1]) {
        out.add(PdfDiffLine(kind: PdfDiffKind.removed, text: a[i]));
        i++;
      } else {
        out.add(PdfDiffLine(kind: PdfDiffKind.added, text: b[j]));
        j++;
      }
    }
    while (i < m) {
      out.add(PdfDiffLine(kind: PdfDiffKind.removed, text: a[i++]));
    }
    while (j < n) {
      out.add(PdfDiffLine(kind: PdfDiffKind.added, text: b[j++]));
    }
    return out;
  }

  static String _extractPageText(PdfPageContent page) {
    final buf = StringBuffer();
    for (var i = 0; i < page.sections.length; i++) {
      final s = page.sections[i];
      if (s.heading.trim().isNotEmpty) buf.writeln(s.heading.trim());
      if (s.body.trim().isNotEmpty) buf.writeln(s.body.trim());
      if (i < page.sections.length - 1) buf.writeln();
    }
    return buf.toString().trimRight();
  }
}
