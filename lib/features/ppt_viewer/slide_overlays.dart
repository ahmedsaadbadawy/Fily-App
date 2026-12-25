import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/models/ppt_models.dart';
import '../../core/theme/fily_colors.dart';
import 'slide_theme.dart';

/// Logical 16:9 canvas size used by slides, overlays and ink.
const Size kSlideLogicalSize = Size(960, 540);

/// Parses CSS-like slide colors: `#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA`
/// (the web canvas writes alpha as a trailing pair, e.g. `#818CF824`),
/// `rgb(r,g,b)` and `rgba(r,g,b,a)`.
Color parseSlideColor(String? raw, {Color fallback = Colors.white}) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return fallback;

  if (value.startsWith('#')) {
    var hex = value.substring(1);
    if (hex.length == 3 || hex.length == 4) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    final parsed = int.tryParse(hex, radix: 16);
    if (parsed == null) return fallback;
    if (hex.length == 6) return Color(0xFF000000 | parsed);
    if (hex.length == 8) {
      final rgb = parsed >> 8;
      final alpha = parsed & 0xFF;
      return Color((alpha << 24) | rgb);
    }
    return fallback;
  }

  final match =
      RegExp(r'^rgba?\(([^)]+)\)$', caseSensitive: false).firstMatch(value);
  if (match != null) {
    final parts = match.group(1)!.split(',').map((p) => p.trim()).toList();
    if (parts.length >= 3) {
      int channel(String part) =>
          (double.tryParse(part) ?? 0).clamp(0, 255).round();
      final r = channel(parts[0]);
      final g = channel(parts[1]);
      final b = channel(parts[2]);
      final alpha = parts.length >= 4
          ? (((double.tryParse(parts[3]) ?? 1).clamp(0, 1)) * 255).round()
          : 255;
      return Color.fromARGB(alpha, r, g, b);
    }
  }

  return switch (value.toLowerCase()) {
    'white' => Colors.white,
    'black' => Colors.black,
    'transparent' => Colors.transparent,
    'red' => FilyColors.error,
    _ => fallback,
  };
}

Uint8List? _decodeDataUrl(String? url) {
  if (url == null) return null;
  final comma = url.indexOf(',');
  if (comma < 0) return null;
  try {
    return base64Decode(url.substring(comma + 1));
  } catch (_) {
    return null;
  }
}

