import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/excel/formula_engine.dart';
import '../../core/storage/workspace_store.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'excel_chart.dart';
import 'excel_editor_cubit.dart';
import 'excel_grid.dart';
import 'excel_sheet_tabs.dart';
import 'excel_stats.dart';
import 'formula_bar.dart';

class ExcelEditorView extends StatelessWidget {
  final String docId;

  const ExcelEditorView({super.key, required this.docId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ExcelEditorCubit(
        workspace: sl<WorkspaceStore>(),
        docId: docId,
      ),
      child: const _ExcelEditorScaffold(),
    );
  }
}

class _ExcelEditorScaffold extends StatefulWidget {
  const _ExcelEditorScaffold();

  @override
  State<_ExcelEditorScaffold> createState() => _ExcelEditorScaffoldState();
}

class _ExcelEditorScaffoldState extends State<_ExcelEditorScaffold> {
  void _toast(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: error ? FilyColors.error : FilyColors.slate950,
        ),
      );
  }

  Future<void> _import(ExcelEditorCubit cubit, String kind) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: [kind],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (kind == 'csv') {
        var text = utf8.decode(bytes, allowMalformed: true);
        if (text.startsWith('\uFEFF')) text = text.substring(1);
        cubit.importCsv(text);
      } else {
        cubit.importXlsx(bytes);
      }
      _toast('Imported ${file.name}');
    } catch (e) {
      _toast('Import failed: $e', error: true);
    }
  }

  Future<void> _export(ExcelEditorCubit cubit, String kind) async {
    try {
      final base = cubit.state.docName.isNotEmpty
          ? cubit.state.docName.replaceFirst(RegExp(r'\.[^.]+$'), '')
          : 'workbook';
      final Uint8List bytes = kind == 'csv'
          ? Uint8List.fromList(utf8.encode(cubit.exportCsv()))
          : cubit.exportXlsx();
      final saved = await FilePicker.saveFile(
        fileName: '$base.$kind',
        bytes: bytes,
        mimeType: kind == 'csv'
            ? 'text/csv'
            : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (saved != null) _toast('Exported $base.$kind');
    } catch (e) {
      _toast('Export failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<ExcelEditorCubit, ExcelEditorState>(
      builder: (context, state) {
        final cubit = context.read<ExcelEditorCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.docName.isNotEmpty ? state.docName : 'Spreadsheet',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.headline(context, size: 16),
                ),
                Text(
                  state.isRecomputing
                      ? 'Recalculating…'
                      : '${state.excelData?.activeSheet ?? ''} · ${indexToColLetter(state.activeCol)}${state.activeRow + 1}',
                  style: FilyTypography.body(
                    context,
                    size: 11,
                    color: scheme.onSurfaceVariant,
                    tabular: true,
                  ),
                ),
              ],
            ),
            centerTitle: false,
            actions: [
              if (state.isRecomputing)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              PopupMenuButton<String>(
                tooltip: 'Import / Export',
                icon: const Icon(Icons.import_export_rounded),
                onSelected: (value) {
                  if (value == 'import-csv') _import(cubit, 'csv');
                  if (value == 'import-xlsx') _import(cubit, 'xlsx');
                  if (value == 'export-csv') _export(cubit, 'csv');
                  if (value == 'export-xlsx') _export(cubit, 'xlsx');
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'import-csv',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.file_open_outlined),
                      title: Text('Import CSV'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'import-xlsx',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.table_view_outlined),
                      title: Text('Import XLSX'),
                    ),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'export-csv',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.description_outlined),
                      title: Text('Export CSV'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'export-xlsx',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.grid_on_rounded),
                      title: Text('Export XLSX'),
                    ),
                  ),
                ],
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.check_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
          body: Column(
            children: [
              const FormulaBar(),
              const ExcelSheetTabs(),
              _GridToolbar(cubit: cubit, state: state),
              const Expanded(child: ExcelGrid()),
              const ExcelStats(),
              const ExcelChart(),
            ],
          ),
        );
      },
    );
  }
}

class _GridToolbar extends StatelessWidget {
  const _GridToolbar({required this.cubit, required this.state});

  final ExcelEditorCubit cubit;
  final ExcelEditorState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = state.excelData?.rows.length ?? 0;
    final cols = state.excelData?.columns.length ?? 0;
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          _ToolIcon(
            icon: Icons.playlist_add_rounded,
            tooltip: 'Insert row above',
            onTap: () => cubit.insertRow(at: state.activeRow),
          ),
          _ToolIcon(
            icon: Icons.remove_circle_outline_rounded,
            tooltip: 'Delete row',
            onTap: rows <= 1 ? null : () => cubit.deleteRow(),
          ),
          _ToolIcon(
            icon: Icons.arrow_upward_rounded,
            tooltip: 'Move row up',
            onTap:
                state.activeRow > 0 ? () => cubit.moveRow(state.activeRow, -1) : null,
          ),
          _ToolIcon(
            icon: Icons.arrow_downward_rounded,
            tooltip: 'Move row down',
            onTap: state.activeRow < rows - 1
                ? () => cubit.moveRow(state.activeRow, 1)
                : null,
          ),
          Container(
            width: 1,
            height: 20,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color: scheme.outlineVariant,
          ),
          _ToolIcon(
            icon: Icons.view_column_outlined,
            tooltip: 'Insert column right',
            onTap: () => cubit.insertColumn(at: state.activeCol + 1),
          ),
          _ToolIcon(
            icon: Icons.hide_source_rounded,
            tooltip: 'Delete column',
            onTap: cols <= 1 ? null : () => cubit.deleteColumn(),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(
              '$rows rows × $cols cols',
              style: FilyTypography.mono(
                size: 10.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolIcon extends StatelessWidget {
  const _ToolIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      color: scheme.onSurfaceVariant,
      icon: Icon(icon),
      onPressed: onTap,
    );
  }
}
