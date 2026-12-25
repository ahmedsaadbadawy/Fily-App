import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/excel/formula_engine.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'excel_editor_cubit.dart';

/// Active-column statistics strip (count, sum, average, min, max) computed
/// by `computeExcelColumnStats` from evaluated numeric cells.
class ExcelStats extends StatelessWidget {
  const ExcelStats({super.key});

  static String formatNumber(double value) {
    if (!value.isFinite) return '—';
    final rounded = (value * 100).round() / 100;
    if (rounded == rounded.roundToDouble() && rounded.abs() < 1e12) {
      return rounded.toInt().toString();
    }
    final fixed = rounded.toStringAsFixed(2);
    return fixed.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<ExcelEditorCubit, ExcelEditorState>(
      builder: (context, state) {
        final cubit = context.read<ExcelEditorCubit>();
        final stats = cubit.columnStats();
        final data = state.excelData;
        final col = state.activeCol;
        final header = data != null && col < data.columns.length
            ? data.columns[col]
            : '';
        final letter = indexToColLetter(col);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(
              top: BorderSide(color: scheme.outlineVariant),
              bottom: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: FilyColors.docExcel.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  header.isEmpty ? 'Column $letter' : '$letter · $header',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.label(
                    context,
                    size: 11,
                    weight: FontWeight.w700,
                    color: FilyColors.docExcel,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _StatPill(
                        label: 'Count',
                        value: '${stats.count}',
                      ),
                      _StatPill(
                        label: 'Sum',
                        value: formatNumber(stats.sum),
                      ),
                      _StatPill(
                        label: 'Avg',
                        value: formatNumber(stats.avg),
                      ),
                      _StatPill(
                        label: 'Min',
                        value: formatNumber(stats.min),
                      ),
                      _StatPill(
                        label: 'Max',
                        value: formatNumber(stats.max),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: FilyTypography.body(
                context,
                size: 10.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              value,
              style: FilyTypography.mono(
                size: 11,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
