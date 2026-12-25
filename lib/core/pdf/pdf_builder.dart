import 'dart:typed_data';

import 'package:pdf/pdf.dart' as pw_pdf;
import 'package:pdf/widgets.dart' as pw;

import '../models/doc_format.dart';
import '../models/drive_source.dart';
import '../models/fily_document.dart';
import '../models/pdf_models.dart';

/// Pure-Dart PDF document builder, merger, and splitter built on `package:pdf`.
abstract final class PdfBuilder {
  /// Builds valid PDF bytes for [data] (with optional metadata scrubbing and
  /// diagonal watermark text for Export Center in Phase 4).
  static Future<Uint8List> buildBytes(
    PdfData data, {
    String? title,
    String? watermarkText,
    double watermarkOpacity = 0.14,
  }) async {
    final doc = pw.Document(
      title: title,
      creator: 'Fily Offline Studio',
    );
    for (final page in data.pages) {
      doc.addPage(
        pw.Page(
          pageFormat: pw_pdf.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(36),
          build: (_) => pw.Stack(
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        page.headerLeft,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: pw_pdf.PdfColors.grey700,
                        ),
                      ),
                      pw.Text(
                        page.headerRight,
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: pw_pdf.PdfColors.grey600,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Divider(color: pw_pdf.PdfColors.grey300),
                  pw.SizedBox(height: 12),
                  for (final section in page.sections) ...[
                    pw.Text(
                      section.heading,
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: pw_pdf.PdfColors.grey900,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      section.body,
                      style: const pw.TextStyle(
                        fontSize: 10.5,
                        lineSpacing: 3,
                        color: pw_pdf.PdfColors.grey800,
                      ),
                    ),
                    pw.SizedBox(height: 12),
                  ],
                  pw.Spacer(),
                  pw.Divider(color: pw_pdf.PdfColors.grey300),
                  pw.SizedBox(height: 4),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        page.footerText ?? 'Fily Offline Studio',
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: pw_pdf.PdfColors.grey500,
                        ),
                      ),
                      pw.Text(
                        'Page ${page.pageNumber} of ${data.totalPages}',
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: pw_pdf.PdfColors.grey500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (watermarkText != null && watermarkText.trim().isNotEmpty)
                pw.Center(
                  child: pw.Transform.rotate(
                    angle: -0.55,
                    child: pw.Opacity(
                      opacity: watermarkOpacity.clamp(0.03, 0.5),
                      child: pw.Text(
                        watermarkText.trim(),
                        style: pw.TextStyle(
                          fontSize: 42,
                          fontWeight: pw.FontWeight.bold,
                          color: pw_pdf.PdfColors.grey600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return doc.save();
  }

  /// Merges ≥ 2 PDF [FilyDocument]s into a single new [FilyDocument].
  static FilyDocument mergeDocuments(
    List<FilyDocument> sources, {
    String outputName = 'Merged_Document.pdf',
  }) {
    if (sources.length < 2) {
      throw ArgumentError('Merge requires at least 2 PDF documents.');
    }
    final combinedPages = <PdfPageContent>[];
    var pageNum = 1;
    for (final src in sources) {
      final pdf = src.pdfData;
      if (pdf == null) continue;
      for (final page in pdf.pages) {
        combinedPages.add(page.copyWith(pageNumber: pageNum++));
      }
    }
    if (combinedPages.isEmpty) {
      throw StateError('Selected PDFs have no pages to merge.');
    }
    final ms = DateTime.now().millisecondsSinceEpoch;
    final safeName =
        outputName.toLowerCase().endsWith('.pdf') ? outputName : '$outputName.pdf';
    return FilyDocument(
      id: 'doc-merge-$ms',
      name: safeName,
      format: DocFormat.pdf,
      sizeLabel: '${(combinedPages.length * 120)} KB',
      editedLabel: 'Just now',
      metaExtra:
          '${combinedPages.length} ${combinedPages.length == 1 ? 'page' : 'pages'}',
      drive: DriveSource.local,
      pdfData: PdfData(
        totalPages: combinedPages.length,
        currentPage: 1,
        signed: false,
        needsCounterSign: false,
        pages: combinedPages,
      ),
    );
  }

  /// Splits/extracts an inclusive 1-based page range `[startPage..endPage]`
  /// from [source] into a new [FilyDocument].
  static FilyDocument extractPageRange(
    FilyDocument source, {
    required int startPage,
    required int endPage,
    String? outputName,
  }) {
    final pdf = source.pdfData;
    if (pdf == null || pdf.pages.isEmpty) {
      throw ArgumentError('Source document has no PDF pages.');
    }
    final start = startPage < 1 ? 1 : startPage;
    final end = endPage > pdf.pages.length ? pdf.pages.length : endPage;
    if (start > end) {
      throw RangeError('Invalid page range: $start..$end');
    }
    final extracted = <PdfPageContent>[];
    var n = 1;
    for (var i = start - 1; i < end; i++) {
      extracted.add(pdf.pages[i].copyWith(pageNumber: n++));
    }
    final ms = DateTime.now().millisecondsSinceEpoch;
    final base = source.name.toLowerCase().endsWith('.pdf')
        ? source.name.substring(0, source.name.length - 4)
        : source.name;
    final name = outputName ?? '${base}_p$start-$end.pdf';
    return FilyDocument(
      id: 'doc-split-$ms',
      name: name,
      format: DocFormat.pdf,
      sizeLabel: '${extracted.length * 110} KB',
      editedLabel: 'Just now',
      metaExtra: '${extracted.length} ${extracted.length == 1 ? 'page' : 'pages'}',
      drive: DriveSource.local,
      pdfData: PdfData(
        totalPages: extracted.length,
        currentPage: 1,
        signed: false,
        needsCounterSign: false,
        pages: extracted,
      ),
    );
  }
}
