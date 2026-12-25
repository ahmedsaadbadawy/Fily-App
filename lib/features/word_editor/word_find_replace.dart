import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'word_editor_cubit.dart';

/// Find & replace bar spanning title, subtitle, footer and every section
/// (case-insensitive by default; toggle for case-sensitive matching).
class WordFindReplace extends StatefulWidget {
  const WordFindReplace({super.key});

  @override
  State<WordFindReplace> createState() => _WordFindReplaceState();
}

class _WordFindReplaceState extends State<WordFindReplace> {
  final _findCtrl = TextEditingController();
  final _replaceCtrl = TextEditingController();
  bool _caseSensitive = false;

  @override
  void dispose() {
    _findCtrl.dispose();
    _replaceCtrl.dispose();
    super.dispose();
  }

  void _replaceAll() {
    final query = _findCtrl.text;
    if (query.isEmpty) return;
    final cubit = context.read<WordEditorCubit>();
    final count = cubit.replaceAll(
      query,
      _replaceCtrl.text,
      caseSensitive: _caseSensitive,
    );
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            count == 0
                ? 'No matches for "$query"'
                : 'Replaced $count occurrence${count == 1 ? '' : 's'}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WordEditorCubit, WordEditorState>(
      builder: (context, state) {
        final cubit = context.read<WordEditorCubit>();
        final matches = cubit.countMatches(
          _findCtrl.text,
          caseSensitive: _caseSensitive,
        );
        final queryEmpty = _findCtrl.text.isEmpty;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.find_in_page_outlined,
                size: 17,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: TextField(
                    key: const ValueKey('word_find_input'),
                    controller: _findCtrl,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _replaceAll(),
                    style: FilyTypography.body(context, size: 12.5),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Find in document',
                      hintStyle: FilyTypography.body(
                        context,
                        size: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                      filled: true,
                      fillColor: scheme.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      suffixText: queryEmpty ? null : '$matches',
                      suffixStyle: FilyTypography.mono(
                        size: 11,
                        color: matches > 0
                            ? FilyColors.docWord
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: TextField(
                    key: const ValueKey('word_replace_input'),
                    controller: _replaceCtrl,
                    onSubmitted: (_) => _replaceAll(),
                    style: FilyTypography.body(context, size: 12.5),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Replace with',
                      hintStyle: FilyTypography.body(
                        context,
                        size: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                      filled: true,
                      fillColor: scheme.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Tooltip(
                message: _caseSensitive ? 'Case sensitive' : 'Ignore case',
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _caseSensitive = !_caseSensitive),
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _caseSensitive
                          ? FilyColors.docWord.withValues(alpha: 0.12)
                          : scheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _caseSensitive
                            ? FilyColors.docWord
                            : scheme.outlineVariant,
                      ),
                    ),
                    child: Text(
                      'Aa',
                      style: FilyTypography.label(
                        context,
                        size: 11.5,
                        weight: FontWeight.w700,
                        color: _caseSensitive
                            ? FilyColors.docWord
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                height: 34,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FilyColors.docWord,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: queryEmpty ? null : _replaceAll,
                  child: const Text('Replace all'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
