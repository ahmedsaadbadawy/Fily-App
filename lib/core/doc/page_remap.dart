import '../models/pdf_models.dart';

/// Pure-Dart page management & atomic overlay remapping for [PdfData].
///
/// Mirrors the web `remapPdfAfterPageOrder`:
/// - Renumbers pages sequentially starting at 1.
/// - Remaps `notes`, `strokes`, `textBoxes`, `stamps`, `shapes`, `images`,
///   `links`, `signatures` via `oldToNewPageMap`.
/// - Remaps `highlights` map keys (`"page-sectionIdx"`).
/// - Drops overlays that belonged to deleted pages.
/// - Clamps `currentPage` to `1..totalPages`.
/// - Guards against deleting the final remaining page (always ≥ 1 page).
abstract final class PageRemap {
  /// Reorders and remaps [data] according to [nextPages] (each entry carries
  /// its original [PdfPageContent.pageNumber] before renumbering).
  ///
  /// When the same original page appears more than once (duplicate), the
  /// first occurrence claims the original overlays in `oldToNewPageMap`.
  static PdfData remapPdfAfterPageOrder(
    PdfData data,
    List<PdfPageContent> nextPages, {
    int? preferredCurrentPage,
  }) {
    final pagesToUse = nextPages.isEmpty ? data.pages : nextPages;
    final oldToNew = <int, int>{};
    final renumbered = <PdfPageContent>[];

    for (var i = 0; i < pagesToUse.length; i++) {
      final newPageNum = i + 1;
      final page = pagesToUse[i];
      oldToNew.putIfAbsent(page.pageNumber, () => newPageNum);
      renumbered.add(page.copyWith(pageNumber: newPageNum));
    }

    int? mapPage(int oldPage) => oldToNew[oldPage];

    final remappedNotes = [
      for (final n in data.notes)
        if (mapPage(n.page) case final np?) n.copyWith(page: np),
    ];
    final remappedStrokes = [
      for (final s in data.strokes)
        if (mapPage(s.page) case final np?) s.copyWith(page: np),
    ];
    final remappedTextBoxes = [
      for (final t in data.textBoxes)
        if (mapPage(t.page) case final np?) t.copyWith(page: np),
    ];
    final remappedStamps = [
      for (final s in data.stamps)
        if (mapPage(s.page) case final np?) s.copyWith(page: np),
    ];
    final remappedShapes = data.shapes == null
        ? null
        : [
            for (final s in data.shapes!)
              if (mapPage(s.page) case final np?) s.copyWith(page: np),
          ];
    final remappedImages = data.images == null
        ? null
        : [
            for (final img in data.images!)
              if (mapPage(img.page) case final np?) img.copyWith(page: np),
          ];
    final remappedLinks = data.links == null
        ? null
        : [
            for (final l in data.links!)
              if (mapPage(l.page) case final np?) l.copyWith(page: np),
          ];
    final remappedSignatures = [
      for (final sig in data.signatures)
        if (mapPage(sig.page) case final np?) sig.copyWith(page: np),
    ];

    final remappedHighlights = <String, List<String>>{};
    for (final entry in data.highlights.entries) {
      final dash = entry.key.indexOf('-');
      if (dash <= 0) continue;
      final oldPage = int.tryParse(entry.key.substring(0, dash));
      if (oldPage == null) continue;
      final suffix = entry.key.substring(dash + 1);
      final newPage = mapPage(oldPage);
      if (newPage == null) continue;
      remappedHighlights['$newPage-$suffix'] = List<String>.from(entry.value);
    }

    final total = renumbered.length;
    final desired =
        preferredCurrentPage ?? mapPage(data.currentPage) ?? data.currentPage;
    final clamped = desired < 1 ? 1 : (desired > total ? total : desired);

    return data.copyWith(
      totalPages: total,
      currentPage: clamped,
      pages: renumbered,
      notes: remappedNotes,
      strokes: remappedStrokes,
      textBoxes: remappedTextBoxes,
      stamps: remappedStamps,
      shapes: remappedShapes,
      images: remappedImages,
      links: remappedLinks,
      signatures: remappedSignatures,
      highlights: remappedHighlights,
    );
  }

  /// Appends a blank page (or inserts after [afterPageNumber] when provided).
  static PdfData addBlankPage(
    PdfData data, {
    int? afterPageNumber,
    String headerLeft = 'NEW PAGE',
    String headerRight = 'DOC-2026',
  }) {
    final nextPages = List<PdfPageContent>.from(data.pages);
    final sentinelPageNumber =
        (nextPages.isEmpty
                ? 0
                : nextPages
                    .map((p) => p.pageNumber)
                    .reduce((a, b) => a > b ? a : b)) +
            1000;
    final blank = PdfPageContent(
      pageNumber: sentinelPageNumber,
      headerLeft: headerLeft,
      headerRight: headerRight,
      sections: const [
        PdfPageSection(
          heading: 'BLANK PAGE',
          body: 'Add annotations, text boxes, shapes, or signatures here.',
        ),
      ],
    );
    if (afterPageNumber == null) {
      nextPages.add(blank);
      return remapPdfAfterPageOrder(
        data,
        nextPages,
        preferredCurrentPage: nextPages.length,
      );
    }
    final idx = nextPages.indexWhere((p) => p.pageNumber == afterPageNumber);
    final insertAt = idx < 0 ? nextPages.length : idx + 1;
    nextPages.insert(insertAt, blank);
    return remapPdfAfterPageOrder(
      data,
      nextPages,
      preferredCurrentPage: insertAt + 1,
    );
  }

  /// Duplicates [pageNumber] directly after itself.
  static PdfData duplicatePage(PdfData data, int pageNumber) {
    final idx = data.pages.indexWhere((p) => p.pageNumber == pageNumber);
    if (idx < 0) return data;
    final copy = data.pages[idx].copyWith();
    final nextPages = List<PdfPageContent>.from(data.pages)
      ..insert(idx + 1, copy);
    return remapPdfAfterPageOrder(
      data,
      nextPages,
      preferredCurrentPage: idx + 2,
    );
  }

  /// Moves [pageNumber] up by 1 position (no-op if already first).
  static PdfData movePageUp(PdfData data, int pageNumber) {
    final idx = data.pages.indexWhere((p) => p.pageNumber == pageNumber);
    if (idx <= 0) return data;
    final nextPages = List<PdfPageContent>.from(data.pages);
    final item = nextPages.removeAt(idx);
    nextPages.insert(idx - 1, item);
    return remapPdfAfterPageOrder(
      data,
      nextPages,
      preferredCurrentPage: idx,
    );
  }

  /// Moves [pageNumber] down by 1 position (no-op if already last).
  static PdfData movePageDown(PdfData data, int pageNumber) {
    final idx = data.pages.indexWhere((p) => p.pageNumber == pageNumber);
    if (idx < 0 || idx >= data.pages.length - 1) return data;
    final nextPages = List<PdfPageContent>.from(data.pages);
    final item = nextPages.removeAt(idx);
    nextPages.insert(idx + 1, item);
    return remapPdfAfterPageOrder(
      data,
      nextPages,
      preferredCurrentPage: idx + 2,
    );
  }

  /// Deletes [pageNumber] and drops all overlays attached to it.
  /// Guarded: refuses to delete the last remaining page.
  static PdfData deletePage(PdfData data, int pageNumber) {
    if (data.pages.length <= 1) return data;
    final nextPages =
        data.pages.where((p) => p.pageNumber != pageNumber).toList();
    if (nextPages.length == data.pages.length) return data;
    return remapPdfAfterPageOrder(data, nextPages);
  }
}
