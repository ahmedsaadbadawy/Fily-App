import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/ppt_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'ppt_viewer_cubit.dart';
import 'slide_overlays.dart';
import 'slide_theme.dart';

/// Left slide filmstrip: live 16:9 thumbnails, selection, add, duplicate,
/// reorder and delete. Renumbering is handled inside the cubit.
class Filmstrip extends StatelessWidget {
  const Filmstrip({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<PptViewerCubit, PptViewerState>(
      builder: (context, state) {
        final cubit = context.read<PptViewerCubit>();
        final slides = state.pptData?.slides ?? const <PresentationSlide>[];
        final current =
            slides.isEmpty ? 0 : state.currentSlide.clamp(0, slides.length - 1);

        return Container(
          width: 188,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(
              right: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Slides (${slides.length})',
                        style: FilyTypography.label(
                          context,
                          size: 12,
                          weight: FontWeight.w700,
                          color: scheme.onSurface,
                          tabular: true,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Add slide',
                      visualDensity: VisualDensity.compact,
                      iconSize: 19,
                      color: FilyColors.docPpt,
                      icon: const Icon(Icons.add_rounded),
                      onPressed: cubit.addSlide,
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              Expanded(
                child: slides.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No slides yet.\nTap + to add your first slide.',
                            textAlign: TextAlign.center,
                            style: FilyTypography.body(
                              context,
                              size: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),
                        itemCount: slides.length,
                        itemBuilder: (context, i) {
                          return _SlideThumbnail(
                            key: ValueKey('slide-thumb-$i'),
                            slide: slides[i],
                            index: i,
                            total: slides.length,
                            selected: i == current,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SlideThumbnail extends StatelessWidget {
  const _SlideThumbnail({
    super.key,
    required this.slide,
    required this.index,
    required this.total,
    required this.selected,
  });

  final PresentationSlide slide;
  final int index;
  final int total;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<PptViewerCubit>();
    final palette = SlideTheme.of(slide.themeVariant);
    final shapes = slide.shapes ?? const <SlideOverlayElement>[];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => cubit.setCurrentSlide(index),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? FilyColors.docPpt : scheme.outlineVariant,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: palette.background,
                        child: FittedBox(
                          fit: BoxFit.fill,
                          child: SizedBox(
                            width: kSlideLogicalSize.width,
                            height: kSlideLogicalSize.height,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: SlideLayouts.build(
                                    slide.layout ?? SlideLayoutKind.bullets,
                                    slide,
                                  ),
                                ),
                                for (final shape in shapes)
                                  SlideOverlays.build(shape.kind, shape),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? FilyColors.docPpt
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '${index + 1}',
                  style: FilyTypography.mono(
                    size: 9.5,
                    color: selected ? Colors.white : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  slide.title.isEmpty ? 'Untitled slide' : slide.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.body(
                    context,
                    size: 11,
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (selected)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ThumbAction(
                    icon: Icons.arrow_upward_rounded,
                    tooltip: 'Move slide up',
                    onTap: index > 0 ? () => cubit.moveSlide(index, -1) : null,
                  ),
                  _ThumbAction(
                    icon: Icons.arrow_downward_rounded,
                    tooltip: 'Move slide down',
                    onTap: index < total - 1
                        ? () => cubit.moveSlide(index, 1)
                        : null,
                  ),
                  _ThumbAction(
                    icon: Icons.copy_all_rounded,
                    tooltip: 'Duplicate slide',
                    onTap: () => cubit.duplicateSlide(index),
                  ),
                  _ThumbAction(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Delete slide',
                    color: FilyColors.error,
                    onTap: total > 1 ? () => cubit.deleteSlide(index) : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ThumbAction extends StatelessWidget {
  const _ThumbAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 30, height: 26),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(
        icon,
        size: 15,
        color: onTap == null
            ? scheme.onSurfaceVariant.withValues(alpha: 0.35)
            : (color ?? scheme.onSurfaceVariant),
      ),
    );
  }
}
