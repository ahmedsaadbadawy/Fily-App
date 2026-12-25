import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/excel/formula_engine.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'excel_editor_cubit.dart';

/// Formula bar for the active cell with evaluated preview and a smart
/// function-name autocomplete powered by `buildSmartFormulaSnippet`.
class FormulaBar extends StatefulWidget {
  const FormulaBar({super.key});

  @override
  State<FormulaBar> createState() => _FormulaBarState();
}

class _FormulaBarState extends State<FormulaBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _lastCellKey = '';
  String _lastRaw = '';

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _syncFromState(ExcelEditorState state) {
    final cubit = context.read<ExcelEditorCubit>();
    final raw = cubit.rawValueAt(state.activeRow, state.activeCol);
    final key = '${state.activeRow}:${state.activeCol}';
    final cellChanged = key != _lastCellKey;
    final rawChanged = raw != _lastRaw;
    if ((cellChanged || rawChanged) && (cellChanged || !_focus.hasFocus)) {
      _controller.value = TextEditingValue(
        text: raw,
        selection: TextSelection.collapsed(offset: raw.length),
      );
      _lastCellKey = key;
      _lastRaw = raw;
    }
    if (cellChanged) {
      // Keep focus on the bar while navigating with the keyboard.
      _lastCellKey = key;
    }
  }

  void _submit(String text) {
    final cubit = context.read<ExcelEditorCubit>();
    final state = cubit.state;
    cubit.setCell(state.activeRow, state.activeCol, text);
    _lastRaw = text;
  }

  void _applySuggestion(FormulaCatalogEntry entry) {
    final cubit = context.read<ExcelEditorCubit>();
    final snippet = cubit.snippetFor(entry);
    _controller.value = TextEditingValue(
      text: snippet,
      selection: TextSelection.collapsed(offset: snippet.length),
    );
    setState(() {});
    _submit(snippet);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return BlocConsumer<ExcelEditorCubit, ExcelEditorState>(
      listener: (context, state) => _syncFromState(state),
      builder: (context, state) {
        final cubit = context.read<ExcelEditorCubit>();
        final ref =
            '${indexToColLetter(state.activeCol)}${state.activeRow + 1}';
        final raw = cubit.rawValueAt(state.activeRow, state.activeCol);
        final isFormula = raw.trimLeft().startsWith('=');
        final evaluated = isFormula
            ? cubit.displayValueAt(state.activeRow, state.activeCol)
            : '';
        final suggestions = cubit.functionSuggestions(_controller.text);
        return ColoredBox(
          color: scheme.surfaceContainerLow,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: scheme.outline),
                      ),
                      child: Text(
                        ref,
                        style: FilyTypography.mono(
                          size: 12,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('excel_formula_input'),
                        controller: _controller,
                        focusNode: _focus,
                        textInputAction: TextInputAction.done,
                        onSubmitted: _submit,
                        onChanged: (_) => setState(() {}),
                        style: FilyTypography.mono(
                          size: 13,
                          color: scheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: arabic
                              ? 'أدخل قيمة أو معادلة مثل =SUM(B2:B5)'
                              : 'Enter value or formula e.g. =SUM(B2:B5)',
                          hintStyle: FilyTypography.body(
                            context,
                            size: 12.5,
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
                            borderSide: BorderSide(color: scheme.outline),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: scheme.outline),
                          ),
                        ),
                      ),
                    ),
                    if (isFormula) ...[
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: evaluated.startsWith('#')
                                ? FilyColors.error.withValues(alpha: 0.12)
                                : FilyColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '= $evaluated',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FilyTypography.mono(
                              size: 12,
                              color: evaluated.startsWith('#')
                                  ? FilyColors.error
                                  : FilyColors.success,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: arabic ? 'تطبيق' : 'Apply',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      onPressed: () => _submit(_controller.text),
                    ),
                  ],
                ),
              ),
              if (suggestions.isNotEmpty)
                Container(
                  height: 132,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    border: Border(
                      bottom: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: suggestions.length,
                    itemBuilder: (context, i) {
                      final entry = suggestions[i];
                      return InkWell(
                        onTap: () => _applySuggestion(entry),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          child: Row(
                            children: [
                              Text(
                                entry.syntax,
                                style: FilyTypography.mono(
                                  size: 12,
                                  color: FilyColors.accent,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  arabic ? entry.descriptionAr : entry.descriptionEn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: FilyTypography.body(
                                    context,
                                    size: 11.5,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
