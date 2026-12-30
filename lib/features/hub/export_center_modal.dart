import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/convert/converters.dart';
import '../../core/di/injection.dart';
import '../../core/export/export_center.dart';
import '../../core/models/doc_format.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/workspace_models.dart';
import '../../core/pdf/pdf_export_options.dart' as opts;
import '../../core/storage/workspace_store.dart';
import '../../core/zip/zip_guard.dart' show formatByteSize;
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../core/widgets/custom_toast.dart';
import '../../generated/locale_keys.g.dart';

/// Phase 4 Export Center — port of `Fily-web/src/components/ExportCenterModal`.
///
/// Produces a clean/safe PDF (or native re-export for Office documents), shows
/// the copyable SHA-256 of the emitted bytes, saves via FilePicker, and logs
/// `SessionAction.export`. Mount with `showDialog` so it behaves like the
/// other hub modals.
class ExportCenterModal extends StatefulWidget {
  const ExportCenterModal({
    super.key,
    required this.doc,
  });

  final FilyDocument doc;

  static Future<void> show(
    BuildContext context, {
    required FilyDocument doc,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ExportCenterModal(doc: doc),
    );
  }

  @override
  State<ExportCenterModal> createState() => _ExportCenterModalState();
}

class _ExportCenterModalState extends State<ExportCenterModal> {
  FilyDocument get doc => widget.doc;
  bool get _isPdf => doc.format == DocFormat.pdf;

  final _watermarkController = TextEditingController();
  final _rangeController = TextEditingController(text: '1');

  bool _stripMetadata = true;
  bool _watermarkEnabled = false;
  double _watermarkOpacity = 0.35;
  opts.PdfExportMode _mode = opts.PdfExportMode.safeCopy;
  opts.PdfExportPageScope _scope = opts.PdfExportPageScope.all;
  opts.PdfExportQuality _quality = opts.PdfExportQuality.standard;

