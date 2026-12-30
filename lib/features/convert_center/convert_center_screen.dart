import 'dart:convert';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;

import '../../core/convert/converters.dart';
import '../../core/models/doc_format.dart';
import '../../core/models/fily_document.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../core/widgets/custom_toast.dart';
import '../../generated/locale_keys.g.dart';
import '../excel_editor/excel_editor_view.dart';
import '../hub/hub_cubit.dart';
import '../pdf_studio/pdf_studio.dart';
import '../ppt_viewer/ppt_viewer_view.dart';
import '../word_editor/word_editor_view.dart';

/// Phase 4 Convert Center — port of `Fily-web/src/components/ConvertCenterModal`.
///
/// Two tabs: Document Converter (workspace doc → exact Phase 4 matrix targets)
/// and Images to PDF (picked images → one image per page). Full-screen push
/// from the hub; 100% offline and in-memory.
class ConvertCenterScreen extends StatefulWidget {
  const ConvertCenterScreen({
    super.key,
    this.initialTab = ConvertTab.document,
  });

  /// Tab shown on open (web opens the images tab from the create dialog).
  final ConvertTab initialTab;

  @override
  State<ConvertCenterScreen> createState() => _ConvertCenterScreenState();
}

/// Web tabs: `convert-doc` and `images-to-pdf`.
enum ConvertTab { document, images }

/// One picked image asset (web `imageAssetInput`).
class _ImageData {
  const _ImageData({
    required this.id,
    required this.name,
    required this.bytes,
    required this.width,
    required this.height,
  });

  final String id;
  final String name;
  final Uint8List bytes;
  final int width;
  final int height;

  String get dataUrl => 'data:image/*;base64,${base64Encode(bytes)}';
}

class _ConvertCenterScreenState extends State<ConvertCenterScreen> {
  ConvertTab _tab = ConvertTab.document;

  // --- document converter ----------------------------------------------
  String? _sourceDocId;
  FilyDocument? _lastCreated;

  // --- images to pdf -----------------------------------------------------
  final List<_ImageData> _images = [];
  ImagePageSize _pageSize = ImagePageSize.fit;
  final _pdfNameController = TextEditingController();

  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  void dispose() {
    _pdfNameController.dispose();
    super.dispose();
  }

  HubCubit get _cubit => context.read<HubCubit>();

  FilyDocument? get _selectedDoc {
    final list = _cubit.documents;
    for (final d in list) {
      if (d.id == _sourceDocId) return d;
    }
    return null;
  }

  // --- images to PDF -----------------------------------------------------

