import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/models/word_models.dart';
import '../../core/storage/workspace_store.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'typography_toolbar.dart';
import 'word_comments.dart';
import 'word_count.dart';
import 'word_editor_cubit.dart';
import 'word_find_replace.dart';
import 'word_section_editor.dart';

class WordEditorView extends StatelessWidget {
  final String docId;

  const WordEditorView({super.key, required this.docId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WordEditorCubit(
        workspace: sl<WorkspaceStore>(),
        docId: docId,
      ),
      child: const _WordEditorScaffold(),
    );
  }
}

class _WordEditorScaffold extends StatefulWidget {
  const _WordEditorScaffold();

  @override
  State<_WordEditorScaffold> createState() => _WordEditorScaffoldState();
}

class _WordEditorScaffoldState extends State<_WordEditorScaffold> {
  bool _showComments = true;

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

  Future<void> _import(WordEditorCubit cubit) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['txt', 'md', 'markdown', 'docx', 'json'],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      cubit.importFile(file.name, bytes);
      _toast('Imported ${file.name}');
    } catch (e) {
      _toast('Import failed: $e', error: true);
    }
  }

  Future<void> _export(WordEditorCubit cubit, String ext) async {
    try {
      final bytes = cubit.exportBytes(ext);
      if (bytes.isEmpty) return;
      final name = cubit.state.docName.isNotEmpty
          ? cubit.state.docName
          : 'document.docx';
      final base = name.replaceFirst(RegExp(r'\.[^.]+$'), '');
      final mime = switch (ext) {
        'docx' =>
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'json' => 'application/json',
        'md' || 'markdown' => 'text/markdown',
        _ => 'text/plain',
      };
      final saved = await FilePicker.saveFile(
        fileName: '$base.$ext',
        bytes: Uint8List.fromList(bytes),
        mimeType: mime,
      );
      if (saved != null) _toast('Exported $base.$ext');
    } catch (e) {
      _toast('Export failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WordEditorCubit, WordEditorState>(
      builder: (context, state) {
        final cubit = context.read<WordEditorCubit>();
        final commentCount = state.wordData?.comments.length ?? 0;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.docName.isNotEmpty ? state.docName : 'Document',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.headline(context, size: 16),
                ),
                Text(
                  '${state.wordData?.sections.length ?? 0} sections · ${state.wordData?.wordCount ?? 0} words',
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
              IconButton(
                tooltip: _showComments ? 'Hide comments' : 'Show comments',
                icon: Badge(
                  isLabelVisible: commentCount > 0,
                  label: Text('$commentCount'),
                  child: Icon(
                    _showComments
                        ? Icons.forum_rounded
                        : Icons.forum_outlined,
                  ),
                ),
                onPressed: () => setState(() => _showComments = !_showComments),
              ),
              PopupMenuButton<String>(
                tooltip: 'Import',
                icon: const Icon(Icons.file_open_outlined),
                onSelected: (_) => _import(cubit),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'import',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.upload_file_rounded),
                      title: Text('Import file'),
                      subtitle: Text('TXT · MD · DOCX · JSON'),
                    ),
                  ),
                ],
              ),
              PopupMenuButton<String>(
                tooltip: 'Export',
                icon: const Icon(Icons.ios_share_rounded),
                onSelected: (ext) => _export(cubit, ext),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'docx',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.description_rounded),
                      title: Text('Export DOCX'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'txt',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.notes_rounded),
                      title: Text('Export TXT'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'md',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.article_outlined),
                      title: Text('Export Markdown'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'json',
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.data_object_rounded),
                      title: Text('Export JSON'),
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
              const TypographyToolbar(),
              if (state.wordData != null) const _WordHeader(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final sideWidth =
                        (constraints.maxWidth * 0.32).clamp(240.0, 320.0);
                    return Row(
                      children: [
                        const Expanded(
                          child: ColoredBox(
                            color: Color(0xFFF1F5F9),
                            child: WordSectionEditor(),
                          ),
                        ),
                        if (_showComments)
                          SizedBox(width: sideWidth, child: const WordComments()),
                      ],
                    );
                  },
                ),
              ),
              const WordFindReplace(),
              const WordCount(),
            ],
          ),
        );
      },
    );
  }
}

/// Editable title / subtitle / footer band above the sections.
class _WordHeader extends StatefulWidget {
  const _WordHeader();

  @override
  State<_WordHeader> createState() => _WordHeaderState();
}

class _WordHeaderState extends State<_WordHeader> {
  final _titleCtrl = TextEditingController();
  final _subtitleCtrl = TextEditingController();
  final _footerCtrl = TextEditingController();
  String _lastTitle = '';
  String _lastSubtitle = '';
  String _lastFooter = '';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  void _sync(WordData word) {
    if (word.title != _lastTitle && word.title != _titleCtrl.text) {
      _titleCtrl.value = TextEditingValue(
        text: word.title,
        selection: TextSelection.collapsed(offset: word.title.length),
      );
    }
    if (word.subtitle != _lastSubtitle &&
        word.subtitle != _subtitleCtrl.text) {
      _subtitleCtrl.value = TextEditingValue(
        text: word.subtitle,
        selection: TextSelection.collapsed(offset: word.subtitle.length),
      );
    }
    final footer = word.footerText ?? '';
    if (footer != _lastFooter && footer != _footerCtrl.text) {
      _footerCtrl.value = TextEditingValue(
        text: footer,
        selection: TextSelection.collapsed(offset: footer.length),
      );
    }
    _lastTitle = word.title;
    _lastSubtitle = word.subtitle;
    _lastFooter = footer;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WordEditorCubit, WordEditorState>(
      builder: (context, state) {
        final word = state.wordData;
        if (word == null) return const SizedBox.shrink();
        _sync(word);
        final cubit = context.read<WordEditorCubit>();
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            children: [
              TextField(
                controller: _titleCtrl,
                onChanged: cubit.setTitle,
                style: FilyTypography.headline(
                  context,
                  size: 20,
                  weight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Document title',
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _subtitleCtrl,
                      onChanged: cubit.setSubtitle,
                      style: FilyTypography.body(
                        context,
                        size: 12.5,
                        color: scheme.onSurfaceVariant,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Subtitle',
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _footerCtrl,
                      onChanged: (v) => cubit.setFooter(v.isEmpty ? null : v),
                      style: FilyTypography.body(
                        context,
                        size: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Footer text',
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