  bool _busy = false;
  ExportedFile? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    _watermarkController.text = defaultWatermarkText(arabic: isAr);
  }

  @override
  void dispose() {
    _watermarkController.dispose();
    _rangeController.dispose();
    super.dispose();
  }

  /// Effective PDF export options for the current control values.
  opts.PdfExportOptions get _pdfOptions => opts.PdfExportOptions(
        mode: _mode,
        stripMetadata: _stripMetadata,
        watermarkText: _watermarkEnabled
            ? (_watermarkController.text.trim().isEmpty
                ? null
                : _watermarkController.text.trim())
            : null,
        watermarkOpacity: _watermarkEnabled ? _watermarkOpacity : 0.35,
        pageNumbers: _isPdf
            ? resolveExportPageNumbers(
                doc.pdfData!,
                scope: _scope,
                customRange: _rangeController.text,
              )
            : null,
        quality: _quality,
      );

  void _copyHash() {
    final result = _result;
    if (result == null) return;
    Clipboard.setData(ClipboardData(text: result.sha256));
    if (mounted) {
      showToast(
        text: LocaleKeys.export_hashCopied.tr(),
        state: ToastStates.success,
      );
    }
  }

  Future<void> _generate() async {
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await buildDocumentExport(doc, pdfOptions: _pdfOptions);
      if (!mounted) return;
      setState(() => _result = result);
      sl<WorkspaceStore>().log(
        action: SessionAction.export,
        detail: 'Exported ${result.filename}',
      );
    } catch (_) {
      if (!mounted) return;
      setState(
        () =>
            _error = _isPdf
                ? LocaleKeys.export_exportFailedPdf.tr()
                : LocaleKeys.export_exportFailed.tr(),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Generates an alternate-format export by delegating to the core converter
  /// (reuses `executeFormatConversion`, so bytes + SHA-256 are identical to
  /// what the Convert Center emits for the same target).
  Future<void> _exportAlt(ConvertTargetFormat target) async {
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final opts_ = ConversionOptions(
        pageNumbers: _isPdf
            ? resolveExportPageNumbers(
                doc.pdfData!,
                scope: _scope,
                customRange: _rangeController.text,
              )
            : null,
      );
      final result =
          await executeFormatConversion(doc, target, options: opts_);
      if (result.files.isEmpty || !mounted) return;
      final first = result.files.first;
      setState(() {
        _result = ExportedFile(
          filename: first.filename,
          bytes: first.bytes,
          sha256: first.sha256,
          format: first.format.extension,
        );
      });
      sl<WorkspaceStore>().log(
        action: SessionAction.export,
        detail: 'Exported ${first.filename}',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = LocaleKeys.export_exportFailed.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final result = _result;
    if (result == null) return;
    setState(() => _busy = true);
    try {
      final saved = await FilePicker.saveFile(
        dialogTitle: LocaleKeys.export_save.tr(),
        fileName: result.filename,
        bytes: result.bytes,
        mimeType: _mimeTypeFor(result.format),
      );
      if (!mounted) return;
      if (saved == null) {
        showToast(
          text: LocaleKeys.export_saveCancelled.tr(),
          state: ToastStates.warning,
        );
        return;
      }
      showToast(
        text: LocaleKeys.export_saved.tr(),
        state: ToastStates.success,
      );
    } catch (_) {
      if (mounted) {
        showToast(
          text: LocaleKeys.export_saveFailed.tr(),
          state: ToastStates.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // --- UI ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pendingRedactions = doc.pdfData?.pendingRedactions ?? 0;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
              child: Material(
                color: scheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(context),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (pendingRedactions > 0) ...[
                              _AmberBlock(
                                text: LocaleKeys.export_pendingRedaction.tr(
                                  namedArgs: {'n': '$pendingRedactions'},
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            _checklistCard(context),
                            const SizedBox(height: 10),
                            _altCard(context),
                            if (_error != null) ...[
                              const SizedBox(height: 10),
                              _ErrorBlock(text: _error!),
                            ],
                            if (_result != null) ...[
                              const SizedBox(height: 10),
                              _resultCard(context),
                            ],
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                    _footer(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.download_rounded,
            color: FilyColors.accent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${LocaleKeys.export_title.tr()} · ${doc.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.headline(context, size: 17),
                ),
                const SizedBox(height: 2),
                Text(
                  LocaleKeys.export_subtitle.tr(),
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
          IconButton(
            tooltip: LocaleKeys.export_close.tr(),
            icon: const Icon(Icons.close_rounded, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _checklistCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_rounded,
                size: 16,
                color: isDark
                    ? const Color(0xFF6EE7B7)
                    : FilyColors.success,
              ),
              const SizedBox(width: 6),
              Text(
                LocaleKeys.export_checklist.tr(),
                style: FilyTypography.label(context, size: 12.5),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isPdf) ...[
            _CheckboxRow(
              label: LocaleKeys.export_scrubMetadata.tr(),
              value: _stripMetadata,
              onChanged: (v) => setState(() => _stripMetadata = v),
            ),
            const SizedBox(height: 10),
            _CheckboxRow(
              label: LocaleKeys.export_addWatermark.tr(),
              value: _watermarkEnabled,
              onChanged: (v) => setState(() => _watermarkEnabled = v),
            ),
            if (_watermarkEnabled) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _watermarkController,
                style: FilyTypography.body(context, size: 13),
                decoration: _inputDecoration(context,
                    hint: LocaleKeys.export_watermarkPlaceholder.tr(),
                    radius: 10),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.export_watermarkOpacity.tr(),
                      style: FilyTypography.label(context, size: 11.5),
                    ),
                  ),
                  Text(
                    '${(_watermarkOpacity * 100).round()}%',
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                ],
              ),
              Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Slider(
                  value: _watermarkOpacity,
                  min: 0.05,
                  max: 0.9,
                  onChanged: (v) => setState(() => _watermarkOpacity = v),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              LocaleKeys.export_mode.tr(),
              style: FilyTypography.label(
                context,
                size: 11.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            SegmentedButton<opts.PdfExportMode>(
              segments: [
                ButtonSegment(
                  value: opts.PdfExportMode.safeCopy,
                  label: Text(
                    LocaleKeys.export_modeSafeCopy.tr(),
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                ),
                ButtonSegment(
                  value: opts.PdfExportMode.rasterized,
                  label: Text(
                    LocaleKeys.export_modeRasterized.tr(),
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                ),
                ButtonSegment(
                  value: opts.PdfExportMode.standard,
                  label: Text(
                    LocaleKeys.export_modeStandard.tr(),
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  LocaleKeys.export_pages.tr(),
                  style: FilyTypography.label(
                    context,
                    size: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                _ScopeChip(
                  label: LocaleKeys.export_pagesAll.tr(),
                  active: _scope == opts.PdfExportPageScope.all,
                  onTap: () =>
                      setState(() => _scope = opts.PdfExportPageScope.all),
                ),
                _ScopeChip(
                  label: LocaleKeys.export_pagesCurrent.tr(),
                  active: _scope == opts.PdfExportPageScope.current,
                  onTap: () => setState(
                    () => _scope = opts.PdfExportPageScope.current,
                  ),
                ),
                _ScopeChip(
                  label: LocaleKeys.export_pagesRange.tr(),
                  active: _scope == opts.PdfExportPageScope.custom,
                  onTap: () =>
                      setState(() => _scope = opts.PdfExportPageScope.custom),
                ),
                if (_scope == opts.PdfExportPageScope.custom)
                  SizedBox(
                    width: 90,
                    child: Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: TextField(
                        controller: _rangeController,
                        style: FilyTypography.mono(
                          size: 11.5,
                          color: scheme.onSurface,
                        ),
                        decoration: _inputDecoration(
                          context,
                          hint: LocaleKeys.export_pagesRangePlaceholder.tr(),
                          radius: 8,
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                Text(
                  LocaleKeys.export_quality.tr(),
                  style: FilyTypography.label(
                    context,
                    size: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                _ScopeChip(
                  label: LocaleKeys.export_qualityHd.tr(),
                  active: _quality == opts.PdfExportQuality.standard,
                  isActiveColor: FilyColors.success,
                  onTap: () => setState(
                    () => _quality = opts.PdfExportQuality.standard,
                  ),
                ),
                _ScopeChip(
                  label: LocaleKeys.export_qualityCompact.tr(),
                  active: _quality == opts.PdfExportQuality.compact,
                  isActiveColor: FilyColors.success,
                  onTap: () => setState(
                    () => _quality = opts.PdfExportQuality.compact,
                  ),
                ),
              ],
            ),
          ] else ...[
            _Note(text: LocaleKeys.export_nativeNote.tr()),
            const SizedBox(height: 8),
            _formatNotes(context),
          ],
        ],
      ),
    );
  }

  Widget _formatNotes(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final notes = <String>[
      if (doc.format == DocFormat.excel) ...[
        LocaleKeys.export_excelCsvNote.tr(),
        LocaleKeys.export_excelXlsxNote.tr(),
      ],
      if (doc.format == DocFormat.word || doc.format == DocFormat.ppt)
        LocaleKeys.export_textSnapNote.tr(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final note in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '•  $note',
              style: FilyTypography.body(
                context,
                size: 12,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _altCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final targets = switch (doc.format) {
      DocFormat.pdf => const [
          ConvertTargetFormat.txt,
          ConvertTargetFormat.md,
          ConvertTargetFormat.html,
          ConvertTargetFormat.json,
        ],
      DocFormat.word => const [
          ConvertTargetFormat.pdf,
          ConvertTargetFormat.txt,
          ConvertTargetFormat.md,
          ConvertTargetFormat.html,
          ConvertTargetFormat.json,
        ],
      DocFormat.excel => const [
          ConvertTargetFormat.pdf,
          ConvertTargetFormat.csv,
          ConvertTargetFormat.md,
          ConvertTargetFormat.html,
          ConvertTargetFormat.json,
        ],
      DocFormat.ppt => const [
          ConvertTargetFormat.pdf,
          ConvertTargetFormat.txt,
          ConvertTargetFormat.md,
          ConvertTargetFormat.html,
          ConvertTargetFormat.json,
        ],
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocaleKeys.export_altExports.tr(),
            style: FilyTypography.label(context, size: 12.5),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final target in targets)
                ActionChip(
                  label: Text(
                    _altLabel(target),
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                  onPressed: _busy ? null : () => _exportAlt(target),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final result = _result!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFFE7F6EE).withValues(alpha: 0.12)
            : const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? const Color(0xFF6EE7B7).withValues(alpha: 0.35)
              : const Color(0xFFA7F3D0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: isDark
                    ? const Color(0xFF6EE7B7)
                    : FilyColors.success,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  LocaleKeys.export_done.tr(),
                  style: FilyTypography.label(
                    context,
                    size: 12.5,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : FilyColors.success,
                  ),
                ),
              ),
              Text(
                formatByteSize(result.bytes.length),
                style: FilyTypography.label(context, size: 11.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${LocaleKeys.export_sha256Label.tr()}: ${result.sha256}',
                    style: FilyTypography.mono(
                      size: 10.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: LocaleKeys.export_copyHash.tr(),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  onPressed: _copyHash,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final hasResult = _result != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: FilyColors.accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
        ),
        onPressed: _busy ? null : (hasResult ? _save : _generate),
        icon: _busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(
                hasResult
                    ? Icons.save_alt_rounded
                    : Icons.auto_awesome_rounded,
                size: 18,
              ),
        label: Text(
          _busy
              ? (hasResult
                  ? LocaleKeys.export_saving.tr()
                  : LocaleKeys.export_generating.tr())
              : (hasResult
                  ? LocaleKeys.export_save.tr()
                  : LocaleKeys.export_generate.tr()),
          style: FilyTypography.label(context, size: 14),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String hint,
    required double radius,
  }) {
    final scheme = Theme.of(context).colorScheme;
    OutlineInputBorder border(double r) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(r),
          borderSide: BorderSide(color: scheme.outlineVariant),
        );
    return InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: scheme.surface,
      border: border(radius),
      enabledBorder: border(radius),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: FilyColors.accent),
      ),
    );
  }

  String _altLabel(ConvertTargetFormat target) => switch (target) {
        ConvertTargetFormat.pdf => LocaleKeys.export_altPdf.tr(),
        ConvertTargetFormat.txt => LocaleKeys.export_altTxt.tr(),
        ConvertTargetFormat.md => LocaleKeys.export_altMd.tr(),
        ConvertTargetFormat.html => LocaleKeys.export_altHtml.tr(),
        ConvertTargetFormat.json => LocaleKeys.export_altJson.tr(),
        ConvertTargetFormat.csv => LocaleKeys.export_altCsv.tr(),
        _ => target.extension.toUpperCase(),
      };

  String _mimeTypeFor(String format) {
    for (final f in ConvertTargetFormat.values) {
      if (f.extension == format) return f.mimeType;
    }
    return 'application/octet-stream';
  }
}

// --- small presentational helpers ---------------------------------------

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.isActiveColor,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color? isActiveColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeColor = isActiveColor ?? FilyColors.accent;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? activeColor : scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? activeColor : scheme.outlineVariant,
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

class _CheckboxRow extends StatelessWidget {
  const _CheckboxRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: value,
          onChanged: (v) => onChanged(v ?? false),
          activeColor: FilyColors.accent,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(label, style: FilyTypography.body(context, size: 12.5)),
        ),
      ],
    );
  }
}

class _AmberBlock extends StatelessWidget {
  const _AmberBlock({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF78350F).withValues(alpha: 0.25)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? const Color(0xFFB45309).withValues(alpha: 0.5)
              : FilyColors.warning.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: FilyColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: FilyTypography.body(
                context,
                size: 12,
                color: isDark
                    ? const Color(0xFFFCD34D)
                    : const Color(0xFF78350F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBlock extends StatelessWidget {
  const _ErrorBlock({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF7F1D1D).withValues(alpha: 0.3)
            : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FilyColors.error.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: FilyTypography.label(
          context,
          size: 12,
          color: isDark ? const Color(0xFFFCA5A5) : FilyColors.error,
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text,
      style: FilyTypography.body(
        context,
        size: 12,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
