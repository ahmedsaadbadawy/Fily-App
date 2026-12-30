import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart' as pw_pdf;
import 'package:pdf/widgets.dart' as pw;

import '../models/doc_format.dart';
import '../models/drive_source.dart';
import '../models/fily_document.dart';
import '../models/pdf_models.dart';
import 'pdf_canonical.dart';
import 'pdf_export_options.dart';
import 'pdf_page_rasterizer.dart';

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

  /// Deterministic post-processing for fixed-input SHA-256 stability.
  static Uint8List canonicalizePdfBytes(Uint8List bytes) =>
      PdfCanonical.canonicalize(bytes);

  /// Export Center PDF builder (web `buildCleanPdfBinary`).
  ///
  /// Supports metadata scrubbing, page selection, safe-copy vector overlays,
  /// watermarking, and rasterized pages for `mode == rasterized` or any page
  /// carrying a snapshot / image payload.
  static Future<Uint8List> buildExportBytes(
    PdfData data, {
    required String docName,
    required PdfExportOptions options,
  }) async {
    final selected = options.pageNumbers == null || options.pageNumbers!.isEmpty
        ? data.pages
        : data.pages
            .where((p) => options.pageNumbers!.contains(p.pageNumber))
            .toList();
    if (selected.isEmpty) {
      throw StateError('No matching pages found to export.');
    }

    final doc = options.stripMetadata
        ? pw.Document(
            title: '',
            author: '',
            subject: '',
            creator: 'Fily Safe Export',
            producer: '',
            keywords: '',
          )
        : pw.Document(
            title: docName,
            author: '',
            subject: '',
            creator: 'Fily Local Document Studio',
            producer: '',
            keywords: '',
          );

    final watermark = options.watermarkText?.trim();
    final hasWatermark = watermark != null && watermark.isNotEmpty;

    for (final page in selected) {
      final outW = 612.0;
      final outH = PdfPageRasterizer.pageHeightFor(page, width: outW);
      final format = pw_pdf.PdfPageFormat(outW, outH);
      final useRaster = options.mode == PdfExportMode.rasterized ||
          (page.pageImageDataUrl != null &&
              page.pageImageDataUrl!.trim().isNotEmpty);

      if (useRaster) {
        final jpeg = PdfPageRasterizer.renderPageJpeg(
          data,
          page,
          watermarkText: hasWatermark ? watermark : null,
          watermarkOpacity: options.watermarkOpacity,
          width: outW.toInt(),
          quality: options.effectiveJpegQuality,
        );
        doc.addPage(
          pw.Page(
            pageFormat: format,
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.Image(
              pw.MemoryImage(jpeg),
              fit: pw.BoxFit.fill,
              width: outW,
              height: outH,
            ),
          ),
        );
        continue;
      }

      doc.addPage(
        pw.Page(
          pageFormat: format,
          margin: pw.EdgeInsets.zero,
          build: (_) => _buildVectorExportPage(
            data,
            page,
            outW,
            outH,
            hasWatermark ? watermark : null,
            options,
          ),
        ),
      );
    }

    final bytes = await doc.save();
    return PdfCanonical.canonicalize(bytes);
  }

  static String _safeExportText(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune == 0x0a) {
        buffer.write('\n');
      } else if (rune == 0x2588) {
        buffer.write('█');
      } else if (rune >= 0x20 && rune <= 0x7e) {
        buffer.writeCharCode(rune);
      } else {
        buffer.write('?');
      }
    }
    return buffer.toString();
  }

  static String _safeInline(String input) => _safeExportText(input)
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static pw_pdf.PdfColor _hexColor(
    String? raw,
    pw_pdf.PdfColor fallback,
  ) {
    var hex = (raw ?? '').trim();
    if (hex.startsWith('#')) hex = hex.substring(1);
    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    if (hex.length != 6) return fallback;
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return fallback;
    return pw_pdf.PdfColor(
      ((value >> 16) & 0xff) / 255.0,
      ((value >> 8) & 0xff) / 255.0,
      (value & 0xff) / 255.0,
    );
  }

  static Uint8List? _decodeDataUrlBytes(String? dataUrl) {
    if (dataUrl == null || dataUrl.isEmpty) return null;
    final comma = dataUrl.indexOf(',');
    if (comma < 0) return null;
    final header = dataUrl.substring(0, comma);
    if (!header.contains(';base64')) return null;
    try {
      return base64Decode(dataUrl.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  static pw.Widget _buildVectorExportPage(
    PdfData data,
    PdfPageContent page,
    double outW,
    double outH,
    String? watermarkText,
    PdfExportOptions options,
  ) {
    final children = <pw.Widget>[
      pw.Positioned.fill(
        child: pw.Padding(
          padding: const pw.EdgeInsets.all(36),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    _safeInline(page.headerLeft),
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: pw_pdf.PdfColors.grey700,
                    ),
                  ),
                  pw.Text(
                    _safeInline(page.headerRight),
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
                  _safeInline(section.heading),
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: pw_pdf.PdfColors.grey900,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  _safeExportText(section.body),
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
                    _safeInline(page.footerText ??
                        'Page ${page.pageNumber} · Clean Export'),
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
        ),
      ),
    ];

    // Redaction boxes (web draws solid black rectangles).
    for (final rb in page.redactionBoxes ?? const <PdfRedactionBox>[]) {
      final w = (rb.w / 100) * outW;
      final h = (rb.h / 100) * outH;
      if (w <= 0 || h <= 0) continue;
      children.add(
        pw.Positioned(
          left: (rb.x / 100) * outW,
          top: (rb.y / 100) * outH,
          child: pw.Container(
            width: w,
            height: h,
            color: pw_pdf.PdfColors.black,
          ),
        ),
      );
    }

    for (final st in data.stamps.where((s) => s.page == page.pageNumber)) {
      final scale = (st.scale ?? 1).clamp(0.5, 3.0).toDouble();
      final color = _hexColor(st.color, const pw_pdf.PdfColor(0.82, 0.18, 0.18));
      final rot = (st.rotationDeg ?? -12);
      final x = (st.x / 100) * (outW - 52) + 20;
      final y = 24 + (st.y / 100) * (outH - 92);
      pw.Widget label = pw.Text(
        _safeInline(st.label),
        style: pw.TextStyle(
          fontSize: 9 * scale,
          fontWeight: pw.FontWeight.bold,
          color: color,
        ),
      );
      if (rot != 0) {
        label = pw.Transform.rotate(
          angle: -rot * math.pi / 180,
          child: label,
        );
      }
      children.add(pw.Positioned(
        left: x,
        top: y,
        child: pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: color, width: 1.0 * scale),
          ),
          child: label,
        ),
      ));
    }

    for (final tb in data.textBoxes.where((t) => t.page == page.pageNumber)) {
      final scale = (tb.scale ?? 1).clamp(0.5, 3.0).toDouble();
      final color = _hexColor(tb.color, const pw_pdf.PdfColor(0.14, 0.38, 0.92));
      final x = (tb.x / 100) * (outW - 72) + 24;
      final y = 20 + (tb.y / 100) * (outH - 92);
      pw.Widget label = pw.SizedBox(
        width: outW - 96,
        child: pw.Text(
          _safeInline(tb.text),
          maxLines: 2,
          style: pw.TextStyle(
            fontSize: 9 * scale,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
      );
      final rot = tb.rotationDeg ?? 0;
      if (rot != 0) {
        label = pw.Transform.rotate(
          angle: -rot * math.pi / 180,
          child: label,
        );
      }
      children.add(pw.Positioned(left: x, top: y, child: label));
    }

    var sigTop = outH - 90;
    for (final sig in data.signatures.where((s) => s.page == page.pageNumber)) {
      final hasPos = sig.x != null && sig.y != null;
      final color =
          _hexColor(sig.color, const pw_pdf.PdfColor(0.08, 0.5, 0.24));
      final sx = hasPos ? (sig.x! / 100) * (outW - 110) + 24 : 42.0;
      final sy = hasPos ? 32 + (sig.y! / 100) * (outH - 110) : sigTop;
      final imgBytes = hasPos ? _decodeDataUrlBytes(sig.imageDataUrl) : null;
      if (imgBytes != null) {
        children.add(pw.Positioned(
          left: sx,
          top: sy,
          child: pw.Image(
            pw.MemoryImage(imgBytes),
            width: 72,
            height: 24,
            fit: pw.BoxFit.contain,
          ),
        ));
      } else {
        children.add(pw.Positioned(
          left: sx,
          top: sy,
          child: pw.Text(
            'Signed by ${_safeInline(sig.signerName)} · '
            '${_safeInline(sig.signedAt)}',
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ));
      }
      if (!hasPos) sigTop -= 16;
    }

    for (final sh in (data.shapes ?? const <PdfShapeOverlay>[])
        .where((s) => s.page == page.pageNumber)) {
      final color = _hexColor(sh.color, const pw_pdf.PdfColor(0.14, 0.38, 0.92));
      final x = (sh.x / 100) * outW;
      final w = math.max(12.0, (sh.widthPct / 100) * outW);
      final h = math.max(10.0, (sh.heightPct / 100) * outH);
      final y = (sh.y / 100) * outH;
      if (sh.kind == PdfShapeKind.highlightBox) {
        children.add(pw.Positioned(
          left: x,
          top: y,
          child: pw.Container(
            width: w,
            height: h,
            color: const pw_pdf.PdfColor(0.98, 0.8, 0.08),
          ),
        ));
      } else if (sh.kind == PdfShapeKind.rect) {
        children.add(pw.Positioned(
          left: x,
          top: y,
          child: pw.Container(
            width: w,
            height: h,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: color, width: 1.5),
            ),
          ),
        ));
      } else if (sh.kind == PdfShapeKind.circle) {
        children.add(pw.Positioned(
          left: x,
          top: y,
          child: pw.Container(
            width: w,
            height: h,
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              border: pw.Border.all(color: color, width: 1.5),
            ),
          ),
        ));
      } else {
        children.add(pw.Positioned(
          left: x,
          top: y + h / 2,
          child: pw.Container(width: w, height: 1.8, color: color),
        ));
      }
    }

    for (final imgOv in (data.images ?? const <PdfImageOverlay>[])
        .where((im) => im.page == page.pageNumber)) {
      final bytes = _decodeDataUrlBytes(imgOv.dataUrl);
      if (bytes == null) continue;
      final scale = (imgOv.scale ?? 1).clamp(0.3, 3.0).toDouble();
      final drawW = math.max(24.0, (imgOv.widthPct / 100) * outW * scale);
      final x = (imgOv.x / 100) * outW;
      final y = (imgOv.y / 100) * outH;
      children.add(pw.Positioned(
        left: x,
        top: y,
        child: pw.Image(
          pw.MemoryImage(bytes),
          width: drawW,
          fit: pw.BoxFit.contain,
        ),
      ));
    }

    if (watermarkText != null && watermarkText.trim().isNotEmpty) {
      children.add(pw.Positioned.fill(
        child: pw.Center(
          child: pw.Transform.rotate(
            angle: -0.55,
            child: pw.Opacity(
              opacity: options.watermarkOpacity.clamp(0.03, 0.5),
              child: pw.Text(
                _safeInline(watermarkText),
                style: pw.TextStyle(
                  fontSize: 36,
                  fontWeight: pw.FontWeight.bold,
                  color: pw_pdf.PdfColors.grey600,
                ),
              ),
            ),
          ),
        ),
      ));
    }

    return pw.Stack(children: children);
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
