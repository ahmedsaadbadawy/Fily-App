import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'word_editor_cubit.dart';

/// Live word count status bar (words, characters, sections, reading time) for
/// the current Word document. Recomputes on every keystroke via the cubit.
class WordCount extends StatelessWidget {
  const WordCount({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WordEditorCubit, WordEditorState>(
      builder: (context, state) {
        final word = state.wordData;
        final words = word?.wordCount ?? 0;
        final chars = word == null
            ? 0
            : [
                word.title,
                word.subtitle,
                word.footerText ?? '',
                for (final s in word.sections) ...[s.heading, s.body],
              ].join().replaceAll(RegExp(r'\s'), '').length;
        final sections = word?.sections.length ?? 0;
        final minutes = words == 0 ? 1 : (words / 200).ceil();
        final stats = <(IconData, String)>[
          (Icons.subject_rounded, '$words words'),
          (Icons.text_fields_rounded, '$chars chars'),
          (Icons.view_agenda_outlined, '$sections sections'),
          (Icons.schedule_rounded, '$minutes min read'),
        ];
        return Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 13,
                color: FilyColors.success,
              ),
              const SizedBox(width: 5),
              Text(
                'Saved offline',
                style: FilyTypography.body(
                  context,
                  size: 11,
                  color: FilyColors.success,
                ),
              ),
              const Spacer(),
              for (final (icon, text) in stats) ...[
                Icon(icon, size: 13, color: scheme.onSurfaceVariant),
                const SizedBox(width: 3),
                Text(
                  text,
                  style: FilyTypography.body(
                    context,
                    size: 11,
                    color: scheme.onSurfaceVariant,
                    tabular: true,
                  ),
                ),
                const SizedBox(width: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}
