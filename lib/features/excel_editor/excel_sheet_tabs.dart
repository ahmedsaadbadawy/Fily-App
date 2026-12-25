import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/excel/formula_engine.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'excel_editor_cubit.dart';

/// Multi-sheet tab strip: switch, add, duplicate, rename and delete sheets
/// (all mutations go through `document_mutations.dart` in the cubit).
class ExcelSheetTabs extends StatelessWidget {
  const ExcelSheetTabs({super.key});

  Future<void> _rename(BuildContext context, String current) async {
    final cubit = context.read<ExcelEditorCubit>();
    final controller = TextEditingController(text: current);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Rename sheet',
          style: FilyTypography.title(ctx, size: 16),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 31,
          decoration: const InputDecoration(hintText: 'Sheet name'),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.trim().isNotEmpty) {
      cubit.renameSheet(result.trim());
    }
  }

  Future<void> _delete(BuildContext context, String name, int count) async {
    if (count <= 1) return;
    final cubit = context.read<ExcelEditorCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "$name"?',
            style: FilyTypography.title(ctx, size: 16)),
        content: const Text(
          'The sheet and all its cells will be removed from this workbook.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FilyColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) cubit.deleteSheet(name);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<ExcelEditorCubit, ExcelEditorState>(
      builder: (context, state) {
        final cubit = context.read<ExcelEditorCubit>();
        final data = state.excelData;
        final sheets = data?.sheets ?? const [];
        final active = data?.activeSheet ?? '';
        return Container(
          height: 40,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(
              bottom: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  itemCount: sheets.length,
                  itemBuilder: (context, i) {
                    final sheet = sheets[i];
                    final selected = sheet.name == active;
                    return Padding(
                      padding: const EdgeInsets.only(right: 4, top: 4),
                      child: Material(
                        color: selected ? scheme.surface : Colors.transparent,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        child: InkWell(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                          onTap: () => cubit.switchSheet(sheet.name),
                          onLongPress: () => _rename(context, sheet.name),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                              border: Border(
                                bottom: BorderSide(
                                  color: selected
                                      ? FilyColors.docExcel
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  sheet.name,
                                  style: FilyTypography.label(
                                    context,
                                    size: 12,
                                    weight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected
                                        ? scheme.onSurface
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                                if (selected) ...[
                                  const SizedBox(width: 4),
                                  PopupMenuButton<String>(
                                    tooltip: 'Sheet actions',
                                    padding: EdgeInsets.zero,
                                    iconSize: 15,
                                    icon: Icon(
                                      Icons.more_horiz_rounded,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    onSelected: (action) {
                                      switch (action) {
                                        case 'rename':
                                          _rename(context, sheet.name);
                                          break;
                                        case 'duplicate':
                                          cubit.duplicateSheet();
                                          break;
                                        case 'delete':
                                          _delete(context, sheet.name,
                                              sheets.length);
                                          break;
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'rename',
                                        child: Text('Rename'),
                                      ),
                                      PopupMenuItem(
                                        value: 'duplicate',
                                        child: Text('Duplicate'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Duplicate active sheet',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy_all_rounded, size: 18),
                onPressed: cubit.duplicateSheet,
              ),
              IconButton(
                tooltip: 'Add sheet',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add_rounded, size: 20),
                onPressed: () => cubit.addSheet(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Maps the active column to its sheet header / column letter summary.
String excelColumnSummary(ExcelEditorState state) {
  return '${indexToColLetter(state.activeCol)} · ${state.activeCol + 1}';
}