  Future<void> _pickImages() async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const [
          'png',
          'jpg',
          'jpeg',
          'webp',
          'gif',
          'bmp',
          'svg',
        ],
      );
      if (picked.isEmpty) return;
      final decoded = <_ImageData>[];
      for (final f in picked) {
        final bytes = await f.readAsBytes();
        if (bytes.isEmpty) continue;
        img.Image? image;
        try {
          image = img.decodeImage(bytes);
        } catch (_) {
          image = null;
        }
        decoded.add(
          _ImageData(
            id: 'img-${decoded.length}-'
            '${DateTime.now().microsecondsSinceEpoch}',
            name: f.name,
            bytes: bytes,
            width: image?.width ?? 1000,
            height: image?.height ?? 1000,
          ),
        );
      }
      if (decoded.isNotEmpty && mounted) {
        setState(() => _images.addAll(decoded));
      }
    } catch (_) {
      // Picker cancelled or unreadable — nothing to do.
    }
  }

  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }

  // --- conversions --------------------------------------------------------

  Future<void> _runDocumentConversion(ConvertTargetFormat target) async {
    final doc = _selectedDoc;
    if (doc == null || _busy) return;
    setState(() {
      _busy = true;
    });
    try {
      final result = await executeFormatConversion(doc, target);
      if (result.workspaceDoc != null) {
        _cubit.createDocument(result.workspaceDoc!);
        setState(() => _lastCreated = result.workspaceDoc);
      }
      if (!mounted) return;
      await _pickSaveNames(result.files);
    } catch (_) {
      if (mounted) {
        showToast(
          text: LocaleKeys.convert_failed.tr(),
          state: ToastStates.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runImagesToPdf() async {
    if (_images.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final result = await convertImagesToPdf(
        [
          for (final i in _images)
            ImageAssetInput(
              id: i.id,
              name: i.name,
              dataUrl: i.dataUrl,
              width: i.width,
              height: i.height,
            ),
        ],
        outputName: _pdfNameController.text.trim().isEmpty
            ? null
            : _pdfNameController.text.trim(),
        pageSize: _pageSize,
      );
      if (result.workspaceDoc != null) {
        _cubit.createDocument(result.workspaceDoc!);
        setState(() => _lastCreated = result.workspaceDoc);
      }
      if (!mounted) return;
      await _pickSaveNames(result.files);
      if (!mounted) return;
    } catch (_) {
      if (mounted) {
        showToast(
          text: LocaleKeys.convert_failed.tr(),
          state: ToastStates.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Web: save every generated file; multi-file targets (page images) get a
  /// save dialog per file in order.
  Future<void> _pickSaveNames(List<ConvertedOutputFile> files) async {
    if (files.isEmpty) return;
    for (final f in files) {
      final saved = await FilePicker.saveFile(
        dialogTitle: LocaleKeys.convert_download.tr(
          namedArgs: {'n': f.filename},
        ),
        fileName: f.filename,
        bytes: f.bytes,
        mimeType: f.format.mimeType,
      );
      if (!mounted) return;
      if (saved == null) {
        // User cancelled — stop the remaining saves, keep the workspace doc.
        return;
      }
    }
  }

  void _openInFily(FilyDocument doc) {
    final Widget screen = switch (doc.format) {
      DocFormat.pdf => PdfStudioScreen(doc: doc),
      DocFormat.excel => ExcelEditorView(docId: doc.id),
      DocFormat.word => WordEditorView(docId: doc.id),
      DocFormat.ppt => PptViewerView(docId: doc.id),
    };
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  // --- UI ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        leading: IconButton(
          tooltip: LocaleKeys.convert_close.tr(),
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            const Icon(Icons.swap_horiz_rounded,
                color: FilyColors.accent, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.convert_title.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FilyTypography.headline(context, size: 17),
                  ),
                  Text(
                    LocaleKeys.convert_subtitle.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FilyTypography.body(
                      context,
                      size: 11.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _tabBar(context),
          Expanded(
            child: _tab == ConvertTab.document
                ? _buildDocumentTab(context)
                : _buildImagesTab(context),
          ),
        ],
      ),
    );
  }

  Widget _tabBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final (tab, label) in [
            (ConvertTab.document, LocaleKeys.convert_tabConvert.tr()),
            (ConvertTab.images, LocaleKeys.convert_tabImages.tr()),
          ])
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () => setState(() => _tab = tab),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: _tab == tab
                        ? FilyColors.accent
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FilyTypography.label(
                      context,
                      size: 12,
                      color: _tab == tab ? Colors.white : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- document converter tab ---------------------------------------------

  Widget _buildDocumentTab(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final doc = _selectedDoc;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            LocaleKeys.convert_source.tr(),
            style: FilyTypography.label(
              context,
              size: 11.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          if (_cubit.documents.isEmpty)
            _Card(
              child: Text(
                LocaleKeys.convert_noDocs.tr(),
                style: FilyTypography.body(
                  context,
                  size: 12.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else
            _ListTileDropdown<String>(
              selected:
                  _sourceDocId ?? _cubit.documents.first.id,
              options: [
                for (final d in _cubit.documents)
                  _DropdownOption(
                    value: d.id,
                    label: d.name,
                    trailing: Icon(_formatIconFor(d.format), size: 16),
                  ),
              ],
              onChanged: (v) => setState(() => _sourceDocId = v),
            ),
          if (doc != null) ...[
            if (_lastCreated != null) ...[
              const SizedBox(height: 18),
              _ResultBanner(
                filename: _lastCreated!.name,
                onOpenInFily: () => _openInFily(_lastCreated!),
              ),
            ],
            const SizedBox(height: 18),
            Text(
              LocaleKeys.convert_target.tr(),
              style: FilyTypography.label(
                context,
                size: 11.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final target in availableConversions(doc.format))
                  _TargetChip(
                    target: target,
                    busy: _busy,
                    onTap: () => _runDocumentConversion(target),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              LocaleKeys.convert_targets.tr(),
              style: FilyTypography.label(
                context,
                size: 11.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            _Card(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final target in availableConversions(doc.format))
                    Text(
                      '${target.extension.toUpperCase()} — ${_tgtLabel(target)}',
                      style: FilyTypography.body(
                        context,
                        size: 11.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- images to PDF tab ---------------------------------------------------

  Widget _buildImagesTab(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.convert_imagesTitle.tr(),
                  style: FilyTypography.label(context, size: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  LocaleKeys.convert_imagesDesc.tr(),
                  style: FilyTypography.body(
                    context,
                    size: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: FilyColors.accent,
              foregroundColor: Colors.white,
            ),
            onPressed: _busy ? null : _pickImages,
            icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
            label: Text(
              LocaleKeys.convert_pickImages.tr(),
              style: FilyTypography.label(context, size: 13),
            ),
          ),
          if (_images.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              LocaleKeys.convert_imagesReady.tr(
                namedArgs: {'n': '${_images.length}'},
              ),
              style: FilyTypography.label(
                context,
                size: 11.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.9,
              ),
              itemCount: _images.length,
              itemBuilder: (context, i) => _ImageThumb(
                data: _images[i],
                onRemove: () => _removeImage(i),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            LocaleKeys.convert_pageSize.tr(),
            style: FilyTypography.label(
              context,
              size: 11.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                label: LocaleKeys.convert_pageSizeFit.tr(),
                active: _pageSize == ImagePageSize.fit,
                onTap: () => setState(() => _pageSize = ImagePageSize.fit),
              ),
              _Chip(
                label: LocaleKeys.convert_pageSizeA4.tr(),
                active: _pageSize == ImagePageSize.a4,
                onTap: () => setState(() => _pageSize = ImagePageSize.a4),
              ),
              _Chip(
                label: LocaleKeys.convert_pageSizeLetter.tr(),
                active: _pageSize == ImagePageSize.letter,
                onTap: () =>
                    setState(() => _pageSize = ImagePageSize.letter),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            LocaleKeys.convert_pdfName.tr(),
            style: FilyTypography.label(
              context,
              size: 11.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _pdfNameController,
            style: FilyTypography.body(context, size: 13),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              hintText: LocaleKeys.convert_pdfNamePlaceholder.tr(),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: FilyColors.accent),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: FilyColors.accent,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
            ),
            onPressed:
                (_busy || _images.isEmpty) ? null : _runImagesToPdf,
            icon: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf_rounded, size: 18),
            label: Text(
              _busy
                  ? LocaleKeys.convert_convertingPdf.tr()
                  : LocaleKeys.convert_convertPdf.tr(),
              style: FilyTypography.label(context, size: 14),
            ),
          ),
          if (_images.isEmpty && !_busy) ...[
            const SizedBox(height: 8),
            Text(
              LocaleKeys.convert_noImages.tr(),
              textAlign: TextAlign.center,
              style: FilyTypography.body(
                context,
                size: 11.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _formatIconFor(DocFormat format) => switch (format) {
        DocFormat.pdf => Icons.picture_as_pdf_outlined,
        DocFormat.word => Icons.description_outlined,
        DocFormat.excel => Icons.table_chart_outlined,
        DocFormat.ppt => Icons.slideshow_outlined,
      };

  String _tgtLabel(ConvertTargetFormat target) {
    final key = switch (target) {
      ConvertTargetFormat.pdf => LocaleKeys.convert_tgt_pdf,
      ConvertTargetFormat.docx => LocaleKeys.convert_tgt_docx,
      ConvertTargetFormat.xlsx => LocaleKeys.convert_tgt_xlsx,
      ConvertTargetFormat.pptx => LocaleKeys.convert_tgt_pptx,
      ConvertTargetFormat.png => LocaleKeys.convert_tgt_png,
      ConvertTargetFormat.jpeg => LocaleKeys.convert_tgt_jpeg,
      ConvertTargetFormat.webp => LocaleKeys.convert_tgt_webp,
      ConvertTargetFormat.md => LocaleKeys.convert_tgt_md,
      ConvertTargetFormat.txt => LocaleKeys.convert_tgt_txt,
      ConvertTargetFormat.csv => LocaleKeys.convert_tgt_csv,
      ConvertTargetFormat.html => LocaleKeys.convert_tgt_html,
      ConvertTargetFormat.json => LocaleKeys.convert_tgt_json,
    };
    return key.tr();
  }
}

// --- small presentational helpers -----------------------------------------

/// Dropdown-styled list of workspace docs (source picker).
class _ListTileDropdown<T> extends StatelessWidget {
  const _ListTileDropdown({
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  final T selected;
  final List<_DropdownOption<T>> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final picked = options
        .firstWhere((o) => o.value == selected, orElse: () => options.first);
    return _Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          // Simple single-selection list: tapping opens a bottom sheet.
          _pickSheetBuilder(context, scheme, picked);
        },
        child: Row(
          children: [
            picked.trailing,
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                picked.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FilyTypography.body(context, size: 13),
              ),
            ),
            Icon(
              Icons.expand_more_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  void _pickSheetBuilder(
    BuildContext context,
    ColorScheme scheme,
    _DropdownOption<dynamic> picked,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: scheme.surface,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            for (final option in options)
              ListTile(
                leading: option.trailing,
                title: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.body(context, size: 13.5),
                ),
                trailing: option.value == picked.value
                    ? const Icon(
                        Icons.check_rounded,
                        color: FilyColors.accent,
                        size: 18,
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  onChanged(option.value);
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _DropdownOption<T> {
  const _DropdownOption({
    required this.value,
    required this.label,
    required this.trailing,
  });

  final T value;
  final String label;
  final Icon trailing;
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? FilyColors.accent : scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? FilyColors.accent : scheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: FilyTypography.label(
            context,
            size: 11.5,
            color: active ? Colors.white : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _TargetChip extends StatelessWidget {
  const _TargetChip({
    required this.target,
    required this.busy,
    required this.onTap,
  });

  final ConvertTargetFormat target;
  final bool busy;
  final VoidCallback onTap;

  static const _formats = {
    ConvertTargetFormat.pdf: (Icons.picture_as_pdf_outlined, FilyColors.docPdf),
    ConvertTargetFormat.docx: (
      Icons.description_outlined,
      FilyColors.docWord
    ),
    ConvertTargetFormat.xlsx: (
      Icons.table_chart_outlined,
      FilyColors.docExcel
    ),
    ConvertTargetFormat.pptx: (
      Icons.slideshow_outlined,
      FilyColors.docPpt
    ),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = _formats[target] ??
        (Icons.image_outlined, FilyColors.accent);
    return ActionChip(
      avatar: Icon(icon, size: 14, color: color),
      label: Text(
        target.extension.toUpperCase(),
        style: FilyTypography.label(context, size: 11.5),
      ),
      side: BorderSide(color: scheme.outlineVariant),
      onPressed: busy ? null : onTap,
    );
  }
}

/// Green success banner with an "Open in Fily" action after a conversion.
class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.filename, required this.onOpenInFily});

  final String filename;
  final VoidCallback onOpenInFily;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF6EE7B7).withValues(alpha: 0.12)
            : const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? const Color(0xFF6EE7B7).withValues(alpha: 0.35)
              : const Color(0xFFA7F3D0),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: isDark ? const Color(0xFF6EE7B7) : FilyColors.success,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.convert_done.tr(),
                  style: FilyTypography.label(
                    context,
                    size: 12.5,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : FilyColors.success,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  filename,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.body(
                    context,
                    size: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onOpenInFily,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 36),
              side: BorderSide(
                color: isDark
                    ? const Color(0xFF6EE7B7).withValues(alpha: 0.5)
                    : FilyColors.success.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              LocaleKeys.convert_openInFily.tr(),
              style: FilyTypography.label(
                context,
                size: 11.5,
                color: isDark
                    ? const Color(0xFF6EE7B7)
                    : FilyColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageThumb extends StatelessWidget {
  const _ImageThumb({required this.data, this.onRemove});

  final _ImageData data;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(
            data.bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(2),
                color: Colors.black54,
                child: const Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            color: Colors.black54,
            child: Text(
              data.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FilyTypography.label(
                context,
                size: 9,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
