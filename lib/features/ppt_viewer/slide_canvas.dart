import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/ppt_models.dart';
import '../../core/theme/fily_typography.dart';
import 'ppt_viewer_cubit.dart';
import 'slide_overlays.dart';
import 'slide_theme.dart';

/// Interactive 16:9 slide canvas with inline editing of every text field,
/// bullet editors, metric cards, draggable overlays and per-slide ink.
class SlideCanvas extends StatefulWidget {
  const SlideCanvas({super.key});

  @override
  State<SlideCanvas> createState() => _SlideCanvasState();
}

class _SlideCanvasState extends State<SlideCanvas> {
  final GlobalKey _canvasKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<PptViewerCubit, PptViewerState>(
      builder: (context, state) {
        final cubit = context.read<PptViewerCubit>();
        final ppt = state.pptData;
        if (ppt == null) {
          return Center(
            child: Text(
              'No presentation loaded',
              style: FilyTypography.body(
                context,
                size: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
          );
        }
        if (ppt.slides.isEmpty) {
          return Center(
            child: Text(
              'No slides yet. Add a slide from the filmstrip.',
              textAlign: TextAlign.center,
              style: FilyTypography.body(
                context,
                size: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
          );
        }
        final index =
            state.currentSlide.clamp(0, ppt.slides.length - 1).toInt();
        final slide = ppt.slides[index];
        final palette = SlideTheme.of(slide.themeVariant);

        return LayoutBuilder(
          builder: (context, constraints) {
            if (!constraints.hasBoundedWidth ||
                !constraints.hasBoundedHeight ||
                constraints.maxWidth <= 0 ||
                constraints.maxHeight <= 0) {
              return const SizedBox.shrink();
            }
            final scale = math.min(
              constraints.maxWidth / kSlideLogicalSize.width,
              constraints.maxHeight / kSlideLogicalSize.height,
            );
            if (scale <= 0) return const SizedBox.shrink();
            final width = kSlideLogicalSize.width * scale;
            final height = kSlideLogicalSize.height * scale;

            return Center(
              child: Container(
                width: width,
                height: height,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: SizedBox(
                    width: kSlideLogicalSize.width,
                    height: kSlideLogicalSize.height,
                    child: KeyedSubtree(
                      key: _canvasKey,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: _EditableSlideContent(
                              slide: slide,
                              slideIndex: index,
                              palette: palette,
                            ),
                          ),
                          Positioned.fill(
                            child: InkStrokes.layer(cubit.inkFor(slide)),
                          ),
                          Positioned.fill(
                            child: _OverlayEditorLayer(
                              canvasKey: _canvasKey,
                              slideIndex: index,
                              slide: slide,
                              palette: palette,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

double _scaleOf(double? raw) => (raw ?? 1).clamp(0.75, 1.5).toDouble();

class _EditableSlideContent extends StatelessWidget {
  const _EditableSlideContent({
    required this.slide,
    required this.slideIndex,
    required this.palette,
  });

  final PresentationSlide slide;
  final int slideIndex;
  final SlidePalette palette;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PptViewerCubit>();
    final titleScale = _scaleOf(slide.titleScale);
    final bodyScale = _scaleOf(slide.bodyScale);
    final kind = slide.layout ?? SlideLayoutKind.bullets;

    return ColoredBox(
      color: palette.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(46, 34, 46, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _body(context, cubit, kind, titleScale, bodyScale),
            ),
            const SizedBox(height: 8),
            Container(
              height: 1,
              color: palette.muted.withValues(alpha: 0.22),
            ),
            const SizedBox(height: 7),
            SizedBox(
              height: 20,
              child: Row(
                children: [
                  Expanded(
                    child: _SlideField(
                      key: const ValueKey('slide-footer-left'),
                      value: slide.footerLeft,
                      hint: 'Footer left',
                      onChanged: (v) => cubit.setFooterLeft(slideIndex, v),
                      style: FilyTypography.body(
                        context,
                        size: 10.5,
                        color: palette.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SlideField(
                      key: const ValueKey('slide-footer-right'),
                      value: slide.footerRight,
                      hint: 'Footer right',
                      textAlign: TextAlign.right,
                      onChanged: (v) => cubit.setFooterRight(slideIndex, v),
                      style: FilyTypography.body(
                        context,
                        size: 10.5,
                        color: palette.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    PptViewerCubit cubit,
    SlideLayoutKind kind,
    double titleScale,
    double bodyScale,
  ) {
    return switch (kind) {
      SlideLayoutKind.cover =>
        _cover(context, cubit, titleScale, bodyScale),
      SlideLayoutKind.bullets =>
        _bullets(context, cubit, titleScale, bodyScale),
      SlideLayoutKind.metrics =>
        _metrics(context, cubit, titleScale, bodyScale),
      SlideLayoutKind.split => _split(context, cubit, titleScale, bodyScale),
    };
  }

  Widget _kickerField(
    BuildContext context,
    PptViewerCubit cubit, {
    TextAlign align = TextAlign.left,
  }) {
    return _SlideField(
      key: const ValueKey('slide-kicker'),
      value: slide.kicker,
      hint: 'Kicker',
      textAlign: align,
      onChanged: (v) => cubit.setKicker(slideIndex, v),
      style: FilyTypography.label(
        context,
        size: 11,
        weight: FontWeight.w800,
        color: palette.accent,
      ).copyWith(letterSpacing: 1.5),
    );
  }

  Widget _titleField(
    BuildContext context,
    PptViewerCubit cubit, {
    required double size,
    TextAlign align = TextAlign.left,
  }) {
    return _SlideField(
      key: const ValueKey('slide-title'),
      value: slide.title,
      hint: 'Slide title',
      textAlign: align,
      maxLines: 2,
      onChanged: (v) => cubit.setTitle(slideIndex, v),
      style: FilyTypography.headline(
        context,
        size: size,
        weight: FontWeight.w800,
        color: palette.text,
      ).copyWith(height: 1.14),
    );
  }

  Widget _subtitleField(
    BuildContext context,
    PptViewerCubit cubit, {
    required double size,
    TextAlign align = TextAlign.left,
  }) {
    return _SlideField(
      key: const ValueKey('slide-subtitle'),
      value: slide.subtitle ?? '',
      hint: 'Add subtitle',
      textAlign: align,
      maxLines: 2,
      onChanged: (v) => cubit.setSubtitle(slideIndex, v),
      style: FilyTypography.body(
        context,
        size: size,
        color: palette.muted,
      ).copyWith(height: 1.35),
    );
  }

  Widget _bulletEditor(
    BuildContext context, {
    required bool secondary,
    required double fontSize,
    String? emptyText,
  }) {
    final items = secondary
        ? (slide.secondaryBullets ?? const <String>[])
        : (slide.bullets ?? const <String>[]);
    return _BulletEditor(
      slideIndex: slideIndex,
      bullets: items,
      secondary: secondary,
      palette: palette,
      fontSize: fontSize,
      emptyText: emptyText,
    );
  }

  Widget _cover(
    BuildContext context,
    PptViewerCubit cubit,
    double titleScale,
    double bodyScale,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 760,
          child: _kickerField(context, cubit, align: TextAlign.center),
        ),
        const SizedBox(height: 6),
        _titleField(
          context,
          cubit,
          size: 40 * titleScale,
          align: TextAlign.center,
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 720,
          child: _subtitleField(
            context,
            cubit,
            size: 17 * bodyScale,
            align: TextAlign.center,
          ),
        ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: SingleChildScrollView(
              child: SizedBox(
                width: 720,
                child: _bulletEditor(
                  context,
                  secondary: false,
                  fontSize: 14 * bodyScale,
                  emptyText: 'Add talking points (optional)',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _bullets(
    BuildContext context,
    PptViewerCubit cubit,
    double titleScale,
    double bodyScale,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kickerField(context, cubit),
        const SizedBox(height: 4),
        _titleField(context, cubit, size: 31 * titleScale),
        const SizedBox(height: 4),
        _subtitleField(context, cubit, size: 16 * bodyScale),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _bulletEditor(
                  context,
                  secondary: false,
                  fontSize: 16 * bodyScale,
                  emptyText: 'Add bullet points to this slide',
                ),
                const SizedBox(height: 10),
                _bulletEditor(
                  context,
                  secondary: true,
                  fontSize: 13 * bodyScale,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _metrics(
    BuildContext context,
    PptViewerCubit cubit,
    double titleScale,
    double bodyScale,
  ) {
    final metrics = slide.metrics ?? const <SlideMetric>[];
    final bullets = slide.bullets ?? const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kickerField(context, cubit),
        const SizedBox(height: 4),
        _titleField(context, cubit, size: 31 * titleScale),
        const SizedBox(height: 4),
        _subtitleField(context, cubit, size: 16 * bodyScale),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (metrics.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Add metric cards to highlight key numbers',
                      style: FilyTypography.body(
                        context,
                        size: 13.5,
                        color: palette.muted,
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (var i = 0; i < metrics.length; i++)
                        _MetricCard(
                          key: ValueKey('metric-$i'),
                          slideIndex: slideIndex,
                          metricIndex: i,
                          metric: metrics[i],
                          palette: palette,
                          width: 252,
                        ),
                    ],
                  ),
                const SizedBox(height: 8),
                _MiniTextButton(
                  icon: Icons.add_rounded,
                  label: 'Add metric card',
                  color: palette.accent,
                  onTap: () => cubit.addMetric(slideIndex),
                ),
                if (bullets.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _bulletEditor(
                    context,
                    secondary: false,
                    fontSize: 14 * bodyScale,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _split(
    BuildContext context,
    PptViewerCubit cubit,
    double titleScale,
    double bodyScale,
  ) {
    final metrics = slide.metrics ?? const <SlideMetric>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kickerField(context, cubit),
        const SizedBox(height: 4),
        _titleField(context, cubit, size: 31 * titleScale),
        const SizedBox(height: 4),
        _subtitleField(context, cubit, size: 16 * bodyScale),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: _bulletEditor(
                    context,
                    secondary: false,
                    fontSize: 15 * bodyScale,
                    emptyText: 'Add points for the left column',
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _bulletEditor(
                        context,
                        secondary: true,
                        fontSize: 13 * bodyScale,
                      ),
                      if (metrics.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (var i = 0; i < metrics.length; i++)
                              _MetricCard(
                                key: ValueKey('metric-$i'),
                                slideIndex: slideIndex,
                                metricIndex: i,
                                metric: metrics[i],
                                palette: palette,
                                width: 190,
                              ),
                          ],
                        ),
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
}

/// Text field bound to an external immutable value. Only rewrites its
/// controller when the value changed from outside (e.g. slide switch or
/// transform), so typing never loses the caret.
class _SlideField extends StatefulWidget {
  const _SlideField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.style,
    this.hint,
    this.textAlign = TextAlign.left,
    this.maxLines = 1,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final TextStyle style;
  final String? hint;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  State<_SlideField> createState() => _SlideFieldState();
}

class _SlideFieldState extends State<_SlideField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant _SlideField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hintColor =
        widget.style.color?.withValues(alpha: 0.38) ?? Colors.white38;
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      style: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      cursorColor: widget.style.color ?? Colors.white,
      decoration: InputDecoration(
        isDense: true,
        isCollapsed: true,
        hintText: widget.hint,
        hintStyle: widget.style.copyWith(color: hintColor),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.color,
    this.size = 16,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 26, height: 26),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: size, color: color),
    );
  }
}

class _MiniTextButton extends StatelessWidget {
  const _MiniTextButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 15, color: color),
      label: Text(
        label,
        style: FilyTypography.label(
          context,
          size: 11.5,
          weight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _BulletEditor extends StatelessWidget {
  const _BulletEditor({
    required this.slideIndex,
    required this.bullets,
    required this.secondary,
    required this.palette,
    required this.fontSize,
    this.emptyText,
  });

  final int slideIndex;
  final List<String> bullets;
  final bool secondary;
  final SlidePalette palette;
  final double fontSize;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PptViewerCubit>();
    final glyphColor = secondary ? palette.muted : palette.accent;
    final textColor = secondary ? palette.muted : palette.text;
    final prefix = secondary ? 'secondary' : 'bullet';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bullets.isEmpty && emptyText != null && emptyText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              emptyText!,
              style: FilyTypography.body(
                context,
                size: 13.5,
                color: palette.muted,
              ),
            ),
          ),
        for (var i = 0; i < bullets.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: secondary
                      ? Text(
                          '–',
                          style: TextStyle(
                            color: glyphColor,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w700,
                            height: 1,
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
                  child: _SlideField(
                    key: ValueKey('slide-$prefix-$i'),
                    value: bullets[i],
                    hint: secondary ? 'Secondary point' : 'Bullet point',
                    onChanged: (v) => cubit.updateBullet(
                      slideIndex,
                      i,
                      v,
                      secondary: secondary,
                    ),
                    style: FilyTypography.body(
                      context,
                      size: fontSize,
                      color: textColor,
                    ).copyWith(height: 1.35),
                  ),
                ),
                _MiniIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Delete point',
                  color: palette.muted.withValues(alpha: 0.75),
                  size: 15,
                  onTap: () => cubit.removeBullet(
                    slideIndex,
                    i,
                    secondary: secondary,
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: _MiniTextButton(
            icon: Icons.add_rounded,
            label: secondary ? 'Add secondary point' : 'Add bullet',
            color: palette.accent,
            onTap: () => cubit.addBullet(slideIndex, secondary: secondary),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.slideIndex,
    required this.metricIndex,
    required this.metric,
    required this.palette,
    required this.width,
  });

  final int slideIndex;
  final int metricIndex;
  final SlideMetric metric;
  final SlidePalette palette;
  final double width;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PptViewerCubit>();
    final accent = metric.accent == true;
    final scale = _scaleOf(metric.scale);
    final valueStyle = FilyTypography.headline(
      context,
      size: 22 * scale,
      weight: FontWeight.w800,
      color: accent ? palette.accent : palette.text,
    ).copyWith(height: 1.1);

    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(11, 7, 5, 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (accent ? palette.accent : palette.muted)
              .withValues(alpha: 0.42),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SlideField(
                  key: ValueKey('metric-$metricIndex-label'),
                  value: metric.label,
                  hint: 'Label',
                  onChanged: (v) => cubit.updateMetric(
                    slideIndex,
                    metricIndex,
                    label: v,
                  ),
                  style: FilyTypography.body(
                    context,
                    size: 10.5,
                    color: palette.muted,
                  ),
                ),
              ),
              _MiniIconButton(
                icon: accent
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                tooltip: accent ? 'Accent off' : 'Accent on',
                color: accent ? palette.accent : palette.muted,
                onTap: () => cubit.updateMetric(
                  slideIndex,
                  metricIndex,
                  accent: !accent,
                ),
              ),
              _MiniIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Delete metric',
                color: palette.muted.withValues(alpha: 0.8),
                size: 15,
                onTap: () => cubit.removeMetric(slideIndex, metricIndex),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _SlideField(
              key: ValueKey('metric-$metricIndex-value'),
              value: metric.value,
              hint: 'Value',
              onChanged: (v) => cubit.updateMetric(
                slideIndex,
                metricIndex,
                value: v,
              ),
              style: valueStyle,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _SlideField(
              key: ValueKey('metric-$metricIndex-delta'),
              value: metric.delta,
              hint: 'Delta (optional)',
              onChanged: (v) => cubit.updateMetric(
                slideIndex,
                metricIndex,
                delta: v,
              ),
              style: FilyTypography.body(
                context,
                size: 10,
                color: palette.muted,
              ),
            ),
          ),
          Row(
            children: [
              Icon(
                Icons.zoom_in_map_rounded,
                size: 12,
                color: palette.muted.withValues(alpha: 0.8),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 11,
                    ),
                  ),
                  child: Slider(
                    value: scale,
                    min: 0.75,
                    max: 1.5,
                    divisions: 15,
                    activeColor: palette.accent,
                    inactiveColor: palette.muted.withValues(alpha: 0.25),
                    onChanged: (v) => cubit.updateMetric(
                      slideIndex,
                      metricIndex,
                      scale: v,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 34,
                child: Text(
                  '${(scale * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: FilyTypography.mono(
                    size: 9.5,
                    color: palette.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverlayEditorLayer extends StatelessWidget {
  const _OverlayEditorLayer({
    required this.canvasKey,
    required this.slideIndex,
    required this.slide,
    required this.palette,
  });

  final GlobalKey canvasKey;
  final int slideIndex;
  final PresentationSlide slide;
  final SlidePalette palette;

  @override
  Widget build(BuildContext context) {
    final shapes = slide.shapes ?? const <SlideOverlayElement>[];
    if (shapes.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final shape in shapes)
              Positioned(
                left: width * shape.x / 100,
                top: height * shape.y / 100,
                width: width * shape.widthPct / 100,
                height: height * (shape.heightPct ?? 14) / 100,
                child: _DraggableOverlay(
                  key: ValueKey(shape.id),
                  canvasKey: canvasKey,
                  slideIndex: slideIndex,
                  overlay: shape,
                  palette: palette,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DraggableOverlay extends StatefulWidget {
  const _DraggableOverlay({
    super.key,
    required this.canvasKey,
    required this.slideIndex,
    required this.overlay,
    required this.palette,
  });

  final GlobalKey canvasKey;
  final int slideIndex;
  final SlideOverlayElement overlay;
  final SlidePalette palette;

  @override
  State<_DraggableOverlay> createState() => _DraggableOverlayState();
}

class _DraggableOverlayState extends State<_DraggableOverlay> {
  Offset? _startLocal;
  double _startX = 0;
  double _startY = 0;

  RenderBox? _canvasBox() {
    final object = widget.canvasKey.currentContext?.findRenderObject();
    return object is RenderBox ? object : null;
  }

  Offset _toCanvas(Offset globalPosition) {
    final box = _canvasBox();
    if (box == null) return Offset.zero;
    return box.globalToLocal(globalPosition);
  }

  @override
  Widget build(BuildContext context) {
    final overlay = widget.overlay;
    final radius = overlay.kind == SlideOverlayKind.circle ? 999.0 : 9.0;
    return MouseRegion(
      cursor: SystemMouseCursors.move,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => _OverlayInspectorDialog(
            cubit: context.read<PptViewerCubit>(),
            slideIndex: widget.slideIndex,
            overlay: overlay,
          ),
        ),
        onPanStart: (details) {
          _startLocal = _toCanvas(details.globalPosition);
          _startX = overlay.x;
          _startY = overlay.y;
        },
        onPanUpdate: (details) {
          final start = _startLocal;
          if (start == null) return;
          final local = _toCanvas(details.globalPosition);
          final widthPct = overlay.widthPct.clamp(5.0, 100.0).toDouble();
          final heightPct =
              (overlay.heightPct ?? 14).clamp(5.0, 100.0).toDouble();
          final nextX = (_startX +
                  (local.dx - start.dx) / kSlideLogicalSize.width * 100)
              .clamp(0.0, 100.0 - widthPct)
              .toDouble();
          final nextY = (_startY +
                  (local.dy - start.dy) / kSlideLogicalSize.height * 100)
              .clamp(0.0, 100.0 - heightPct)
              .toDouble();
          context.read<PptViewerCubit>().moveOverlay(
                widget.slideIndex,
                overlay.id,
                x: nextX,
                y: nextY,
              );
        },
        onPanEnd: (_) => _startLocal = null,
        onPanCancel: () => _startLocal = null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: widget.palette.accent.withValues(alpha: 0.32),
              width: 1.2,
            ),
          ),
          child: SlideOverlays.content(overlay),
        ),
      ),
    );
  }
}

class _OverlayInspectorDialog extends StatefulWidget {
  const _OverlayInspectorDialog({
    required this.cubit,
    required this.slideIndex,
    required this.overlay,
  });

  final PptViewerCubit cubit;
  final int slideIndex;
  final SlideOverlayElement overlay;

  @override
  State<_OverlayInspectorDialog> createState() =>
      _OverlayInspectorDialogState();
}

class _OverlayInspectorDialogState extends State<_OverlayInspectorDialog> {
  late SlideOverlayElement _current = widget.overlay;
  late final TextEditingController _textController =
      TextEditingController(text: widget.overlay.text ?? '');

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _apply(SlideOverlayElement next) {
    final width = next.widthPct.clamp(5.0, 100.0).toDouble();
    final height = (next.heightPct ?? 14).clamp(5.0, 100.0).toDouble();
    final clamped = next.copyWith(
      widthPct: width,
      heightPct: height,
      x: next.x.clamp(0.0, 100.0 - width).toDouble(),
      y: next.y.clamp(0.0, 100.0 - height).toDouble(),
      scale: (next.scale ?? 1).clamp(0.4, 2.0).toDouble(),
      rotationDeg: (next.rotationDeg ?? 0).clamp(-180.0, 180.0).toDouble(),
    );
    setState(() => _current = clamped);
    widget.cubit.updateOverlay(widget.slideIndex, clamped);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = _current;
    final width = current.widthPct.clamp(5.0, 100.0).toDouble();
    final height = (current.heightPct ?? 14).clamp(5.0, 100.0).toDouble();
    final scale = (current.scale ?? 1).clamp(0.4, 2.0).toDouble();
    final rotation = (current.rotationDeg ?? 0).clamp(-180.0, 180.0).toDouble();

    return AlertDialog(
      title: Text(
        'Edit overlay',
        style: FilyTypography.title(context, size: 16),
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (current.kind != SlideOverlayKind.image) ...[
                TextField(
                  key: const ValueKey('overlay-text-input'),
                  controller: _textController,
                  onChanged: (v) =>
                      _apply(current.copyWith(text: v)),
                  decoration: const InputDecoration(
                    labelText: 'Overlay text',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _DialogSlider(
                label: 'Width',
                valueLabel: '${width.round()}%',
                value: width,
                min: 5,
                max: 100,
                onChanged: (v) => _apply(current.copyWith(widthPct: v)),
              ),
              _DialogSlider(
                label: 'Height',
                valueLabel: '${height.round()}%',
                value: height,
                min: 5,
                max: 100,
                onChanged: (v) => _apply(current.copyWith(heightPct: v)),
              ),
              _DialogSlider(
                label: 'Scale',
                valueLabel: '${(scale * 100).round()}%',
                value: scale,
                min: 0.4,
                max: 2,
                onChanged: (v) => _apply(current.copyWith(scale: v)),
              ),
              _DialogSlider(
                label: 'Rotation',
                valueLabel: '${rotation.round()}°',
                value: rotation,
                min: -180,
                max: 180,
                onChanged: (v) => _apply(current.copyWith(rotationDeg: v)),
              ),
              const SizedBox(height: 4),
              Text(
                'Drag the overlay on the canvas to reposition it.',
                style: FilyTypography.body(
                  context,
                  size: 11.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            widget.cubit.removeOverlay(widget.slideIndex, current.id);
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: const Text('Delete'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}

class _DialogSlider extends StatelessWidget {
  const _DialogSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox(
          width: 62,
          child: Text(
            label,
            style: FilyTypography.label(
              context,
              size: 11.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            valueLabel,
            textAlign: TextAlign.right,
            style: FilyTypography.mono(
              size: 11,
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
