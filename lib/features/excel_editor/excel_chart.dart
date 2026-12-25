import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/excel/formula_engine.dart';
import '../../core/models/excel_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'excel_editor_cubit.dart';
import 'excel_stats.dart';

/// Live animated bar chart rendered with a [CustomPainter] from the active
/// sheet's numeric `chartColumnIdx` values labelled by `chartLabelColIdx`.
class ExcelChart extends StatelessWidget {
  const ExcelChart({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<ExcelEditorCubit, ExcelEditorState>(
      builder: (context, state) {
        final cubit = context.read<ExcelEditorCubit>();
        final data = state.excelData;
        if (data == null || data.columns.isEmpty) {
          return const SizedBox(height: 150);
        }
        final valueCol = cubit.chartValueColumn;
        final labelCol = cubit.chartLabelColumn;
        final points = _collectPoints(data, valueCol, labelCol);
        final revision =
            '${state.excelData.hashCode}:$valueCol:$labelCol';
        return Container(
          height: 168,
          color: scheme.surfaceContainerLow,
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.bar_chart_rounded,
                    size: 16,
                    color: FilyColors.docExcel,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Live chart',
                    style: FilyTypography.label(
                      context,
                      size: 11,
                      weight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Row(
                        children: [
                          _ColumnPicker(
                            label: 'Values',
                            columns: data.columns,
                            selected: valueCol,
                            onChanged: (v) =>
                                cubit.setChartColumns(valueCol: v),
                          ),
                          const SizedBox(width: 6),
                          _ColumnPicker(
                            label: 'Labels',
                            columns: data.columns,
                            selected: labelCol,
                            onChanged: (v) =>
                                cubit.setChartColumns(labelCol: v),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Expanded(
                child: points.isEmpty
                    ? Center(
                        child: Text(
                          'No numeric data in selected column',
                          style: FilyTypography.body(
                            context,
                            size: 11.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : TweenAnimationBuilder<double>(
                        key: ValueKey(revision),
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, t, _) => CustomPaint(
                          painter: _BarChartPainter(
                            points: points,
                            progress: t,
                            barColor: FilyColors.docExcel,
                            accentColor: FilyColors.accent,
                            gridColor: scheme.outlineVariant,
                            textColor: scheme.onSurfaceVariant,
                            strongTextColor: scheme.onSurface,
                          ),
                          size: Size.infinite,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  static List<({String label, double value})> _collectPoints(
    ExcelData data,
    int valueCol,
    int labelCol,
  ) {
    final points = <({String label, double value})>[];
    // Top-level rows mirror the active sheet (kept in sync by the cubit).
    for (var r = 0; r < data.rows.length && points.length < 24; r++) {
      final row = data.rows[r];
      if (valueCol < 0 || valueCol >= row.length) continue;
      final value = getNumericCellValue(r, valueCol, data.rows);
      if (!value.isFinite) continue;
      var label = labelCol >= 0 && labelCol < row.length
          ? row[labelCol].trim()
          : '';
      if (label.startsWith('=')) {
        label = evaluateCell(r, labelCol, data.rows);
      }
      if (label.isEmpty) label = '${r + 1}';
      points.add((label: label, value: value));
    }
    return points;
  }
}

class _ColumnPicker extends StatelessWidget {
  const _ColumnPicker({
    required this.label,
    required this.columns,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<String> columns;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final safe = selected.clamp(0, columns.length - 1).toInt();
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: FilyTypography.body(
              context,
              size: 10.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: safe,
              isDense: true,
              iconSize: 15,
              style: FilyTypography.body(
                context,
                size: 11,
                color: scheme.onSurface,
              ),
              items: [
                for (var i = 0; i < columns.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      '${indexToColLetter(i)} · ${columns[i]}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.points,
    required this.progress,
    required this.barColor,
    required this.accentColor,
    required this.gridColor,
    required this.textColor,
    required this.strongTextColor,
  });

  final List<({String label, double value})> points;
  final double progress;
  final Color barColor;
  final Color accentColor;
  final Color gridColor;
  final Color textColor;
  final Color strongTextColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.width <= 0 || size.height <= 0) return;
    const labelBand = 16.0;
    const valueBand = 12.0;
    final chartHeight = (size.height - labelBand - valueBand).clamp(10.0, 200.0);
    final chartTop = valueBand;
    final baselineY = chartTop + chartHeight;

    // Baseline / grid.
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.8;
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      gridPaint,
    );

    var minVal = points.first.value;
    var maxVal = points.first.value;
    for (final p in points) {
      if (p.value < minVal) minVal = p.value;
      if (p.value > maxVal) maxVal = p.value;
    }
    final hasNegatives = minVal < 0;
    final maxAbs = [
      maxVal.abs(),
      minVal.abs(),
      if (maxVal == 0 && minVal == 0) 1.0,
    ].reduce((a, b) => a > b ? a : b);

    final slot = size.width / points.length;
    final barWidth = (slot * 0.58).clamp(4.0, 34.0);

    final axisPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    if (hasNegatives) {
      final zeroY = baselineY - (0 - minVal) / (maxVal - minVal) * chartHeight;
      canvas.drawLine(Offset(0, zeroY), Offset(size.width, zeroY), axisPaint);
    }

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final cx = slot * i + slot / 2;
      final magnitude = (p.value.abs() / maxAbs).clamp(0.0, 1.0);
      final h = magnitude * chartHeight * progress;
      final positive = p.value >= 0;
      final top = positive ? baselineY - h : baselineY;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - barWidth / 2, top, barWidth, h),
        const Radius.circular(4),
      );
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: positive
            ? [accentColor, barColor]
            : [FilyColors.error, FilyColors.error.withValues(alpha: 0.7)],
      );
      canvas.drawRRect(
        rect,
        Paint()..shader = gradient.createShader(rect.outerRect),
      );

      // Value label above the bar.
      final valueLabel = ExcelStats.formatNumber(p.value);
      final valuePainter = TextPainter(
        text: TextSpan(
          text: valueLabel,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: strongTextColor,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: slot);
      valuePainter.paint(
        canvas,
        Offset(cx - valuePainter.width / 2, (top - valuePainter.height - 1).clamp(0.0, size.height)),
      );

      // X-axis label.
      final labelPainter = TextPainter(
        text: TextSpan(
          text: p.label,
          style: TextStyle(fontSize: 9, color: textColor),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: slot - 2);
      labelPainter.paint(
        canvas,
        Offset(cx - labelPainter.width / 2, baselineY + 3),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.points != points ||
      oldDelegate.barColor != barColor ||
      oldDelegate.gridColor != gridColor;
}
