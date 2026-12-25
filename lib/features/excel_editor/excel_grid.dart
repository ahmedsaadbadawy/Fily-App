import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/excel/formula_engine.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'excel_editor_cubit.dart';

/// Virtualized spreadsheet surface: 100 logical rows x 50 logical columns.
///
/// Only the visible rows are built (`ListView.builder` with fixed `itemExtent`)
/// and row headers / column headers share scroll offsets with the body so the
/// grid stays smooth at 60fps while displaying the full logical sheet.
class ExcelGrid extends StatefulWidget {
  const ExcelGrid({super.key});

  @override
  State<ExcelGrid> createState() => _ExcelGridState();
}

class _ExcelGridState extends State<ExcelGrid> {
  static const double _rowHeight = 34;
  static const double _colWidth = 104;
  static const double _rowHeaderWidth = 46;
  static const double _headerHeight = 30;

  final _hBody = ScrollController();
  final _hHeader = ScrollController();
  final _vBody = ScrollController();
  final _vHeader = ScrollController();

  @override
  void initState() {
    super.initState();
    _hBody.addListener(_syncHorizontal);
    _vBody.addListener(_syncVertical);
  }

  void _syncHorizontal() {
    if (!_hHeader.hasClients) return;
    final target = _hBody.offset.clamp(0.0, _hHeader.position.maxScrollExtent);
    if ((_hHeader.offset - target).abs() > 0.01) {
      _hHeader.jumpTo(target);
    }
  }

  void _syncVertical() {
    if (!_vHeader.hasClients) return;
    final target = _vBody.offset.clamp(0.0, _vHeader.position.maxScrollExtent);
    if ((_vHeader.offset - target).abs() > 0.01) {
      _vHeader.jumpTo(target);
    }
  }

  @override
  void dispose() {
    _hBody.removeListener(_syncHorizontal);
    _vBody.removeListener(_syncVertical);
    _hBody.dispose();
    _hHeader.dispose();
    _vBody.dispose();
    _vHeader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<ExcelEditorCubit, ExcelEditorState>(
      builder: (context, state) {
        final data = state.excelData;
        final columns = data?.columns ?? const <String>[];
        return ColoredBox(
          color: scheme.surface,
          child: Column(
            children: [
              SizedBox(
                height: _headerHeight,
                child: Row(
                  children: [
                    Container(
                      width: _rowHeaderWidth,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        border: Border(
                          right: BorderSide(color: scheme.outlineVariant),
                          bottom: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _hHeader,
                        scrollDirection: Axis.horizontal,
                        physics: const NeverScrollableScrollPhysics(),
                        child: Row(
                          children: [
                            for (var c = 0; c < kExcelLogicalCols; c++)
                              _ColumnHeader(
                                width: _colWidth,
                                letter: indexToColLetter(c),
                                title: c < columns.length ? columns[c] : '',
                                scheme: scheme,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    SizedBox(
                      width: _rowHeaderWidth,
                      child: ListView.builder(
                        controller: _vHeader,
                        physics: const NeverScrollableScrollPhysics(),
                        itemExtent: _rowHeight,
                        itemCount: kExcelLogicalRows,
                        itemBuilder: (context, r) => Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainer,
                            border: Border(
                              right: BorderSide(color: scheme.outlineVariant),
                              bottom: BorderSide(color: scheme.outlineVariant),
                            ),
                          ),
                          child: Text(
                            '${r + 1}',
                            style: FilyTypography.mono(
                              size: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            controller: _hBody,
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: _colWidth * kExcelLogicalCols,
                              height: constraints.maxHeight,
                              child: ListView.builder(
                                controller: _vBody,
                                itemExtent: _rowHeight,
                                itemCount: kExcelLogicalRows,
                                itemBuilder: (context, r) => _GridRow(
                                  row: r,
                                  rowHeight: _rowHeight,
                                  colWidth: _colWidth,
                                  state: state,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({
    required this.width,
    required this.letter,
    required this.title,
    required this.scheme,
  });

  final double width;
  final String letter;
  final String title;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(
          right: BorderSide(color: scheme.outlineVariant),
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Text(
            letter,
            style: FilyTypography.mono(
              size: 11,
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (title.isNotEmpty) ...[
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FilyTypography.label(
                  context,
                  size: 11,
                  weight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GridRow extends StatelessWidget {
  const _GridRow({
    required this.row,
    required this.rowHeight,
    required this.colWidth,
    required this.state,
  });

  final int row;
  final double rowHeight;
  final double colWidth;
  final ExcelEditorState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<ExcelEditorCubit>();
    final displayLine = row < state.displayRows.length
        ? state.displayRows[row]
        : const <String>[];
    final rawLine = row < (state.excelData?.rows.length ?? 0)
        ? state.excelData!.rows[row]
        : const <String>[];
    return SizedBox(
      height: rowHeight,
      child: Row(
        children: [
          for (var c = 0; c < kExcelLogicalCols; c++)
            _GridCell(
              row: row,
              col: c,
              width: colWidth,
              height: rowHeight,
              display: c < displayLine.length
                  ? displayLine[c]
                  : (c < rawLine.length ? rawLine[c] : ''),
              selected: state.activeRow == row && state.activeCol == c,
              scheme: scheme,
              onTap: () => cubit.setActiveCell(row, c),
            ),
        ],
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.row,
    required this.col,
    required this.width,
    required this.height,
    required this.display,
    required this.selected,
    required this.scheme,
    required this.onTap,
  });

  final int row;
  final int col;
  final double width;
  final double height;
  final String display;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNumeric = display.isNotEmpty && double.tryParse(display.replaceAll(',', '')) != null;
    final isError = display.startsWith('#');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: isNumeric ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: selected ? FilyColors.accentSubtle.withValues(alpha: 0.55) : scheme.surface,
          border: Border(
            right: BorderSide(
              color: selected ? FilyColors.accent : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
            bottom: BorderSide(
              color: selected ? FilyColors.accent : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
        ),
        child: Text(
          display,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FilyTypography.body(
            context,
            size: 12.5,
            weight: isError ? FontWeight.w600 : FontWeight.w400,
            color: isError ? FilyColors.error : scheme.onSurface,
            tabular: true,
          ),
        ),
      ),
    );
  }
}
