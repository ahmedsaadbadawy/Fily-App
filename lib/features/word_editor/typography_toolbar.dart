import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/doc/document_text.dart';
import '../../core/models/word_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'word_editor_cubit.dart';

/// Formatting toolbar: font size (sm/md/lg), font family (sans/serif/mono),
/// text alignment (4 ways) and quick text transforms (upper/lower/trim).
class TypographyToolbar extends StatelessWidget {
  const TypographyToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WordEditorCubit, WordEditorState>(
      builder: (context, state) {
        final cubit = context.read<WordEditorCubit>();
        final word = state.wordData;
        final size = word?.fontSize ?? WordFontSize.md;
        final family = word?.fontFamily ?? WordFontFamily.sans;
        final align = word?.textAlign ?? WordTextAlign.left;
        return Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                _GroupLabel(text: 'Size'),
                _Chip(
                  label: 'S',
                  tooltip: 'Small text',
                  selected: size == WordFontSize.sm,
                  onTap: () => cubit.setFontSize(WordFontSize.sm),
                ),
                _Chip(
                  label: 'M',
                  tooltip: 'Medium text',
                  selected: size == WordFontSize.md,
                  onTap: () => cubit.setFontSize(WordFontSize.md),
                ),
                _Chip(
                  label: 'L',
                  tooltip: 'Large text',
                  selected: size == WordFontSize.lg,
                  onTap: () => cubit.setFontSize(WordFontSize.lg),
                ),
                _Separator(color: scheme.outlineVariant),
                _GroupLabel(text: 'Font'),
                _Chip(
                  label: 'Sans',
                  selected: family == WordFontFamily.sans,
                  onTap: () => cubit.setFontFamily(WordFontFamily.sans),
                ),
                _Chip(
                  label: 'Serif',
                  selected: family == WordFontFamily.serif,
                  onTap: () => cubit.setFontFamily(WordFontFamily.serif),
                ),
                _Chip(
                  label: 'Mono',
                  selected: family == WordFontFamily.mono,
                  onTap: () => cubit.setFontFamily(WordFontFamily.mono),
                ),
                _Separator(color: scheme.outlineVariant),
                _GroupLabel(text: 'Align'),
                _IconChip(
                  icon: Icons.format_align_left_rounded,
                  tooltip: 'Align left',
                  selected: align == WordTextAlign.left,
                  onTap: () => cubit.setTextAlign(WordTextAlign.left),
                ),
                _IconChip(
                  icon: Icons.format_align_center_rounded,
                  tooltip: 'Align center',
                  selected: align == WordTextAlign.center,
                  onTap: () => cubit.setTextAlign(WordTextAlign.center),
                ),
                _IconChip(
                  icon: Icons.format_align_right_rounded,
                  tooltip: 'Align right',
                  selected: align == WordTextAlign.right,
                  onTap: () => cubit.setTextAlign(WordTextAlign.right),
                ),
                _IconChip(
                  icon: Icons.format_align_justify_rounded,
                  tooltip: 'Justify',
                  selected: align == WordTextAlign.justify,
                  onTap: () => cubit.setTextAlign(WordTextAlign.justify),
                ),
                _Separator(color: scheme.outlineVariant),
                _GroupLabel(text: 'Transform'),
                _Chip(
                  label: 'AA',
                  tooltip: 'UPPERCASE all text',
                  selected: false,
                  onTap: () =>
                      cubit.applyTransformToAll(WordTextTransform.upper),
                ),
                _Chip(
                  label: 'aa',
                  tooltip: 'lowercase all text',
                  selected: false,
                  onTap: () =>
                      cubit.applyTransformToAll(WordTextTransform.lower),
                ),
                _Chip(
                  label: 'Trim',
                  tooltip: 'Trim extra whitespace',
                  selected: false,
                  onTap: () =>
                      cubit.applyTransformToAll(WordTextTransform.trim),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 6, left: 2),
      child: Text(
        text,
        style: FilyTypography.label(
          context,
          size: 10,
          weight: FontWeight.w700,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 20,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: color,
      );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.tooltip,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      child: Text(
        label,
        style: FilyTypography.label(
          context,
          size: 11.5,
          weight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
        ),
      ),
    );
    final wrapped = Material(
      color: selected ? FilyColors.docWord : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? FilyColors.docWord : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: child,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: tooltip == null ? wrapped : Tooltip(message: tooltip!, child: wrapped),
    );
  }
}

class _IconChip extends StatelessWidget {
  const _IconChip({
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: selected ? FilyColors.docWord : scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: selected ? FilyColors.docWord : scheme.outlineVariant,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                icon,
                size: 17,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