/// Visual renderers for slide overlays (callout, badge, rect, circle, arrow,
/// image), positioned in slide-percentage coordinates.
abstract final class SlideOverlays {
  /// Non-interactive overlay placed inside a 16:9 slide [Stack].
  static Widget build(SlideOverlayKind kind, SlideOverlayElement overlay) {
    final widthPct = overlay.widthPct.clamp(1.0, 100.0).toDouble();
    final heightPct = (overlay.heightPct ?? 14).clamp(1.0, 100.0).toDouble();
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final left = constraints.maxWidth * overlay.x / 100;
            final top = constraints.maxHeight * overlay.y / 100;
            final width = constraints.maxWidth * widthPct / 100;
            final height = constraints.maxHeight * heightPct / 100;
            return Stack(
              children: [
                Positioned(
                  left: left,
                  top: top,
                  width: width,
                  height: height,
                  child: content(overlay, kind: kind),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Inner visual content without positional wrapper, used by both the
  /// read-only overlay and the interactive editor layer.
  static Widget content(SlideOverlayElement overlay,
      {SlideOverlayKind? kind}) {
    final resolvedKind = kind ?? overlay.kind;
    final accent = parseSlideColor(overlay.color, fallback: FilyColors.accent);
    final body = switch (resolvedKind) {
      SlideOverlayKind.callout => _callout(overlay, accent),
      SlideOverlayKind.badge => _badge(overlay, accent),
      SlideOverlayKind.rect => _rect(overlay, accent),
      SlideOverlayKind.circle => _circle(overlay, accent),
      SlideOverlayKind.arrow => _arrow(accent),
      SlideOverlayKind.image => _image(overlay, accent),
    };
    final scale = (overlay.scale ?? 1).clamp(0.2, 4.0).toDouble();
    final angle = (overlay.rotationDeg ?? 0) * math.pi / 180;
    return Transform.rotate(
      angle: angle,
      child: Transform.scale(scale: scale, child: body),
    );
  }

  static Widget _callout(SlideOverlayElement overlay, Color accent) {
    final fill =
        parseSlideColor(overlay.fillColor, fallback: const Color(0xEBFFFFFF));
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        overlay.text ?? '',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: accent,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }

  static Widget _badge(SlideOverlayElement overlay, Color accent) {
    final fill = parseSlideColor(overlay.fillColor, fallback: accent);
    final fg = parseSlideColor(overlay.color, fallback: Colors.white);
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        (overlay.text ?? '').toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  static Widget _rect(SlideOverlayElement overlay, Color accent) {
    final fill = parseSlideColor(
      overlay.fillColor,
      fallback: accent.withValues(alpha: 0.14),
    );
    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
    );
  }

  static Widget _circle(SlideOverlayElement overlay, Color accent) {
    final fill = parseSlideColor(
      overlay.fillColor,
      fallback: accent.withValues(alpha: 0.14),
    );
    return Container(
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: accent.withValues(alpha: 0.6), width: 2),
      ),
    );
  }

  static Widget _arrow(Color accent) {
    return CustomPaint(
      painter: _ArrowPainter(color: accent),
      size: Size.infinite,
    );
  }

  static Widget _image(SlideOverlayElement overlay, Color accent) {
    final bytes = _decodeDataUrl(overlay.imageDataUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: bytes == null
          ? Container(
              color: accent.withValues(alpha: 0.14),
              alignment: Alignment.center,
              child: Icon(Icons.image_outlined, color: accent, size: 30),
            )
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => Container(
                color: accent.withValues(alpha: 0.14),
                alignment: Alignment.center,
                child: Icon(Icons.broken_image_outlined,
                    color: accent, size: 30),
              ),
            ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final cy = size.height / 2;
    final headStart = size.width * 0.62;
    final headH = size.height * 0.48;
    final stemH = size.height * 0.16;
    final path = Path()
      ..moveTo(0, cy - stemH)
      ..lineTo(headStart, cy - stemH)
      ..lineTo(headStart, cy - headH)
      ..lineTo(size.width, cy)
      ..lineTo(headStart, cy + headH)
      ..lineTo(headStart, cy + stemH)
      ..lineTo(0, cy + stemH)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Four visual slide layouts: cover, bullets, metrics and split.
///
/// Callers wrap [build] in a `SizedBox(960, 540)` + `FittedBox` (or any
/// 16:9 box) so text scales crisply like a presentation canvas.
abstract final class SlideLayouts {
  static Widget build(SlideLayoutKind kind, PresentationSlide slide) {
    final palette = SlideTheme.of(slide.themeVariant);
    return ColoredBox(
      color: palette.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(46, 34, 46, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _body(kind, slide, palette)),
            const SizedBox(height: 8),
            Container(height: 1, color: palette.muted.withValues(alpha: 0.22)),
            const SizedBox(height: 8),
            _footer(slide, palette),
          ],
        ),
      ),
    );
  }

  static Widget _body(
    SlideLayoutKind kind,
    PresentationSlide slide,
    SlidePalette palette,
  ) {
    return switch (kind) {
      SlideLayoutKind.cover => _cover(slide, palette),
      SlideLayoutKind.bullets => _bullets(slide, palette),
      SlideLayoutKind.metrics => _metrics(slide, palette),
      SlideLayoutKind.split => _split(slide, palette),
    };
  }

  static Widget _kicker(String text, SlidePalette palette) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.trim().toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: palette.accent,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  static Widget _title(String text, SlidePalette palette,
      {double size = 32, TextAlign align = TextAlign.left}) {
    return Text(
      text,
      textAlign: align,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: palette.text,
        fontSize: size,
        fontWeight: FontWeight.w800,
        height: 1.12,
      ),
    );
  }

  static Widget _subtitle(String? text, SlidePalette palette,
      {TextAlign align = TextAlign.left}) {
    if (text == null || text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        textAlign: align,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: palette.muted,
          fontSize: 16,
          height: 1.35,
        ),
      ),
    );
  }

  static Widget _bulletsList(
    List<String> items,
    SlidePalette palette, {
    required Color glyphColor,
    Color? textColor,
    double fontSize = 16,
    bool dash = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: dash
                      ? Text(
                          '–',
                          style: TextStyle(
                            color: glyphColor,
                            fontSize: fontSize,
                            height: 1,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: glyphColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor ?? palette.text,
                      fontSize: fontSize,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static Widget _metricWrap(
    List<SlideMetric> metrics,
    SlidePalette palette, {
    double cardWidth = 250,
  }) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final metric in metrics)
          Container(
            width: cardWidth,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (metric.accent == true
                        ? palette.accent
                        : palette.muted)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: palette.muted, fontSize: 11),
                ),
                const SizedBox(height: 3),
                Text(
                  metric.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: metric.accent == true
                        ? palette.accent
                        : palette.text,
                    fontSize: 24 * (metric.scale ?? 1).clamp(0.75, 1.5),
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                if (metric.delta.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      metric.delta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: palette.muted, fontSize: 10.5),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  static Widget _cover(PresentationSlide slide, SlidePalette palette) {
    final bullets = slide.bullets ?? const <String>[];
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _kicker(slide.kicker, palette),
        _title(slide.title, palette, size: 42, align: TextAlign.center),
        _subtitle(slide.subtitle, palette, align: TextAlign.center),
        if (bullets.isNotEmpty)
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: _bulletsList(
                  bullets,
                  palette,
                  glyphColor: palette.accent,
                  fontSize: 14,
                ),
              ),
            ),
          ),
      ],
    );
  }

  static Widget _bullets(PresentationSlide slide, SlidePalette palette) {
    final bullets = slide.bullets ?? const <String>[];
    final secondary = slide.secondaryBullets ?? const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kicker(slide.kicker, palette),
        _title(slide.title, palette),
        _subtitle(slide.subtitle, palette),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bullets.isEmpty && secondary.isEmpty)
                  Text(
                    'Add bullet points to this slide',
                    style: TextStyle(color: palette.muted, fontSize: 14),
                  ),
                _bulletsList(bullets, palette, glyphColor: palette.accent),
                if (secondary.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: _bulletsList(
                      secondary,
                      palette,
                      glyphColor: palette.muted,
                      textColor: palette.muted,
                      fontSize: 13,
                      dash: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _metrics(PresentationSlide slide, SlidePalette palette) {
    final metrics = slide.metrics ?? const <SlideMetric>[];
    final bullets = slide.bullets ?? const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kicker(slide.kicker, palette),
        _title(slide.title, palette),
        _subtitle(slide.subtitle, palette),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (metrics.isEmpty)
                  Text(
                    'Add metric cards to highlight key numbers',
                    style: TextStyle(color: palette.muted, fontSize: 14),
                  )
                else
                  _metricWrap(metrics, palette),
                if (bullets.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _bulletsList(
                    bullets,
                    palette,
                    glyphColor: palette.accent,
                    fontSize: 14,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _split(PresentationSlide slide, SlidePalette palette) {
    final bullets = slide.bullets ?? const <String>[];
    final secondary = slide.secondaryBullets ?? const <String>[];
    final metrics = slide.metrics ?? const <SlideMetric>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kicker(slide.kicker, palette),
        _title(slide.title, palette),
        _subtitle(slide.subtitle, palette),
        const SizedBox(height: 14),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: _bulletsList(
                    bullets,
                    palette,
                    glyphColor: palette.accent,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _bulletsList(
                        secondary,
                        palette,
                        glyphColor: palette.muted,
                        textColor: palette.muted,
                        fontSize: 13,
                        dash: true,
                      ),
                      if (metrics.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _metricWrap(metrics, palette, cardWidth: 190),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _footer(PresentationSlide slide, SlidePalette palette) {
    if (slide.footerLeft.trim().isEmpty && slide.footerRight.trim().isEmpty) {
      return const SizedBox(height: 12);
    }
    final style = TextStyle(
      color: palette.muted,
      fontSize: 10.5,
      letterSpacing: 0.2,
    );
    return SizedBox(
      height: 14,
      child: Row(
        children: [
          Expanded(
            child: Text(
              slide.footerLeft,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (slide.footerLeft.trim().isNotEmpty &&
              slide.footerRight.trim().isNotEmpty)
            const SizedBox(width: 16),
          Flexible(
            child: Text(
              slide.footerRight,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ink stroke painters. Coordinates are stored in 0..100 slide percentages so
/// the same strokes render identically on thumbnails, the editor and the
/// fullscreen presenter.
abstract final class InkStrokes {
  /// Paints one stroke whose [points] use 0..100 normalized coordinates.
  static Widget painter(List<Offset> points, Color color) {
    return CustomPaint(
      painter: InkStrokePainter(points: points, color: color),
      size: Size.infinite,
    );
  }

  /// Paints every stored [strokes] entry plus an optional in-progress stroke.
  static Widget layer(
    List<InkStroke> strokes, {
    List<Offset>? activeStroke,
    Color activeColor = const Color(0xFFFACC15),
  }) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _InkLayerPainter(
          strokes: strokes,
          activeStroke: activeStroke,
          activeColor: activeColor,
        ),
        size: Size.infinite,
      ),
    );
  }
}

List<Offset> inkStrokePoints(InkStroke stroke) => [
      for (final p in stroke.points) Offset(p.x, p.y),
    ];

class InkStrokePainter extends CustomPainter {
  const InkStrokePainter({required this.points, required this.color});

  final List<Offset> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintInkStroke(canvas, size, points, color);
  }

  @override
  bool shouldRepaint(covariant InkStrokePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.points.length != points.length ||
      oldDelegate.points != points;
}

void paintInkStroke(
  Canvas canvas,
  Size size,
  List<Offset> points,
  Color color,
) {
  if (points.isEmpty || size.width <= 0 || size.height <= 0) return;
  final scaleX = size.width / 100;
  final scaleY = size.height / 100;
  final first = Offset(points.first.dx * scaleX, points.first.dy * scaleY);
  if (points.length == 1) {
    canvas.drawCircle(
      first,
      2.2,
      Paint()..color = color,
    );
    return;
  }
  final path = Path()..moveTo(first.dx, first.dy);
  for (var i = 1; i < points.length; i++) {
    final p = Offset(points[i].dx * scaleX, points[i].dy * scaleY);
    path.lineTo(p.dx, p.dy);
  }
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;
  canvas.drawPath(path, paint);
}

class _InkLayerPainter extends CustomPainter {
  const _InkLayerPainter({
    required this.strokes,
    required this.activeStroke,
    required this.activeColor,
  });

  final List<InkStroke> strokes;
  final List<Offset>? activeStroke;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      paintInkStroke(
        canvas,
        size,
        inkStrokePoints(stroke),
        parseSlideColor(stroke.color, fallback: Colors.white),
      );
    }
    final active = activeStroke;
    if (active != null && active.isNotEmpty) {
      paintInkStroke(canvas, size, active, activeColor);
    }
  }

  @override
  bool shouldRepaint(covariant _InkLayerPainter oldDelegate) =>
      oldDelegate.strokes != strokes ||
      oldDelegate.activeStroke != activeStroke ||
      oldDelegate.activeColor != activeColor;
}
