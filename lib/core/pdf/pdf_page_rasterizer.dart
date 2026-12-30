import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../models/pdf_models.dart';

/// Pure-Dart page rasterizer used for rasterized PDF export and
/// PDF → PNG/JPEG/WebP conversion.
///
/// It renders [PdfPageContent] (structured sections, overlays, redaction
/// boxes, optional background snapshot / embedded image, and watermark) onto
/// an in-memory RGBA canvas with `package:image`. Glyphs are restricted to
/// the built-in Arial bitmap font (non-ASCII replaced with `?`), matching the
/// web export's Helvetica-safe text path.
abstract final class PdfPageRasterizer {
  static const int defaultWidth = 612;

  /// Web `buildCleanPdfBinary` page height calculation.
  static double pageHeightFor(PdfPageContent page, {double width = 612}) {
    final w = page.pageWidth;
    final h = page.pageHeight;
    if (w != null && h != null && w > 0 && h > 0) {
      return (h / w * width).roundToDouble();
    }
    return 792;
  }

  static String _safeAscii(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune == 0x0a) {
        buffer.write('\n');
      } else if (rune >= 0x20 && rune <= 0x7e) {
        buffer.writeCharCode(rune);
      } else {
        buffer.write('?');
      }
    }
    return buffer.toString();
  }

  static String _safeInline(String input) =>
      _safeAscii(input).replaceAll(RegExp(r'\s+'), ' ').trim();

  static List<String> _wrapLines(String text, int maxChars) {
    final out = <String>[];
    for (final rawPara in text.split('\n')) {
      final para = rawPara.trimRight();
      if (para.trim().isEmpty) {
        out.add('');
        continue;
      }
      final words = para.trim().split(RegExp(r'\s+'));
      var line = '';
      for (final word in words) {
        final candidate = line.isEmpty ? word : '$line $word';
        if (candidate.length > maxChars && line.isNotEmpty) {
          out.add(line);
          line = word;
        } else {
          line = candidate;
        }
      }
      if (line.isNotEmpty) out.add(line);
    }
    return out;
  }

  static Uint8List? _decodeDataUrl(String? dataUrl) {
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

  static void _drawImageContained(
    img.Image canvas,
    img.Image source, {
    required int margin,
  }) {
    final availW = math.max(1, canvas.width - margin * 2);
    final availH = math.max(1, canvas.height - margin * 2);
    final ratio = math.min(availW / source.width, availH / source.height);
    final drawW = math.max(1, (source.width * ratio).round());
    final drawH = math.max(1, (source.height * ratio).round());
    final resized = (drawW == source.width && drawH == source.height)
        ? source
        : img.copyResize(
            source,
            width: drawW,
            height: drawH,
            interpolation: img.Interpolation.linear,
          );
    final x = ((canvas.width - drawW) / 2).round();
    final y = ((canvas.height - drawH) / 2).round();
    img.compositeImage(canvas, resized, dstX: x, dstY: y);
  }

  static void _drawWatermark(
    img.Image canvas,
    String text,
    double opacity,
  ) {
    final safe = _safeInline(text);
    if (safe.isEmpty) return;
    final alpha = (opacity.clamp(0.03, 0.5) * 255).round();
    final color = img.ColorRgba8(100, 116, 139, alpha);

    // Draw horizontally onto a transparent strip, rotate, then composite in
    // the center of the page so the watermark reads diagonally like web.
    final font = safe.length > 26 ? img.arial24 : img.arial48;
    final charWidth = font == img.arial48 ? 24 : 13;
    final stripW = math.min(
      math.max(canvas.width * 2, 200),
      math.max(120, safe.length * charWidth + 24),
    );
    final strip = img.Image(width: stripW, height: 84, numChannels: 4);
    img.fill(strip, color: img.ColorRgba8(0, 0, 0, 0));
    img.drawString(
      strip,
      safe,
      font: font,
      x: 12,
      y: 18,
      color: color,
    );
    final rotated = img.copyRotate(
      strip,
      angle: -24,
      interpolation: img.Interpolation.linear,
    );
    final dstX = ((canvas.width - rotated.width) / 2).round();
    final dstY = ((canvas.height - rotated.height) / 2).round();
    img.compositeImage(
      canvas,
      rotated,
      dstX: dstX,
      dstY: dstY,
      blend: img.BlendMode.alpha,
    );
  }

  /// Renders [page] of [pdf] to an image of width [width] (default 612).
  static img.Image renderPage(
    PdfData pdf,
    PdfPageContent page, {
    String? watermarkText,
    double watermarkOpacity = 0.35,
    int width = defaultWidth,
    double? jpegQuality,
  }) {
    final outW = width < 64 ? 64 : width;
    final outH = math.max(
      64,
      pageHeightFor(page, width: outW.toDouble()).round(),
    );
    final canvas = img.Image(width: outW, height: outH, numChannels: 4);
    img.fill(canvas, color: img.ColorRgba8(255, 255, 255, 255));

    final pageImageBytes = _decodeDataUrl(page.pageImageDataUrl);
    if (pageImageBytes != null) {
      final decoded = img.decodeImage(pageImageBytes);
      if (decoded != null) {
        _drawImageContained(
          canvas,
          decoded,
          margin: math.min(outW, outH) ~/ 24,
        );
      }
    }

    const pad = 42;
    final greyHeader = img.ColorRgba8(89, 102, 122, 255);
    final greyLine = img.ColorRgba8(217, 224, 235, 255);
    final darkHeading = img.ColorRgba8(15, 23, 42, 255);
    final bodyColor = img.ColorRgba8(51, 64, 84, 255);
    final footerColor = img.ColorRgba8(140, 153, 173, 255);

    final scale = outW / 612.0;
    final headerFont = img.arial14;
    final headingFont = img.arial24;
    final bodyFont = img.arial14;

    // Header
    img.drawString(
      canvas,
      _safeInline(page.headerLeft),
      font: headerFont,
      x: pad,
      y: (16 * scale).round(),
      color: greyHeader,
    );
    img.drawString(
      canvas,
      _safeInline(page.headerRight),
      font: headerFont,
      rightJustify: true,
      x: outW - pad,
      y: (16 * scale).round(),
      color: greyHeader,
    );
    final headerLineY = (46 * scale).round();
    img.fillRect(
      canvas,
      x1: pad,
      y1: headerLineY,
      x2: outW - pad,
      y2: headerLineY,
      color: greyLine,
    );

    // Sections
    var cursorY = (64 * scale).round();
    final bottomLimit = outH - (60 * scale).round();
    final maxChars = math.max(20, ((outW - pad * 2) / 7.6).floor());
    final lineStep = (19 * scale).round().clamp(10, 40);
    final headingStep = (30 * scale).round().clamp(14, 60);

    if (page.sections.isNotEmpty || pageImageBytes == null) {
      for (final sec in page.sections) {
        if (cursorY > bottomLimit - headingStep) break;
        final heading = _safeInline(sec.heading);
        if (heading.isNotEmpty) {
          img.drawString(
            canvas,
            heading.length > 88 ? heading.substring(0, 88) : heading,
            font: headingFont,
            x: pad,
            y: cursorY,
            color: darkHeading,
          );
          cursorY += headingStep;
        }
        final lines = _wrapLines(_safeAscii(sec.body), maxChars);
        for (final line in lines) {
          if (cursorY > bottomLimit) break;
          if (line.isNotEmpty) {
            img.drawString(
              canvas,
              line,
              font: bodyFont,
              x: pad,
              y: cursorY,
              color: bodyColor,
            );
          }
          cursorY += lineStep;
        }
        cursorY += (10 * scale).round();
      }
    }

    // Redaction boxes (percentages of page).
    for (final rb in page.redactionBoxes ?? const <PdfRedactionBox>[]) {
      final x1 = ((rb.x / 100) * outW).round().clamp(0, outW - 1);
      final y1 = ((rb.y / 100) * outH).round().clamp(0, outH - 1);
      final x2 = (((rb.x + rb.w) / 100) * outW)
          .round()
          .clamp(x1, outW - 1);
      final y2 = (((rb.y + rb.h) / 100) * outH)
          .round()
          .clamp(y1, outH - 1);
      img.fillRect(
        canvas,
        x1: x1,
        y1: y1,
        x2: x2,
        y2: y2,
        color: img.ColorRgba8(0, 0, 0, 255),
      );
    }

    // Stamps / text boxes / signatures / shapes.
    for (final st in pdf.stamps.where((s) => s.page == page.pageNumber)) {
      final scaleFactor = (st.scale ?? 1).clamp(0.5, 3.0);
      final x = ((st.x / 100) * (outW - 52) + 20).round();
      final y = (outH - 32 - (st.y / 100) * (outH - 92)).round();
      img.drawString(
        canvas,
        _safeInline(st.label),
        font: headerFont,
        x: x,
        y: y,
        color: img.ColorRgba8(209, 46, 46, 255),
      );
      // subtle stamp outline
      final w = (96 * scaleFactor).round();
      final h = (20 * scaleFactor).round();
      img.fillRect(
        canvas,
        x1: x - 4,
        y1: y - 2,
        x2: x + w,
        y2: y - 2,
        color: img.ColorRgba8(209, 46, 46, 180),
      );
      img.fillRect(
        canvas,
        x1: x - 4,
        y1: y + h,
        x2: x + w,
        y2: y + h,
        color: img.ColorRgba8(209, 46, 46, 180),
      );
    }

    for (final tb in pdf.textBoxes.where((t) => t.page == page.pageNumber)) {
      final scaleFactor = (tb.scale ?? 1).clamp(0.5, 3.0);
      final x = ((tb.x / 100) * (outW - 72) + 24).round();
      final y = (outH - 32 - (tb.y / 100) * (outH - 92)).round();
      final text = _safeInline(tb.text);
      img.drawString(
        canvas,
        text.length > 96 ? text.substring(0, 96) : text,
        font: headerFont,
        x: x,
        y: y,
        color: img.ColorRgba8(36, 97, 235, 255),
      );
      if (scaleFactor < 0) continue;
    }

    var sigY = math.max(70, cursorY - 12);
    for (final sig in pdf.signatures.where((s) => s.page == page.pageNumber)) {
      final hasPos = sig.x != null && sig.y != null;
      final sx = hasPos ? ((sig.x! / 100) * (outW - 110) + 24).round() : 42;
      final sy = hasPos
          ? (outH - 42 - ((sig.y! / 100) * (outH - 110))).round()
          : sigY;
      final label = 'Signed by ${_safeInline(sig.signerName)} · '
          '${_safeInline(sig.signedAt)}';
      img.drawString(
        canvas,
        label,
        font: headerFont,
        x: sx,
        y: sy,
        color: img.ColorRgba8(20, 128, 61, 255),
      );
      if (!hasPos) sigY -= 16;
    }

    for (final sh in (pdf.shapes ?? const <PdfShapeOverlay>[])
        .where((s) => s.page == page.pageNumber)) {
      final sx = ((sh.x / 100) * outW).round();
      final sw = math.max(12, ((sh.widthPct / 100) * outW).round());
      final shH = math.max(10, ((sh.heightPct / 100) * outH).round());
      final sy = (outH - (sh.y / 100) * outH - shH).round();
      final x2 = (sx + sw).clamp(sx, outW - 1);
      final y2 = (sy + shH).clamp(sy, outH - 1);
      if (sh.kind == PdfShapeKind.highlightBox) {
        img.fillRect(
          canvas,
          x1: sx.clamp(0, outW - 1),
          y1: sy.clamp(0, outH - 1),
          x2: x2,
          y2: y2,
          color: img.ColorRgba8(250, 204, 21, 90),
        );
      } else if (sh.kind == PdfShapeKind.rect) {
        img.fillRect(
          canvas,
          x1: sx.clamp(0, outW - 1),
          y1: sy.clamp(0, outH - 1),
          x2: x2,
          y2: y2,
          color: img.ColorRgba8(36, 97, 235, 255),
        );
      } else {
        final lineY = (sy + shH ~/ 2).clamp(0, outH - 1);
        img.fillRect(
          canvas,
          x1: sx.clamp(0, outW - 1),
          y1: lineY,
          x2: x2,
          y2: lineY,
          color: img.ColorRgba8(36, 97, 235, 255),
        );
      }
    }

    for (final ov in (pdf.images ?? const <PdfImageOverlay>[])
        .where((im) => im.page == page.pageNumber)) {
      final bytes = _decodeDataUrl(ov.dataUrl);
      if (bytes == null) continue;
      final decoded = img.decodeImage(bytes);
      if (decoded == null) continue;
      final imScale = (ov.scale ?? 1).clamp(0.3, 3.0);
      final drawW = math.max(24, ((ov.widthPct / 100) * outW * imScale).round());
      final drawH = math.max(
        1,
        (decoded.height / math.max(1, decoded.width) * drawW).round(),
      );
      final resized = img.copyResize(
        decoded,
        width: drawW,
        height: drawH,
        interpolation: img.Interpolation.linear,
      );
      final ix = ((ov.x / 100) * outW).round();
      final iy = (outH - (ov.y / 100) * outH - drawH).round();
      img.compositeImage(canvas, resized, dstX: ix, dstY: iy);
    }

    // Footer
    img.drawString(
      canvas,
      _safeInline(
        page.footerText ?? 'Page ${page.pageNumber} · Clean Export',
      ),
      font: headerFont,
      x: pad,
      y: outH - (26 * scale).round(),
      color: footerColor,
    );

    if (watermarkText != null && watermarkText.trim().isNotEmpty) {
      _drawWatermark(canvas, watermarkText, watermarkOpacity);
    }

    return canvas;
  }

  /// Renders [page] and returns encoded PNG bytes.
  static Uint8List renderPagePng(
    PdfData pdf,
    PdfPageContent page, {
    String? watermarkText,
    double watermarkOpacity = 0.35,
    int width = defaultWidth,
  }) {
    final image = renderPage(
      pdf,
      page,
      watermarkText: watermarkText,
      watermarkOpacity: watermarkOpacity,
      width: width,
    );
    return Uint8List.fromList(img.encodePng(image));
  }

  /// Renders [page] and returns encoded JPEG bytes.
  static Uint8List renderPageJpeg(
    PdfData pdf,
    PdfPageContent page, {
    String? watermarkText,
    double watermarkOpacity = 0.35,
    int width = defaultWidth,
    double quality = 0.9,
  }) {
    final image = renderPage(
      pdf,
      page,
      watermarkText: watermarkText,
      watermarkOpacity: watermarkOpacity,
      width: width,
    );
    final q = (quality.clamp(0.1, 1.0) * 100).round();
    return Uint8List.fromList(img.encodeJpg(image, quality: q));
  }

  /// Renders [page] and returns encoded WebP bytes.
  static Uint8List renderPageWebp(
    PdfData pdf,
    PdfPageContent page, {
    String? watermarkText,
    double watermarkOpacity = 0.35,
    int width = defaultWidth,
    double quality = 0.92,
  }) {
    final image = renderPage(
      pdf,
      page,
      watermarkText: watermarkText,
      watermarkOpacity: watermarkOpacity,
      width: width,
    );
    final q = (quality.clamp(0.1, 1.0) * 100).round();
    return Uint8List.fromList(
      img.encodeWebP(image, lossless: false, quality: q),
    );
  }
}
