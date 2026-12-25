import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/ppt_models.dart';

/// Pure-Dart 16:9 landscape presentation deck PDF builder.
///
/// Every slide becomes one landscape page (16:9) with the theme's background
/// color, kicker, title, subtitle, bullets, metric cards, overlay text and
/// footer. When [includeNotes] is true and a slide has speaker notes, a
/// dedicated notes page is appended after that slide.
class PptDeckPdf {
  const PptDeckPdf._();

  /// 16:9 landscape page format (960 x 540 pt).
  static const PdfPageFormat slideFormat = PdfPageFormat(960, 540);

  static const Map<SlideThemeVariant, _DeckPalette> _palettes = {
    SlideThemeVariant.indigo: _DeckPalette(
      bg: PdfColor.fromInt(0xFF1E1B4B),
      accent: PdfColor.fromInt(0xFF818CF8),
      text: PdfColor.fromInt(0xFFF8FAFC),
      muted: PdfColor.fromInt(0xFFCBD5E1),
    ),
    SlideThemeVariant.slate: _DeckPalette(
      bg: PdfColor.fromInt(0xFF0F172A),
      accent: PdfColor.fromInt(0xFF38BDF8),
      text: PdfColor.fromInt(0xFFF8FAFC),
      muted: PdfColor.fromInt(0xFFCBD5E1),
    ),
    SlideThemeVariant.crimson: _DeckPalette(
      bg: PdfColor.fromInt(0xFF450A0A),
      accent: PdfColor.fromInt(0xFFFB7185),
      text: PdfColor.fromInt(0xFFF8FAFC),
      muted: PdfColor.fromInt(0xFFFECDD3),
    ),
    SlideThemeVariant.emerald: _DeckPalette(
      bg: PdfColor.fromInt(0xFF064E3B),
      accent: PdfColor.fromInt(0xFF34D399),
      text: PdfColor.fromInt(0xFFF8FAFC),
      muted: PdfColor.fromInt(0xFFD1FAE5),
    ),
  };

  static _DeckPalette _paletteOf(SlideThemeVariant variant) =>
      _palettes[variant] ?? _palettes[SlideThemeVariant.indigo]!;

  static Future<Uint8List> build(
    PptData data, {
    bool includeNotes = true,
    String? title,
  }) async {
    final doc = pw.Document(
      title: title ?? data.themeName,
      creator: 'Fily Offline Studio',
    );

    for (var i = 0; i < data.slides.length; i++) {
      final slide = data.slides[i];
      final palette = _paletteOf(slide.themeVariant);
      doc.addPage(
        pw.Page(
          pageFormat: slideFormat,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Container(
            color: palette.bg,
            padding: const pw.EdgeInsets.fromLTRB(48, 38, 48, 30),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (slide.kicker.trim().isNotEmpty) ...[
                  pw.Text(
                    slide.kicker.trim().toUpperCase(),
                    style: pw.TextStyle(
                      color: palette.accent,
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                ],
                pw.Text(
                  slide.title,
                  style: pw.TextStyle(
                    color: palette.text,
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (slide.subtitle != null && slide.subtitle!.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 8),
                  pw.Text(
                    slide.subtitle!,
                    style: pw.TextStyle(color: palette.muted, fontSize: 15),
                  ),
                ],
                pw.SizedBox(height: 18),
                pw.Expanded(
                  child: _slideBody(slide, palette),
                ),
                pw.Divider(color: _alpha(palette.muted, 0.25), height: 16),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      slide.footerLeft,
                      style: pw.TextStyle(color: palette.muted, fontSize: 9.5),
                    ),
                    pw.Text(
                      slide.footerRight.isNotEmpty
                          ? '${slide.footerRight}  |  ${i + 1} / ${data.slides.length}'
                          : '${i + 1} / ${data.slides.length}',
                      style: pw.TextStyle(color: palette.muted, fontSize: 9.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      if (includeNotes && slide.speakerNotes.trim().isNotEmpty) {
        doc.addPage(
          pw.Page(
            pageFormat: slideFormat,
            margin: const pw.EdgeInsets.all(48),
            build: (_) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Speaker Notes — Slide ${i + 1}',
                  style: pw.TextStyle(
                    color: PdfColors.grey900,
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  slide.title,
                  style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 12),
                ),
                pw.SizedBox(height: 16),
                pw.Expanded(
                  child: pw.Text(
                    slide.speakerNotes,
                    style: const pw.TextStyle(
                      color: PdfColors.grey900,
                      fontSize: 13,
                      lineSpacing: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    return doc.save();
  }

  static pw.Widget _slideBody(PresentationSlide slide, _DeckPalette palette) {
    final bullets = slide.bullets ?? const <String>[];
    final secondary = slide.secondaryBullets ?? const <String>[];
    final metrics = slide.metrics ?? const <SlideMetric>[];
    final overlays = slide.shapes ?? const <SlideOverlayElement>[];
    final overlayTexts = overlays
        .map((o) => o.text?.trim() ?? '')
        .where((t) => t.isNotEmpty)
        .toList();

    final left = <pw.Widget>[
      if (bullets.isNotEmpty || secondary.isNotEmpty)
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final b in bullets)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('•  ',
                        style: pw.TextStyle(
                            color: palette.accent,
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold)),
                    pw.Expanded(
                      child: pw.Text(
                        b,
                        style: pw.TextStyle(color: palette.text, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            for (final b in secondary)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4, left: 12),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('–  ',
                        style: pw.TextStyle(color: palette.muted, fontSize: 12)),
                    pw.Expanded(
                      child: pw.Text(
                        b,
                        style: pw.TextStyle(color: palette.muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
    ];

    if (left.isEmpty && metrics.isEmpty && overlayTexts.isEmpty) {
      return pw.SizedBox.shrink();
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (left.isNotEmpty) ...left,
        if (metrics.isNotEmpty) ...[
          if (left.isNotEmpty) pw.SizedBox(height: 10),
          pw.Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final m in metrics)
                pw.Container(
                  width: 190,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: _alpha(palette.text, 0.06),
                    borderRadius: pw.BorderRadius.circular(10),
                    border: pw.Border.all(
                      color: _alpha(m.accent == true ? palette.accent : palette.muted, 0.35),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        m.label,
                        style: pw.TextStyle(color: palette.muted, fontSize: 9.5),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        m.value,
                        style: pw.TextStyle(
                          color: m.accent == true ? palette.accent : palette.text,
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (m.delta.trim().isNotEmpty)
                        pw.Text(
                          m.delta,
                          style: pw.TextStyle(color: palette.muted, fontSize: 9.5),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        if (overlayTexts.isNotEmpty) ...[
          if (left.isNotEmpty || metrics.isNotEmpty) pw.SizedBox(height: 10),
          for (final t in overlayTexts)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(
                t,
                style: pw.TextStyle(
                  color: palette.accent,
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

PdfColor _alpha(PdfColor c, double a) => PdfColor(c.red, c.green, c.blue, a);

class _DeckPalette {
  const _DeckPalette({
    required this.bg,
    required this.accent,
    required this.text,
    required this.muted,
  });

  final PdfColor bg;
  final PdfColor accent;
  final PdfColor text;
  final PdfColor muted;
}
