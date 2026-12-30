import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/zip/zip_guard.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../core/widgets/custom_toast.dart';
import '../../generated/locale_keys.g.dart';
import '../hub/device_file_inspector.dart';
import '../hub/hub_cubit.dart';

/// Phase 4 ZIP Explorer — port of `Fily-web/src/components/ZipArchiveModal`.
///
/// Pick a .zip, inspect the guarded central directory (groups, sizes,
/// warnings), preview text/image entries, batch-extract (CRC-32 verified),
/// and add Fily-openable entries to the workspace.
class ZipExplorerScreen extends StatefulWidget {
  const ZipExplorerScreen({super.key});

  @override
  State<ZipExplorerScreen> createState() => _ZipExplorerScreenState();
}

class _ZipExplorerScreenState extends State<ZipExplorerScreen> {
  HubCubit get _cubit => context.read<HubCubit>();

  Uint8List? _archive;
  ZipArchiveManifest? _manifest;

  final _filterController = TextEditingController();
  String _filter = '';

  final Set<String> _selected = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _filterController.addListener(
      () => setState(() => _filter = _filterController.text.trim()),
    );
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  // --- actions -------------------------------------------------------------

  Future<void> _pickZip() async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
      );
      if (picked.isEmpty) return;
      final file = picked.first;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selected.clear();
      });
      await _loadArchive(bytes, file.name);
    } catch (_) {
      // `_loadArchive` surfaces the specific GuardException message.
    }
  }

  Future<void> _loadArchive(Uint8List bytes, String name) async {
    setState(() {
      _busy = true;
      _archive = null;
      _manifest = null;
    });
    try {
      final manifest = await compute(
        _inspectZipIsolate,
        _ZipInspectArg(bytes: bytes, archiveName: name),
      );
      if (!mounted) return;
      setState(() {
        _archive = bytes;
        _manifest = manifest;
      });
    } on ZipGuardException catch (e) {
      if (mounted) {
        showToast(text: e.message, state: ToastStates.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _keyFor(ZipEntryMeta entry) =>
      '${entry.folderPath}/${entry.fileName}';

  void _onSelect(ZipEntryMeta entry) {
    final key = _keyFor(entry);
    final has = _selected.contains(key);
    setState(() {
      if (has) {
        _selected.remove(key);
      } else {
        _selected.add(key);
      }
    });
  }

  Future<void> _previewEntry(ZipEntryMeta entry) async {
    final bytes = _archive;
    if (bytes == null) return;
    ZipEntryPreview preview;
    try {
      preview = await Future<ZipEntryPreview>.value(
        previewZipEntry(bytes, entry),
      );
    } on ZipGuardException catch (e) {
      if (mounted) {
        showToast(text: e.message, state: ToastStates.error);
      }
      return;
    }
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FilyTypography.headline(context, size: 15),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        LocaleKeys.zip_closePreview.tr(),
                        style: FilyTypography.label(context, size: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: preview.isImage
                      ? _ImagePreview(preview)
                      : _TextPreview(preview),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _extractAndSave({required bool all}) async {
    final bytes = _archive;
    final manifest = _manifest;
    if (bytes == null || manifest == null) return;
    final targets = all
        ? manifest.entries
        : manifest.entries
            .where((e) => _selected.contains(_keyFor(e)))
            .toList();
    if (targets.isEmpty) return;
    setState(() => _busy = true);
    try {
      final extracted = await Future<List<ExtractedZipFile>>.value(
        extractZipEntriesBatch(bytes, targets),
      );
      if (!mounted) return;
      for (final f in extracted) {
        final saved = await FilePicker.saveFile(
          dialogTitle: f.entry.fileName,
          fileName: f.entry.fileName,
          bytes: f.bytes,
          mimeType: getMimeTypeForExtension(f.entry.fileName),
        );
        if (!mounted) return;
        if (saved == null) break; // cancelled — stop saving the rest
      }
      if (!mounted) return;
      showToast(
        text: LocaleKeys.zip_extracted.tr(
          namedArgs: {'n': '${extracted.length}'},
        ),
        state: ToastStates.success,
      );
    } on ZipGuardException catch (e) {
      if (mounted) {
        showToast(text: e.message, state: ToastStates.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addToWorkspace({required bool selected}) async {
    final manifest = _manifest;
    if (manifest == null) return;
    final openables = allOpenables(manifest);
    final targets = selected
        ? openables
            .where((e) => _selected.contains(_keyFor(e)))
            .toList()
        : openables;
    if (targets.isEmpty) return;
    final bytes = _archive!;
    setState(() => _busy = true);
    final before = _cubit.documents.length;
    try {
      final batch = <DeviceFileBytes>[
        for (final entry in targets)
          DeviceFileBytes(
            name: entry.fileName,
            bytes: extractZipEntryBytes(bytes, entry),
          ),
      ];
      await _cubit.importDeviceFiles(batch);
      if (!mounted) return;

      final deferred = _cubit.lastImportDeferred;
      _cubit.lastImportDeferred = null;
      if (deferred != null) {
        showToast(text: deferred, state: ToastStates.warning);
        return;
      }

      // A PDF triggered the safety-scan modal (rendered by the hub root).
      // Pop so the user sees it.
      if (_cubit.state.pendingScan != null) {
        Navigator.of(context).pop();
        return;
      }

      final added = _cubit.documents.length - before;
      showToast(
        text: LocaleKeys.zip_addedN.tr(namedArgs: {'n': '$added'}),
        state: ToastStates.success,
      );
    } catch (e) {
      if (mounted) {
        showToast(text: '$e', state: ToastStates.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Openable (non-encrypted, Fily-openable extension) entries in the
  /// manifest. Directories are already excluded by the core inspector.
  static List<ZipEntryMeta> allOpenables(ZipArchiveManifest manifest) {
    final out = <ZipEntryMeta>[];
    for (final e in manifest.entries) {
      if (e.encrypted) continue;
      if (!isFilyOpenableExtension(e.fileName)) continue;
      out.add(e);
    }
    return out;
  }

  // --- visible/grouped ------------------------------------------------------

  /// Group visible (filtered) entries by folder; root folder is `''`.
  Map<String, List<ZipEntryMeta>> _grouped() {
    final manifest = _manifest;
    if (manifest == null) return const {};
    var entries = manifest.entries;
    if (_filter.isNotEmpty) {
      final q = _filter.toLowerCase();
      entries = entries
          .where((e) =>
              e.fileName.toLowerCase().contains(q) ||
              e.folderPath.toLowerCase().contains(q))
          .toList();
    }
    final groups = <String, List<ZipEntryMeta>>{};
    for (final e in entries) {
      groups.putIfAbsent(e.folderPath, () => []).add(e);
    }
    return groups;
  }

  List<String> _groupOrder(Map<String, List<ZipEntryMeta>> groups) {
    final keys = groups.keys.toList()
      ..sort((a, b) => a.compareTo(b));
    keys.remove('');
    if (groups.containsKey('')) keys.insert(0, '');
    return keys;
  }

  // --- UI --------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final manifest = _manifest;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        leading: IconButton(
          tooltip: LocaleKeys.zip_close.tr(),
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.folder_zip_rounded,
              color: FilyColors.accent,
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.zip_title.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FilyTypography.headline(context, size: 17),
                  ),
                  if (manifest != null)
                    Text(
                      manifest.archiveName,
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
      body: manifest == null
          ? _buildEmptyBody(context, busy: _busy)
          : _buildManifestBody(context, manifest),
    );
  }

  Widget _buildEmptyBody(BuildContext context, {required bool busy}) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.archive_rounded,
              size: 56,
              color: scheme.outlineVariant,
            ),
            const SizedBox(height: 16),
            Text(
              LocaleKeys.zip_subtitle.tr(),
              style: FilyTypography.body(
                context,
                size: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: FilyColors.accent,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 44),
              ),
              onPressed: busy ? null : _pickZip,
              icon: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.upload_file_rounded, size: 18),
              label: Text(
                busy
                    ? LocaleKeys.zip_reading.tr()
                    : LocaleKeys.zip_pickZip.tr(),
                style: FilyTypography.label(context, size: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManifestBody(BuildContext context, ZipArchiveManifest manifest) {
    final scheme = Theme.of(context).colorScheme;
    final groups = _grouped();
    final order = _groupOrder(groups);
    final openables = allOpenables(manifest);
    final selectedCount =
        _selected.where((k) => k.split('/').last.isNotEmpty).length;
    final hasSelection = selectedCount > 0;

    return Column(
      children: [
        _SummaryStrip(manifest: manifest),
        if (manifest.warnings.isNotEmpty)
          for (final w in manifest.warnings)
            _WarningRow(isDark: Theme.of(context).brightness == Brightness.dark,
                text: w),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _filterController,
            style: FilyTypography.body(context, size: 13),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              hintText: LocaleKeys.zip_filterPlaceholder.tr(),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: FilyColors.accent),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      (_busy || !hasSelection) ? null : () => _extractAndSave(all: false),
                  icon: const Icon(Icons.file_open_rounded, size: 16),
                  label: Text(
                    LocaleKeys.zip_extractSelected.tr(
                        namedArgs: {'n': '$selectedCount'}),
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _extractAndSave(all: true),
                  icon: const Icon(Icons.folder_open_rounded, size: 16),
                  label: Text(
                    LocaleKeys.zip_extractAll.tr(),
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: FilyColors.success,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: (_busy || !hasSelection)
                      ? null
                      : () => _addToWorkspace(selected: true),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(
                    LocaleKeys.zip_addSelected.tr(
                        namedArgs: {'n': '$selectedCount'}),
                    style: FilyTypography.label(context, size: 11.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (openables.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed:
                    _busy ? null : () => _addToWorkspace(selected: false),
                icon: const Icon(Icons.workspaces_outlined, size: 16),
                label: Text(
                  LocaleKeys.zip_addToWorkspace.tr(),
                  style: FilyTypography.label(context, size: 12),
                ),
              ),
            ),
          ),
        Expanded(
          child: order.isEmpty
              ? Center(
                  child: Text(
                    _filter.isNotEmpty
                        ? LocaleKeys.zip_noMatch.tr()
                        : LocaleKeys.zip_noEntries.tr(),
                    style: FilyTypography.body(
                      context,
                      size: 12.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: order.length,
                  itemBuilder: (context, i) {
                    final folder = order[i];
                    final entries = groups[folder] ?? const <ZipEntryMeta>[];
                    final isRoot = folder.isEmpty;
                    return _EntryGroup(
                      folderPath: folder,
                      isRoot: isRoot,
                      entries: entries,
                      onPreview: _previewEntry,
                      onSelect: _onSelect,
                      isSelected: (e) => _selected.contains(_keyFor(e)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// --- presentational helpers ---------------------------------------------------

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.manifest});

  final ZipArchiveManifest manifest;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LocaleKeys.zip_entries.tr(
              namedArgs: {
                'n': '${manifest.entries.length}',
                'folders': '${manifest.folderCount}',
              },
            ),
            style: FilyTypography.label(context, size: 12.5),
          ),
          const SizedBox(height: 4),
          Text(
            LocaleKeys.zip_totalSize.tr(
              namedArgs: {
                'compressed': formatByteSize(manifest.totalCompressedBytes),
                'uncompressed':
                    formatByteSize(manifest.totalUncompressedBytes),
              },
            ),
            style: FilyTypography.body(
              context,
              size: 11.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningRow extends StatelessWidget {
  const _WarningRow({required this.isDark, required this.text});

  final bool isDark;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF78350F).withValues(alpha: 0.25)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(10),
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
            size: 14,
            color: FilyColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: FilyTypography.body(
                context,
                size: 11.5,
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

class _EntryGroup extends StatelessWidget {
  const _EntryGroup({
    required this.folderPath,
    required this.isRoot,
    required this.entries,
    required this.onPreview,
    required this.onSelect,
    required this.isSelected,
  });

  final String folderPath;
  final bool isRoot;
  final List<ZipEntryMeta> entries;
  final ValueChanged<ZipEntryMeta> onPreview;
  final ValueChanged<ZipEntryMeta> onSelect;
  final bool Function(ZipEntryMeta) isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              isRoot ? LocaleKeys.zip_root.tr() : folderPath,
              style: FilyTypography.label(
                context,
                size: 11,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final e in entries)
            _EntryRow(
              entry: e,
              selected: isSelected(e),
              onPreview: () => onPreview(e),
              onSelect: () => onSelect(e),
            ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.selected,
    required this.onPreview,
    required this.onSelect,
  });

  final ZipEntryMeta entry;
  final bool selected;
  final VoidCallback onPreview;
  final VoidCallback onSelect;

  static const _kindIcons = {
    ZipEntryKind.pdf: Icons.picture_as_pdf_outlined,
    ZipEntryKind.word: Icons.description_outlined,
    ZipEntryKind.excel: Icons.table_chart_outlined,
    ZipEntryKind.ppt: Icons.slideshow_outlined,
    ZipEntryKind.image: Icons.image_outlined,
    ZipEntryKind.text: Icons.article_outlined,
    ZipEntryKind.zip: Icons.folder_zip_outlined,
    ZipEntryKind.other: Icons.insert_drive_file_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canOpen = isFilyOpenableExtension(entry.fileName);
    final icon =
        _kindIcons[entry.kind] ?? Icons.insert_drive_file_outlined;
    return InkWell(
      onTap: canOpen ? onSelect : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? FilyColors.accent.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? FilyColors.accent.withValues(alpha: 0.5)
                : scheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            if (canOpen)
              Checkbox(
                value: selected,
                onChanged: (_) => onSelect(),
                activeColor: FilyColors.accent,
                visualDensity: VisualDensity.compact,
              )
            else
              const SizedBox(width: 30),
            Icon(
              entry.encrypted ? Icons.lock_outline_rounded : icon,
              size: 18,
              color: entry.encrypted
                  ? FilyColors.warning
                  : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FilyTypography.body(context, size: 12.5),
                  ),
                  Text(
                    formatByteSize(entry.uncompressedSize),
                    style: FilyTypography.body(
                      context,
                      size: 10.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (entry.encrypted)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  LocaleKeys.zip_encrypted.tr(),
                  style: FilyTypography.label(
                    context,
                    size: 10.5,
                    color: FilyColors.warning,
                  ),
                ),
              ),
            if (canOpen)
              IconButton(
                tooltip: LocaleKeys.zip_preview.tr(),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                onPressed: onPreview,
              ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview(this.preview);

  final ZipEntryPreview preview;

  @override
  Widget build(BuildContext context) {
    final bytes = preview.imageBytes;
    if (bytes == null) return const _NoPreview();
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.memory(
        bytes,
        fit: BoxFit.contain,
        gaplessPlayback: true,
      ),
    );
  }
}

class _TextPreview extends StatelessWidget {
  const _TextPreview(this.preview);

  final ZipEntryPreview preview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = preview.text;
    if (text == null) return const _NoPreview();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (preview.truncated)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                LocaleKeys.zip_truncated.tr(),
                style: FilyTypography.label(
                  context,
                  size: 10.5,
                  color: FilyColors.warning,
                ),
              ),
            ),
          Text(
            text,
            style: FilyTypography.mono(
              size: 10.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoPreview extends StatelessWidget {
  const _NoPreview();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        LocaleKeys.zip_noTextPreview.tr(),
        style: FilyTypography.body(
          context,
          size: 12,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ZipInspectArg {
  const _ZipInspectArg({
    required this.bytes,
    required this.archiveName,
  });

  final Uint8List bytes;
  final String archiveName;
}

ZipArchiveManifest _inspectZipIsolate(_ZipInspectArg arg) =>
    inspectZipArchive(arg.bytes, archiveName: arg.archiveName);
