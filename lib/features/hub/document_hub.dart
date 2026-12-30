import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/localization/meta_localizer.dart';
import '../../core/models/doc_format.dart';
import '../../core/models/drive_source.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/hub_bottom_tab.dart';
import '../../core/models/pdf_models.dart';
import '../../core/models/workspace_models.dart';
import '../../core/storage/idle_privacy_guard.dart';
import '../../core/storage/offline_vault_service.dart';
import '../../core/storage/settings_store.dart';
import '../../core/storage/workspace_store.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../core/widgets/custom_toast.dart';
import '../../generated/locale_keys.g.dart';
import '../convert_center/convert_center_screen.dart';
import '../excel_editor/excel_editor_view.dart';
import '../pdf_studio/pdf_studio.dart';
import '../pdf_studio/pdf_tools_modal.dart';
import '../ppt_viewer/ppt_viewer_view.dart';
import '../splash/presentation/views/splash_view.dart';
import '../word_editor/word_editor_view.dart';
import '../zip_explorer/zip_explorer_screen.dart';
import 'create_document_modal.dart';
import 'device_file_inspector.dart';
import 'export_center_modal.dart';
import 'hub_cubit.dart';
import 'pdf_safety_modal.dart';
import 'signature_pad_modal.dart';

/// Phase 1 full 4-tab Fily Document Hub (port of `DocumentHub.tsx`).
class DocumentHubView extends StatelessWidget {
  const DocumentHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HubCubit(
        workspace: sl<WorkspaceStore>(),
        settings: sl<SettingsStore>(),
      ),
      child: const _DocumentHubScaffold(),
    );
  }
}

class _DocumentHubScaffold extends StatefulWidget {
  const _DocumentHubScaffold();

  @override
  State<_DocumentHubScaffold> createState() => _DocumentHubScaffoldState();
}

class _DocumentHubScaffoldState extends State<_DocumentHubScaffold> {
  static const List<String> _importExtensions = [
    'zip',
    'pdf',
    'docx',
    'xlsx',
    'xls',
    'csv',
    'txt',
    'md',
    'markdown',
    'json',
    'html',
    'htm',
    'png',
    'jpg',
    'jpeg',
    'webp',
    'gif',
    'bmp',
    'svg',
  ];

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  AppLanguage _appLang(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar'
          ? AppLanguage.ar
          : AppLanguage.en;

  void _openDoc(FilyDocument doc, {String? intent}) {
    final cubit = context.read<HubCubit>();
    cubit.openDocument(doc);
    final Widget screen = switch (doc.format) {
      DocFormat.pdf =>
        PdfStudioScreen(doc: doc, initialIntent: intent),
      DocFormat.excel => ExcelEditorView(docId: doc.id),
      DocFormat.word => WordEditorView(docId: doc.id),
      DocFormat.ppt =>
        PptViewerView(docId: doc.id, initialIntent: intent),
    };
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _openConvertCenter({ConvertTab tab = ConvertTab.document}) {
    final cubit = context.read<HubCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: ConvertCenterScreen(initialTab: tab),
        ),
      ),
    );
  }

  void _openZipExplorer() {
    final cubit = context.read<HubCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const ZipExplorerScreen(),
        ),
      ),
    );
  }

  void _openExportCenter(FilyDocument doc) {
    ExportCenterModal.show(context, doc: doc);
  }

  void _openPdfToolsModal() {
    final cubit = context.read<HubCubit>();
    final pdfs = cubit.pdfDocs;
    if (pdfs.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (_) => PdfToolsModal(
        allPdfs: pdfs,
        onCreateDoc: (created) {
          cubit.createDocument(created);
          _openDoc(created);
        },
        onLogActivity: (detail) => sl<WorkspaceStore>().log(
          action: SessionAction.create,
          detail: detail,
        ),
      ),
    );
  }

  void _showNotice(String text, {ToastStates state = ToastStates.success}) {
    showToast(text: text, state: state);
  }

  Future<void> _pickAndImportFiles() async {
    final cubit = context.read<HubCubit>();
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: _importExtensions,
      );
      if (files.isEmpty) return;
      final batch = <DeviceFileBytes>[
        for (final f in files)
          DeviceFileBytes(name: f.name, bytes: await f.readAsBytes()),
      ];
      if (batch.isEmpty) return;
      final ready = await cubit.importDeviceFiles(batch);
      if (!mounted) return;
      if (cubit.lastImportDeferred != null) {
        final name = cubit.lastImportDeferred!;
        cubit.lastImportDeferred = null;
        _showNotice(
          LocaleKeys.hub_importDeferred.tr(namedArgs: {'name': name}),
          state: ToastStates.warning,
        );
      }
      final toast = cubit.importToastMessages;
      cubit.importToastMessages = null;
      if (ready != null) {
        _showNotice(
          LocaleKeys.hub_importOpenedSingle.tr(
            namedArgs: {'name': ready.name},
          ),
        );
        _openDoc(ready);
      } else if (toast is List && toast.isNotEmpty && toast.first is int) {
        _showNotice(
          LocaleKeys.hub_importOpenedMulti.tr(
            namedArgs: {'n': '${toast.first}'},
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showNotice(
        LocaleKeys.hub_importFailed.tr(namedArgs: {'msg': '$e'}),
        state: ToastStates.error,
      );
    }
  }

  Future<void> _pickImportWorkspaceFile() async {
    final cubit = context.read<HubCubit>();
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['fily', 'json'],
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final text = utf8.decode(bytes, allowMalformed: true);
      await cubit.importWorkspaceFileText(text);
      if (!mounted) return;
      final notice = cubit.importWorkspaceNotice;
      cubit.importWorkspaceNotice = null;
      if (notice == 'restored') {
        cubit.setBackupNotice(
          LocaleKeys.hub_backupRestored.tr(
            namedArgs: {'n': '${cubit.importWorkspaceCount}'},
          ),
        );
      } else if (notice == 'invalid') {
        cubit.setBackupNotice(LocaleKeys.hub_backupInvalid.tr());
      } else if (notice == 'unreadable') {
        cubit.setBackupNotice(LocaleKeys.hub_backupUnreadable.tr());
      }
    } catch (_) {
      if (mounted) {
        cubit.setBackupNotice(LocaleKeys.hub_backupUnreadable.tr());
      }
    }
  }

  Future<void> _confirmClearMemory() async {
    final cubit = context.read<HubCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(LocaleKeys.hub_clearMemoryConfirmTitle.tr()),
        content: Text(LocaleKeys.hub_clearMemoryConfirmBody.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(LocaleKeys.common_cancel.tr()),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FilyColors.docPdf,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(LocaleKeys.idle_clearNow.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      cubit.clearSession();
      _showNotice(LocaleKeys.workspace_cleared.tr());
    }
  }

  void _toggleLanguage(BuildContext context) {
    final next =
        Localizations.localeOf(context).languageCode == 'ar' ? 'en' : 'ar';
    sl<SettingsStore>().update((s) => s.lang = next);
    EasyLocalization.of(context)!.setLocale(Locale(next));
  }

  void _toggleTheme() {
    sl<SettingsStore>().update(
      (s) => s.theme = s.theme == 'dark' ? 'light' : 'dark',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HubCubit, HubState>(
      builder: (context, hubState) {
        final cubit = context.read<HubCubit>();
        return AnimatedBuilder(
          animation: Listenable.merge([
            sl<WorkspaceStore>(),
            sl<SettingsStore>(),
          ]),
          builder: (context, _) {
            final settings = sl<SettingsStore>().value;
            final scheme = Theme.of(context).colorScheme;
            final tabIndex = hubState.bottomTab.index;

            return Stack(
              children: [
                Scaffold(
                  appBar: _buildAppBar(context, settings, cubit),
                  body: IndexedStack(
                    index: tabIndex,
                    children: [
                      _DocumentsTab(
                        hubState: hubState,
                        searchController: _searchController,
                        onOpenDoc: _openDoc,
                        onConvert: () => _openConvertCenter(),
                        onExport: _openExportCenter,
                      ),
                      _QuickEditTab(onOpenDoc: _openDoc),
                      _SignaturesTab(
                        onOpenDoc: _openDoc,
                        onNewSignature: () => cubit.showSignaturePad(),
                      ),
                      _ToolsTab(
                        onClearMemory: _confirmClearMemory,
                        onImportFily: _pickImportWorkspaceFile,
                        onOpenPdfTools: _openPdfToolsModal,
                        onOpenConvert: () => _openConvertCenter(),
                        onOpenZip: _openZipExplorer,
                      ),
                    ],
                  ),
                  floatingActionButton: _HubFabs(
                    isImporting: hubState.isImporting,
                    onOpenFile: _pickAndImportFiles,
                    onNewDoc: () => cubit.showCreate(),
                  ),
                  floatingActionButtonLocation:
                      FloatingActionButtonLocation.centerFloat,
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: tabIndex,
                    onDestinationSelected: (i) =>
                        cubit.setBottomTab(HubBottomTab.values[i]),
                    backgroundColor: scheme.surface,
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.folder_open_rounded),
                        label: LocaleKeys.hub_documents.tr(),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.edit_note_rounded),
                        label: LocaleKeys.hub_quickEdit.tr(),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.draw_rounded),
                        label: LocaleKeys.hub_signatures.tr(),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.grid_view_rounded),
                        label: LocaleKeys.hub_tools.tr(),
                      ),
                    ],
                  ),
                ),

                // Modals mounted at hub root
                if (hubState.pendingScan != null)
                  Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: PdfSafetyModal(
                        scan: hubState.pendingScan!.scan,
                        passwordError:
                            hubState.pendingScan!.passwordError ==
                                    'pending-pdf-password-notice'
                                ? LocaleKeys.hub_pdfPasswordNotice.tr()
                                : hubState.pendingScan!.passwordError,
                        isOpening: hubState.pendingScan!.isOpening,
                        onCancel: cubit.cancelPendingScan,
                        onChooseMode: (mode, password) {
                          try {
                            final doc =
                                cubit.confirmPdfOpen(mode, password: password);
                            final modeLabel = switch (mode) {
                              PdfOpenMode.rasterized =>
                                LocaleKeys.safety_modeRasterized.tr(),
                              PdfOpenMode.safeCopy =>
                                LocaleKeys.safety_modeSafeCopy.tr(),
                              PdfOpenMode.asIs =>
                                LocaleKeys.safety_modeAsIs.tr(),
                            };
                            _showNotice(
                              LocaleKeys.hub_openedWithMode.tr(
                                namedArgs: {
                                  'name': doc.name,
                                  'mode': modeLabel,
                                },
                              ),
                            );
                            _openDoc(doc);
                          } catch (_) {
                            _showNotice(
                              LocaleKeys.hub_pdfOpenFailed.tr(),
                              state: ToastStates.error,
                            );
                          }
                        },
                      ),
                    ),
                  ),

                if (hubState.showCreateModal)
                  Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: CreateDocumentModal(
                        onClose: () => cubit.showCreate(open: false),
                        onCreate: (doc) {
                          cubit.createDocument(doc);
                          cubit.showCreate(open: false);
                          _openDoc(doc);
                        },
                        onPickImportFiles: _pickAndImportFiles,
                        onOpenZipExtractor: _openZipExplorer,
                        onOpenImagesToPdf: () =>
                            _openConvertCenter(tab: ConvertTab.images),
                      ),
                    ),
                  ),

                if (hubState.showSignatureModal)
                  Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: SignaturePadModal(
                        defaultName: 'Guest',
                        onClose: () => cubit.showSignaturePad(open: false),
                        onSave: (sig) {
                          cubit.addSignature(sig);
                          cubit.showSignaturePad(open: false);
                          _showNotice(LocaleKeys.toast_saved.tr());
                        },
                      ),
                    ),
                  ),

                if (hubState.renamingDoc != null)
                  Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: _RenameDialog(
                        initialName: hubState.renamingDoc!.name,
                        onCancel: cubit.closeRename,
                        onSave: (nextName) {
                          cubit.rename(hubState.renamingDoc!.id, nextName);
                          cubit.closeRename();
                        },
                      ),
                    ),
                  ),

                if (hubState.backupDialog != null)
                  Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: _BackupPassphraseDialog(
                        dialog: hubState.backupDialog!,
                        onCancel: cubit.closeBackupDialog,
                        onExport: (passphrase) async {
                          final proxy =
                              await cubit.encryptWorkspaceBytes(passphrase);
                          final today =
                              DateTime.now().toIso8601String().substring(0, 10);
                          final savedPath = await FilePicker.saveFile(
                            dialogTitle: LocaleKeys.hub_backupEncryptTitle.tr(),
                            fileName: 'fily_secure_workspace_$today.fily',
                            bytes: Uint8List.fromList(proxy.bytes),
                          );
                          if (savedPath == null) return null;
                          cubit.finishEncryptedExport();
                          cubit.setBackupNotice(
                            LocaleKeys.hub_backupDownloaded.tr(),
                          );
                          return null;
                        },
                        onImport: (rawText, passphrase) async {
                          final token = await cubit.decryptAndImportWorkspace(
                            rawText,
                            passphrase,
                          );
                          if (token == 'decrypted') {
                            final count = cubit.documents.length;
                            cubit.finishDecryptedImport(count);
                            cubit.setBackupNotice(
                              LocaleKeys.hub_backupDecrypted.tr(
                                namedArgs: {'n': '$count'},
                              ),
                            );
                            return null;
                          }
                          if (token == 'no-documents') {
                            return LocaleKeys.hub_backupNoDocs.tr();
                          }
                          return LocaleKeys.hub_backupWrongPassphrase.tr();
                        },
                      ),
                    ),
                  ),

                if (hubState.showAccountSheet)
                  Positioned.fill(
                    child: Material(
                      color: Colors.black54,
                      child: _AccountSheet(
                        settings: settings,
                        onClose: () => cubit.showAccountSheet(open: false),
                        onToggleTheme: _toggleTheme,
                        onToggleLanguage: () => _toggleLanguage(context),
                        onToggleAppbar: cubit.toggleShowAppbarControllers,
                        onToggleAutoScan: cubit.toggleAutoScanBeforeOpen,
                        onToggleAlwaysPreview:
                            cubit.toggleAlwaysPreviewBeforeDownload,
                        onClearSession: () {
                          cubit.showAccountSheet(open: false);
                          _confirmClearMemory();
                        },
                        onReplaySplash: () {
                          cubit.showAccountSheet(open: false);
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => const SplashView(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    VaultSettings settings,
    HubCubit cubit,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final arabic = _appLang(context) == AppLanguage.ar;
    return AppBar(
      titleSpacing: 16,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: FilyColors.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.folder_copy_rounded,
              size: 19,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            LocaleKeys.hub_title.tr(),
            style: FilyTypography.headline(context, size: 18),
          ),
        ],
      ),
      actions: [
        if (settings.showAppbarControllers) ...[
          IconButton(
            tooltip: LocaleKeys.idle_clearNow.tr(),
            icon: const Icon(
              Icons.verified_user_outlined,
              color: FilyColors.success,
              size: 20,
            ),
            onPressed: _confirmClearMemory,
          ),
          TextButton(
            onPressed: () => _toggleLanguage(context),
            child: Text(
              arabic ? 'EN' : 'AR',
              style: FilyTypography.label(
                context,
                size: 12,
                color: FilyColors.accent,
              ),
            ),
          ),
          IconButton(
            tooltip: LocaleKeys.settings_theme.tr(),
            icon: Icon(
              settings.theme == 'dark'
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
            onPressed: _toggleTheme,
          ),
        ],
        IconButton(
          tooltip: LocaleKeys.hub_convert.tr(),
          icon: const Icon(
            Icons.swap_horiz_rounded,
            color: FilyColors.accent,
          ),
          onPressed: () => _openConvertCenter(),
        ),
        IconButton(
          tooltip: LocaleKeys.hub_accountTitle.tr(),
          icon: Icon(
            Icons.account_circle_outlined,
            color: scheme.onSurface,
            size: 24,
          ),
          onPressed: () => cubit.showAccountSheet(),
        ),
      ],
    );
  }
}

// --- Floating action buttons ------------------------------------------------

class _HubFabs extends StatelessWidget {
  const _HubFabs({
    required this.isImporting,
    required this.onOpenFile,
    required this.onNewDoc,
  });

  final bool isImporting;
  final VoidCallback onOpenFile;
  final VoidCallback onNewDoc;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          FloatingActionButton.extended(
            heroTag: 'hub_open_file_fab',
            backgroundColor:
                isDark ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            onPressed: isImporting ? null : onOpenFile,
            icon: isImporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.folder_open_rounded,
                    color: Color(0xFF93C5FD),
                    size: 19,
                  ),
            label: Text(
              LocaleKeys.hub_openFile.tr(),
              style: FilyTypography.label(
                context,
                size: 12.5,
                weight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          FloatingActionButton(
            heroTag: 'hub_new_doc_fab',
            backgroundColor: FilyColors.accent,
            foregroundColor: Colors.white,
            tooltip: LocaleKeys.hub_newDocument.tr(),
            onPressed: onNewDoc,
            child: const Icon(Icons.add_rounded, size: 26),
          ),
        ],
      ),
    );
  }
}

// --- Tab 1: Documents -------------------------------------------------------

class _DocumentsTab extends StatelessWidget {
  const _DocumentsTab({
    required this.hubState,
    required this.searchController,
    required this.onOpenDoc,
    required this.onConvert,
    required this.onExport,
  });

  final HubState hubState;
  final TextEditingController searchController;
  final void Function(FilyDocument doc, {String? intent}) onOpenDoc;
  final VoidCallback onConvert;
  final ValueChanged<FilyDocument> onExport;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HubCubit>();
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'ar'
        ? AppLanguage.ar
        : AppLanguage.en;
    final counts = cubit.formatCounts;
    final docs = cubit.filteredDocuments();
    final drives = cubit.drives;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        // Search + cycle sort bar
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: searchController,
                onChanged: cubit.setSearchQuery,
                decoration: InputDecoration(
                  hintText: LocaleKeys.hub_searchPlaceholder.tr(),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: hubState.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            searchController.clear();
                            cubit.setSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: scheme.surfaceContainer,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 44,
              width: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(color: scheme.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: cubit.cycleSort,
                child: Icon(
                  switch (hubState.sortBy) {
                    HubSortBy.recent => Icons.schedule_rounded,
                    HubSortBy.name => Icons.sort_by_alpha_rounded,
                    HubSortBy.format => Icons.category_outlined,
                  },
                  size: 19,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Format filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FormatFilterChip(
                label: '${LocaleKeys.common_all.tr()} (${counts['all']})',
                active: hubState.formatFilter == HubFormatFilter.all,
                activeBg: scheme.primary,
                activeFg: scheme.onPrimary,
                inactiveBg: scheme.surfaceContainer,
                inactiveFg: scheme.onSurface,
                onTap: () => cubit.setFormatFilter(HubFormatFilter.all),
              ),
              const SizedBox(width: 6),
              _FormatFilterChip(
                label: 'PDF (${counts['pdf']})',
                active: hubState.formatFilter == HubFormatFilter.pdf,
                activeBg: FilyColors.docPdf,
                activeFg: Colors.white,
                inactiveBg: FilyColors.docPdfContainer,
                inactiveFg: FilyColors.docPdf,
                onTap: () => cubit.setFormatFilter(HubFormatFilter.pdf),
              ),
              const SizedBox(width: 6),
              _FormatFilterChip(
                label: 'Word (${counts['word']})',
                active: hubState.formatFilter == HubFormatFilter.word,
                activeBg: FilyColors.docWord,
                activeFg: Colors.white,
                inactiveBg: FilyColors.docWordContainer,
                inactiveFg: FilyColors.docWord,
                onTap: () => cubit.setFormatFilter(HubFormatFilter.word),
              ),
              const SizedBox(width: 6),
              _FormatFilterChip(
                label: 'Excel (${counts['excel']})',
                active: hubState.formatFilter == HubFormatFilter.excel,
                activeBg: FilyColors.docExcel,
                activeFg: Colors.white,
                inactiveBg: FilyColors.docExcelContainer,
                inactiveFg: FilyColors.docExcel,
                onTap: () => cubit.setFormatFilter(HubFormatFilter.excel),
              ),
              const SizedBox(width: 6),
              _FormatFilterChip(
                label: 'PPT (${counts['ppt']})',
                active: hubState.formatFilter == HubFormatFilter.ppt,
                activeBg: FilyColors.docPpt,
                activeFg: Colors.white,
                inactiveBg: FilyColors.docPptContainer,
                inactiveFg: FilyColors.docPpt,
                onTap: () => cubit.setFormatFilter(HubFormatFilter.ppt),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Quick Review & Edit
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              LocaleKeys.hub_quickReview.tr(),
              style: FilyTypography.headline(context, size: 17),
            ),
            TextButton(
              onPressed: () => cubit.setBottomTab(HubBottomTab.quickEdit),
              child: Text(
                LocaleKeys.hub_viewAll.tr(),
                style: FilyTypography.label(
                  context,
                  size: 12,
                  weight: FontWeight.w600,
                  color: FilyColors.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _QuickReviewGrid(onOpenDoc: onOpenDoc),
        const SizedBox(height: 18),

        // Document views tablist
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              _DocViewTab(
                icon: Icons.schedule_rounded,
                label: LocaleKeys.hub_recentFiles.tr(),
                active: hubState.viewTab == HubDocView.recent,
                onTap: () => cubit.setViewTab(HubDocView.recent),
              ),
              const SizedBox(width: 16),
              _DocViewTab(
                icon: Icons.bookmark_outline_rounded,
                label: '${LocaleKeys.hub_pinned.tr()} (${cubit.pinnedCount})',
                active: hubState.viewTab == HubDocView.pinned,
                onTap: () => cubit.setViewTab(HubDocView.pinned),
              ),
              const SizedBox(width: 16),
              _DocViewTab(
                icon: Icons.cloud_outlined,
                label: LocaleKeys.hub_driveTab.tr(),
                active: hubState.viewTab == HubDocView.drive,
                onTap: () => cubit.setViewTab(HubDocView.drive),
              ),
            ],
          ),
        ),
        if (hubState.viewTab == HubDocView.drive) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _DriveFilterChip(
                  label: LocaleKeys.hub_allSources.tr(),
                  active: hubState.driveFilter == null,
                  onTap: () => cubit.setViewTab(HubDocView.drive),
                ),
                const SizedBox(width: 6),
                _DriveFilterChip(
                  label: LocaleKeys.drive_google_drive.tr(),
                  active: hubState.driveFilter == DriveSource.googleDrive,
                  onTap: () => cubit.setDriveFilter(DriveSource.googleDrive),
                ),
                const SizedBox(width: 6),
                _DriveFilterChip(
                  label: LocaleKeys.drive_onedrive.tr(),
                  active: hubState.driveFilter == DriveSource.onedrive,
                  onTap: () => cubit.setDriveFilter(DriveSource.onedrive),
                ),
                const SizedBox(width: 6),
                _DriveFilterChip(
                  label: LocaleKeys.drive_local.tr(),
                  active: hubState.driveFilter == DriveSource.local,
                  onTap: () => cubit.setDriveFilter(DriveSource.local),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),

        // Document cards list / empty state
        if (docs.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                Text(
                  LocaleKeys.hub_empty.tr(),
                  style: FilyTypography.title(context, size: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  LocaleKeys.hub_emptyHint.tr(),
                  textAlign: TextAlign.center,
                  style: FilyTypography.body(
                    context,
                    size: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FilyColors.accent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    searchController.clear();
                    cubit.resetFilters();
                    cubit.setViewTab(HubDocView.recent);
                  },
                  child: Text(LocaleKeys.hub_resetFilters.tr()),
                ),
              ],
            ),
          )
        else
          for (final doc in docs) ...[
            _DocumentCard(
              doc: doc,
              lang: lang,
              onOpen: ({intent}) => onOpenDoc(doc, intent: intent),
              onTogglePin: () => cubit.togglePin(doc.id),
              onRename: () => cubit.startRename(doc),
              onDuplicate: () => cubit.duplicate(doc.id),
              onDelete: () => cubit.deleteDocument(doc.id),
              onConvert: onConvert,
              onExport: () => onExport(doc),
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 16),

        // Connected Drives
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              LocaleKeys.hub_connectedDrives.tr(),
              style: FilyTypography.headline(context, size: 17),
            ),
            TextButton(
              onPressed: () => cubit.setViewTab(HubDocView.drive),
              child: Text(
                LocaleKeys.hub_browseDrives.tr(),
                style: FilyTypography.label(
                  context,
                  size: 12,
                  weight: FontWeight.w600,
                  color: FilyColors.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < drives.length; i++) ...[
              Expanded(
                child: _DriveTile(
                  drive: drives[i],
                  lang: lang,
                  onTap: () {
                    cubit.setViewTab(HubDocView.drive);
                    cubit.setDriveFilter(drives[i].id);
                  },
                ),
              ),
              if (i != drives.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }
}

class _QuickReviewGrid extends StatelessWidget {
  const _QuickReviewGrid({required this.onOpenDoc});

  final void Function(FilyDocument doc, {String? intent}) onOpenDoc;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HubCubit>();
    final items = <Widget>[];
    if (cubit.ndaDoc != null) {
      items.add(
        _QuickCard(
          tag: 'PDF',
          color: FilyColors.docPdf,
          container: FilyColors.docPdfContainer,
          icon: Icons.draw_rounded,
          title: LocaleKeys.hub_signDocument.tr(),
          docName: cubit.ndaDoc!.name,
          action: LocaleKeys.hub_addESign.tr(),
          onTap: () => onOpenDoc(cubit.ndaDoc!, intent: 'sign'),
        ),
      );
    }
    if (cubit.expenseDoc != null) {
      items.add(
        _QuickCard(
          tag: 'XLSX',
          color: FilyColors.docExcel,
          container: FilyColors.docExcelContainer,
          icon: Icons.calculate_outlined,
          title: LocaleKeys.hub_editCells.tr(),
          docName: cubit.expenseDoc!.name,
          action: LocaleKeys.hub_quickFormula.tr(),
          onTap: () => onOpenDoc(cubit.expenseDoc!, intent: 'formulas'),
        ),
      );
    }
    if (cubit.firstWordDoc != null) {
      items.add(
        _QuickCard(
          tag: 'DOCX',
          color: FilyColors.docWord,
          container: FilyColors.docWordContainer,
          icon: Icons.edit_document,
          title: LocaleKeys.hub_reviewSpec.tr(),
          docName: cubit.firstWordDoc!.name,
          action: LocaleKeys.hub_openEditor.tr(),
          onTap: () => onOpenDoc(cubit.firstWordDoc!, intent: 'edit'),
        ),
      );
    }
    if (cubit.firstPptDoc != null) {
      items.add(
        _QuickCard(
          tag: 'PPTX',
          color: FilyColors.docPpt,
          container: FilyColors.docPptContainer,
          icon: Icons.slideshow_outlined,
          title: LocaleKeys.hub_presentDeck.tr(),
          docName: cubit.firstPptDoc!.name,
          action: LocaleKeys.hub_launchSlides.tr(),
          onTap: () => onOpenDoc(cubit.firstPptDoc!, intent: 'present'),
        ),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.38,
      children: items,
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.tag,
    required this.color,
    required this.container,
    required this.icon,
    required this.title,
    required this.docName,
    required this.action,
    required this.onTap,
  });

  final String tag;
  final Color color;
  final Color container;
  final IconData icon;
  final String title;
  final String docName;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: container,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 17, color: color),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    tag,
                    style: FilyTypography.label(context, size: 11, color: color),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FilyTypography.title(context, size: 13.5),
                  ),
                  Text(
                    docName,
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
              Text(
                action,
                style: FilyTypography.label(
                  context,
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatFilterChip extends StatelessWidget {
  const _FormatFilterChip({
    required this.label,
    required this.active,
    required this.activeBg,
    required this.activeFg,
    required this.inactiveBg,
    required this.inactiveFg,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color activeBg;
  final Color activeFg;
  final Color inactiveBg;
  final Color inactiveFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? activeBg : inactiveBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: FilyTypography.label(
              context,
              size: 12,
              weight: FontWeight.w600,
              color: active ? activeFg : inactiveFg,
              tabular: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _DocViewTab extends StatelessWidget {
  const _DocViewTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = active ? FilyColors.accent : scheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? FilyColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: FilyTypography.label(
                context,
                size: 12.5,
                weight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriveFilterChip extends StatelessWidget {
  const _DriveFilterChip({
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
    return Material(
      color: active ? FilyColors.accent : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: FilyTypography.label(
              context,
              size: 12,
              weight: FontWeight.w600,
              color: active ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.doc,
    required this.lang,
    required this.onOpen,
    required this.onTogglePin,
    required this.onRename,
    required this.onDuplicate,
    required this.onDelete,
    required this.onConvert,
    required this.onExport,
  });

  final FilyDocument doc;
  final AppLanguage lang;
  final void Function({String? intent}) onOpen;
  final VoidCallback onTogglePin;
  final VoidCallback onRename;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final VoidCallback onConvert;
  final VoidCallback onExport;

  IconData get _icon => switch (doc.format) {
        DocFormat.pdf => Icons.picture_as_pdf_outlined,
        DocFormat.word => Icons.description_outlined,
        DocFormat.excel => Icons.table_chart_outlined,
        DocFormat.ppt => Icons.slideshow_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final (color, container) = FilyColors.docFormatColors[doc.format.name]!;
    final scheme = Theme.of(context).colorScheme;
    final edited = MetaLocalizer.localizeDocMeta(lang, doc.editedLabel);
    final meta = MetaLocalizer.localizeDocMeta(lang, doc.metaExtra);

    return Container(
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
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onOpen(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: container,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, color: color, size: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => onOpen(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              doc.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FilyTypography.title(context, size: 14),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: container,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              doc.format.name.toUpperCase(),
                              style: FilyTypography.label(
                                context,
                                size: 9.5,
                                color: color,
                              ),
                            ),
                          ),
                          if (doc.pinned) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.bookmark_rounded,
                              size: 14,
                              color: FilyColors.accent,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${doc.sizeLabel} · $edited · $meta',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FilyTypography.body(
                          context,
                          size: 12,
                          color: scheme.onSurfaceVariant,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                onSelected: (value) {
                  switch (value) {
                    case 'pin':
                      onTogglePin();
                    case 'rename':
                      onRename();
                    case 'duplicate':
                      onDuplicate();
                    case 'convert':
                      onConvert();
                    case 'export':
                      onExport();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'pin',
                    child: Text(
                      doc.pinned
                          ? LocaleKeys.hub_unpinFile.tr()
                          : LocaleKeys.hub_pinFile.tr(),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'rename',
                    child: Text(LocaleKeys.common_rename.tr()),
                  ),
                  PopupMenuItem(
                    value: 'duplicate',
                    child: Text(LocaleKeys.common_duplicate.tr()),
                  ),
                  PopupMenuItem(
                    value: 'convert',
                    child: Text(LocaleKeys.hub_convertFormat.tr()),
                  ),
                  PopupMenuItem(
                    value: 'export',
                    child: Text(LocaleKeys.hub_exportCenter.tr()),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      LocaleKeys.common_delete.tr(),
                      style: const TextStyle(color: FilyColors.docPdf),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickChips(context),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _quickChips(BuildContext context) {
    final chips = <Widget>[];
    void addChip(IconData icon, String label, VoidCallback onTap) {
      if (chips.isNotEmpty) chips.add(const SizedBox(width: 6));
      chips.add(_CardQuickChip(icon: icon, label: label, onTap: onTap));
    }

    switch (doc.format) {
      case DocFormat.pdf:
        addChip(Icons.draw_rounded, LocaleKeys.hub_sign.tr(),
            () => onOpen(intent: 'sign'));
        addChip(Icons.highlight_rounded, LocaleKeys.hub_highlight.tr(),
            () => onOpen(intent: 'highlight'));
        addChip(Icons.text_fields_rounded, LocaleKeys.hub_editText.tr(),
            () => onOpen(intent: 'text'));
        if (doc.pdfData?.signed == true) {
          chips.add(const SizedBox(width: 8));
          chips.add(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: FilyColors.success,
                ),
                const SizedBox(width: 4),
                Text(
                  LocaleKeys.hub_signed.tr(),
                  style: FilyTypography.label(
                    context,
                    size: 11.5,
                    color: FilyColors.success,
                  ),
                ),
              ],
            ),
          );
        }
      case DocFormat.word:
        addChip(Icons.edit_document, LocaleKeys.hub_editDocument.tr(),
            () => onOpen(intent: 'edit'));
        addChip(Icons.comment_outlined, LocaleKeys.hub_addComment.tr(),
            () => onOpen(intent: 'comment'));
        addChip(Icons.download_outlined, LocaleKeys.hub_export.tr(),
            onExport);
      case DocFormat.excel:
        addChip(Icons.calculate_outlined, LocaleKeys.hub_formulas.tr(),
            () => onOpen(intent: 'formulas'));
        addChip(Icons.add_circle_outline, LocaleKeys.hub_addRow.tr(),
            () => onOpen(intent: 'add-row'));
        addChip(Icons.bar_chart_rounded, LocaleKeys.hub_chart.tr(),
            () => onOpen(intent: 'chart'));
      case DocFormat.ppt:
        addChip(Icons.play_circle_outline, LocaleKeys.hub_present.tr(),
            () => onOpen(intent: 'present'));
        addChip(Icons.sticky_note_2_outlined, LocaleKeys.hub_speakerNotes.tr(),
            () => onOpen(intent: 'notes'));
    }
    return chips;
  }
}

class _CardQuickChip extends StatelessWidget {
  const _CardQuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: scheme.onSurfaceVariant),
              const SizedBox(width: 5),
              Text(
                label,
                style: FilyTypography.label(
                  context,
                  size: 11.5,
                  weight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriveTile extends StatelessWidget {
  const _DriveTile({
    required this.drive,
    required this.lang,
    required this.onTap,
  });

  final ConnectedDrive drive;
  final AppLanguage lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, tint) = switch (drive.id) {
      DriveSource.googleDrive => (Icons.cloud_outlined, const Color(0xFF2563EB)),
      DriveSource.onedrive => (Icons.cloud_outlined, const Color(0xFF0284C7)),
      DriveSource.local => (Icons.storage_rounded, const Color(0xFF4F46E5)),
    };
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: tint),
              ),
              const SizedBox(height: 6),
              Text(
                MetaLocalizer.localizeDriveName(lang, drive.id, drive.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FilyTypography.label(
                  context,
                  size: 11.5,
                  weight: FontWeight.w600,
                ),
              ),
              Text(
                MetaLocalizer.localizeDriveStatus(
                  lang,
                  drive.connected,
                  drive.statusText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FilyTypography.body(
                  context,
                  size: 10.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Tab 2: Quick Edit ------------------------------------------------------

class _QuickEditTab extends StatelessWidget {
  const _QuickEditTab({required this.onOpenDoc});

  final void Function(FilyDocument doc, {String? intent}) onOpenDoc;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HubCubit>();
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'ar'
        ? AppLanguage.ar
        : AppLanguage.en;
    final docs = cubit.documents;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.quickEdit_title.tr(),
                    style: FilyTypography.headline(context, size: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    LocaleKeys.quickEdit_subtitle.tr(),
                    style: FilyTypography.body(
                      context,
                      size: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: FilyColors.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => cubit.showCreate(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(LocaleKeys.quickEdit_newFile.tr()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final doc in docs) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FilyTypography.title(context, size: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${doc.format.name.toUpperCase()} · ${MetaLocalizer.localizeDocMeta(lang, doc.editedLabel)}',
                        style: FilyTypography.body(
                          context,
                          size: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: scheme.outline),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => onOpenDoc(doc),
                  child: Text(LocaleKeys.quickEdit_openEditor.tr()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

// --- Tab 3: Signatures ------------------------------------------------------

class _SignaturesTab extends StatelessWidget {
  const _SignaturesTab({
    required this.onOpenDoc,
    required this.onNewSignature,
  });

  final void Function(FilyDocument doc, {String? intent}) onOpenDoc;
  final VoidCallback onNewSignature;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HubCubit>();
    final scheme = Theme.of(context).colorScheme;
    final signatures = cubit.signatures;
    final pdfDocs = cubit.pdfDocs;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                LocaleKeys.signature_title.tr(),
                style: FilyTypography.headline(context, size: 20),
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: FilyColors.docPdf,
                foregroundColor: Colors.white,
              ),
              onPressed: onNewSignature,
              icon: const Icon(Icons.draw_rounded, size: 17),
              label: Text(LocaleKeys.signature_new.tr()),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (signatures.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                Text(
                  LocaleKeys.signature_empty.tr(),
                  style: FilyTypography.title(context, size: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  LocaleKeys.signature_emptyHint.tr(),
                  style: FilyTypography.body(
                    context,
                    size: 12.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          for (final sig in signatures) ...[
            _SignatureCard(
              signature: sig,
              onDelete: () => cubit.deleteSignature(sig.id),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 16),
        Text(
          LocaleKeys.signature_pdfContracts.tr(),
          style: FilyTypography.headline(context, size: 16),
        ),
        const SizedBox(height: 10),
        for (final pdf in pdfDocs) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pdf.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FilyTypography.title(context, size: 14),
                      ),
                      Text(
                        pdf.pdfData?.signed == true
                            ? LocaleKeys.signature_signedVerified.tr()
                            : LocaleKeys.signature_awaitingSignature.tr(),
                        style: FilyTypography.body(
                          context,
                          size: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: FilyColors.docPdf,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => onOpenDoc(pdf, intent: 'sign'),
                  child: Text(
                    pdf.pdfData?.signed == true
                        ? LocaleKeys.signature_review.tr()
                        : LocaleKeys.signature_signNow.tr(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _SignatureCard extends StatelessWidget {
  const _SignatureCard({
    required this.signature,
    required this.onDelete,
  });

  final SavedSignature signature;
  final VoidCallback onDelete;

  Uint8List? _decodeDataUrl(String? url) {
    if (url == null) return null;
    final comma = url.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(url.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = signature.style == SignatureStyle.drawn
        ? _decodeDataUrl(signature.dataUrl)
        : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bytes != null)
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Image.memory(bytes, fit: BoxFit.contain),
                  )
                else
                  Text(
                    signature.typedText?.isNotEmpty == true
                        ? signature.typedText!
                        : signature.name,
                    style: FilyTypography.signature(
                      size: 26,
                      color: scheme.onSurface,
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  '${signature.name} · ${LocaleKeys.signature_saved.tr()} ${signature.createdAt}',
                  style: FilyTypography.body(
                    context,
                    size: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: LocaleKeys.common_delete.tr(),
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Tab 4: Tools -----------------------------------------------------------

class _ToolsTab extends StatelessWidget {
  const _ToolsTab({
    required this.onClearMemory,
    required this.onImportFily,
    required this.onOpenPdfTools,
    required this.onOpenConvert,
    required this.onOpenZip,
  });

  final VoidCallback onClearMemory;
  final VoidCallback onImportFily;
  final VoidCallback onOpenPdfTools;
  final VoidCallback onOpenConvert;
  final VoidCallback onOpenZip;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HubCubit>();
    final settings = sl<SettingsStore>().value;
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'ar'
        ? AppLanguage.ar
        : AppLanguage.en;
    final backupNotice = context.watch<HubCubit>().state.backupNotice;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.hub_tools.tr(),
                    style: FilyTypography.headline(context, size: 20),
                  ),
                  Text(
                    LocaleKeys.tools_subtitle.tr(),
                    style: FilyTypography.body(
                      context,
                      size: 12.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: FilyColors.docPdf,
                foregroundColor: Colors.white,
              ),
              onPressed: onClearMemory,
              icon: const Icon(Icons.delete_sweep_outlined, size: 17),
              label: Text(LocaleKeys.tools_clearAllNow.tr()),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 7 tool cards grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.32,
          children: [
            _ToolCard(
              icon: Icons.auto_awesome_rounded,
              iconColor: FilyColors.accent,
              title: LocaleKeys.tools_createOrImport.tr(),
              desc: LocaleKeys.tools_createOrImportDesc.tr(),
              onTap: () => cubit.showCreate(),
            ),
            _ToolCard(
              icon: Icons.folder_zip_outlined,
              iconColor: FilyColors.warning,
              title: LocaleKeys.tools_zip.tr(),
              desc: LocaleKeys.tools_zipDesc.tr(),
              onTap: onOpenZip,
            ),
            _ToolCard(
              icon: Icons.swap_horiz_rounded,
              iconColor: FilyColors.accent,
              title: LocaleKeys.tools_convert.tr(),
              desc: LocaleKeys.tools_convertDesc.tr(),
              onTap: onOpenConvert,
            ),
            _ToolCard(
              icon: Icons.layers_outlined,
              iconColor: FilyColors.docPdf,
              title: LocaleKeys.tools_pdfTools.tr(),
              desc: LocaleKeys.tools_pdfToolsDesc.tr(),
              onTap: cubit.pdfDocs.isEmpty ? null : onOpenPdfTools,
            ),
            _ToolCard(
              icon: settings.theme == 'light'
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
              iconColor: settings.theme == 'light'
                  ? FilyColors.accent
                  : FilyColors.warning,
              title: settings.theme == 'light'
                  ? LocaleKeys.tools_themeLightTitle.tr()
                  : LocaleKeys.tools_themeDarkTitle.tr(),
              desc: LocaleKeys.tools_themeDesc.tr(),
              onTap: cubit.toggleTheme,
            ),
            _ToolCard(
              icon: Icons.translate_rounded,
              iconColor: FilyColors.accent,
              title: LocaleKeys.tools_languageTitle.tr(),
              desc: LocaleKeys.tools_languageDesc.tr(),
              onTap: () {
                final next = lang == AppLanguage.ar ? 'en' : 'ar';
                sl<SettingsStore>().update((s) => s.lang = next);
                EasyLocalization.of(context)!.setLocale(Locale(next));
              },
            ),
            _ToolCard(
              icon: Icons.restart_alt_rounded,
              iconColor: FilyColors.docExcel,
              title: LocaleKeys.hub_loadSample.tr(),
              desc: LocaleKeys.hub_loadSampleDesc.tr(),
              onTap: cubit.resetDemoWorkspace,
            ),
            _ToolCard(
              icon: Icons.security_rounded,
              iconColor: settings.autoScanBeforeOpen
                  ? FilyColors.success
                  : scheme.onSurfaceVariant,
              title: LocaleKeys.tools_autoScan.tr(),
              desc: LocaleKeys.tools_autoScanHint.tr(),
              onTap: cubit.toggleAutoScanBeforeOpen,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Encrypted .fily backup card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: FilyColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      LocaleKeys.hub_filyCardTitle.tr(),
                      style: FilyTypography.title(context, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                LocaleKeys.hub_filyCardDesc.tr(),
                style: FilyTypography.body(
                  context,
                  size: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: FilyColors.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () =>
                        cubit.openBackupDialog(kind: BackupDialogKind.export),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(LocaleKeys.hub_encryptSaveFily.tr()),
                  ),
                  OutlinedButton.icon(
                    onPressed: onImportFily,
                    icon: const Icon(Icons.upload_rounded, size: 16),
                    label: Text(LocaleKeys.hub_openFily.tr()),
                  ),
                ],
              ),
              if (backupNotice != null && backupNotice.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  backupNotice,
                  style: FilyTypography.label(
                    context,
                    size: 12,
                    weight: FontWeight.w600,
                    color: FilyColors.accent,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Session Activity Log
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: FilyColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      LocaleKeys.tools_activityMemoryOnly.tr(),
                      style: FilyTypography.title(context, size: 13.5),
                    ),
                  ),
                  if (cubit.isEphemeral) const _SessionCountdownBadge(),
                ],
              ),
              const SizedBox(height: 8),
              if (cubit.activity.isEmpty)
                Text(
                  LocaleKeys.activity_empty.tr(),
                  style: FilyTypography.body(
                    context,
                    size: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 176),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: cubit.activity.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: scheme.outlineVariant),
                    itemBuilder: (_, i) {
                      final entry = cubit.activity[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.detail,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FilyTypography.body(context, size: 12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Directionality(
                              textDirection: ui.TextDirection.ltr,
                              child: Text(
                                entry.timestamp,
                                style: FilyTypography.mono(
                                  size: 11,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Workspace Sources
        Container(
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
                LocaleKeys.hub_workspaceSources.tr(),
                style: FilyTypography.title(context, size: 14),
              ),
              const SizedBox(height: 8),
              for (final drv in cubit.drives) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              MetaLocalizer.localizeDriveName(
                                lang,
                                drv.id,
                                drv.name,
                              ),
                              style: FilyTypography.label(context, size: 13),
                            ),
                            Text(
                              MetaLocalizer.localizeDriveStatus(
                                lang,
                                drv.connected,
                                drv.statusText,
                              ),
                              style: FilyTypography.body(
                                context,
                                size: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: drv.connected
                              ? const Color(0xFFD1FAE5)
                              : scheme.surfaceContainer,
                          foregroundColor: drv.connected
                              ? FilyColors.success
                              : scheme.onSurfaceVariant,
                        ),
                        onPressed: () => cubit.toggleDrive(drv.id),
                        child: Text(
                          drv.connected
                              ? LocaleKeys.hub_sessionReady.tr()
                              : LocaleKeys.hub_paused.tr(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.desc,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String desc;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.title(context, size: 13),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Text(
                    desc,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: FilyTypography.body(
                      context,
                      size: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionCountdownBadge extends StatefulWidget {
  const _SessionCountdownBadge();

  @override
  State<_SessionCountdownBadge> createState() => _SessionCountdownBadgeState();
}

class _SessionCountdownBadgeState extends State<_SessionCountdownBadge> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guard = sl<IdlePrivacyGuard>();
    final remaining = guard.remainingSec;
    final mins = remaining ~/ 60;
    final secs = (remaining % 60).toString().padLeft(2, '0');
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${LocaleKeys.hub_autoClearIn.tr()} ',
          style: FilyTypography.body(
            context,
            size: 11,
            color: scheme.onSurfaceVariant,
          ),
        ),
        Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Text(
            '$mins:$secs',
            style: FilyTypography.mono(
              size: 11,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

// --- Inline dialogs ---------------------------------------------------------

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({
    required this.initialName,
    required this.onCancel,
    required this.onSave,
  });

  final String initialName;
  final VoidCallback onCancel;
  final ValueChanged<String> onSave;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dialog(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                LocaleKeys.hub_renameTitle.tr(),
                style: FilyTypography.headline(context, size: 16),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: LocaleKeys.hub_renamePlaceholder.tr(),
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: widget.onCancel,
                    child: Text(LocaleKeys.common_cancel.tr()),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: FilyColors.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      final trimmed = _controller.text.trim();
                      if (trimmed.isNotEmpty) widget.onSave(trimmed);
                    },
                    child: Text(LocaleKeys.hub_saveName.tr()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackupPassphraseDialog extends StatefulWidget {
  const _BackupPassphraseDialog({
    required this.dialog,
    required this.onCancel,
    required this.onExport,
    required this.onImport,
  });

  final BackupDialogState dialog;
  final VoidCallback onCancel;
  final Future<String?> Function(String passphrase) onExport;
  final Future<String?> Function(String rawText, String passphrase) onImport;

  @override
  State<_BackupPassphraseDialog> createState() =>
      _BackupPassphraseDialogState();
}

class _BackupPassphraseDialogState extends State<_BackupPassphraseDialog> {
  final _passphraseController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _passphraseController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pass = _passphraseController.text.trim();
    final isExport = widget.dialog.kind == BackupDialogKind.export;
    if (isExport && pass.length < 6) {
      setState(() => _error = LocaleKeys.settings_minSix.tr());
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final err = isExport
          ? await widget.onExport(pass)
          : await widget.onImport(widget.dialog.rawText ?? '', pass);
      if (mounted && err != null) {
        setState(() => _error = err);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = LocaleKeys.hub_backupEncryptError.tr());
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isExport = widget.dialog.kind == BackupDialogKind.export;
    return Dialog(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: FilyColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isExport
                          ? LocaleKeys.hub_backupEncryptTitle.tr()
                          : LocaleKeys.hub_backupDecryptTitle.tr(),
                      style: FilyTypography.headline(context, size: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isExport
                    ? LocaleKeys.hub_backupEncryptDesc.tr()
                    : LocaleKeys.hub_backupDecryptDesc.tr(),
                style: FilyTypography.body(
                  context,
                  size: 12.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passphraseController,
                obscureText: true,
                autofocus: true,
                enabled: !_busy,
                decoration: InputDecoration(
                  hintText: LocaleKeys.hub_backupPlaceholder.tr(),
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: FilyTypography.label(
                    context,
                    size: 12,
                    weight: FontWeight.w500,
                    color: FilyColors.docPdf,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _busy ? null : widget.onCancel,
                    child: Text(LocaleKeys.common_cancel.tr()),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: FilyColors.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _busy ? null : _submit,
                    child: Text(
                      isExport
                          ? LocaleKeys.hub_encryptAndSave.tr()
                          : LocaleKeys.hub_unlock.tr(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountSheet extends StatelessWidget {
  const _AccountSheet({
    required this.settings,
    required this.onClose,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onToggleAppbar,
    required this.onToggleAutoScan,
    required this.onToggleAlwaysPreview,
    required this.onClearSession,
    required this.onReplaySplash,
  });

  final VaultSettings settings;
  final VoidCallback onClose;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleAppbar;
  final VoidCallback onToggleAutoScan;
  final VoidCallback onToggleAlwaysPreview;
  final VoidCallback onClearSession;
  final VoidCallback onReplaySplash;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Dialog(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: FilyColors.accent,
                    child: Text(
                      'GU',
                      style: FilyTypography.label(
                        context,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guest',
                          style: FilyTypography.title(context, size: 15),
                        ),
                        Text(
                          LocaleKeys.hub_guestSession.tr(),
                          style: FilyTypography.body(
                            context,
                            size: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: scheme.outlineVariant),
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(LocaleKeys.settings_theme.tr()),
                trailing: Text(
                  settings.theme == 'light'
                      ? LocaleKeys.settings_light.tr()
                      : LocaleKeys.settings_dark.tr(),
                  style: const TextStyle(color: FilyColors.accent),
                ),
                onTap: onToggleTheme,
              ),
              ListTile(
                leading: const Icon(Icons.translate_rounded),
                title: Text(LocaleKeys.settings_language.tr()),
                trailing: Text(
                  arabic ? 'العربية (AR)' : 'English (EN)',
                  style: const TextStyle(color: FilyColors.accent),
                ),
                onTap: onToggleLanguage,
              ),
              SwitchListTile(
                value: settings.showAppbarControllers,
                onChanged: (_) => onToggleAppbar(),
                title: Text(LocaleKeys.tools_showAppbarControllers.tr()),
              ),
              SwitchListTile(
                value: settings.autoScanBeforeOpen,
                onChanged: (_) => onToggleAutoScan(),
                title: Text(LocaleKeys.tools_autoScan.tr()),
              ),
              SwitchListTile(
                value: settings.alwaysPreviewBeforeDownload,
                onChanged: (_) => onToggleAlwaysPreview(),
                title: Text(LocaleKeys.tools_alwaysPreview.tr()),
              ),
              ListTile(
                leading: const Icon(
                  Icons.verified_user_outlined,
                  color: FilyColors.success,
                ),
                title: Text(LocaleKeys.tools_clearMemory.tr()),
                trailing: Text(
                  LocaleKeys.idle_clearNow.tr(),
                  style: const TextStyle(color: FilyColors.success),
                ),
                onTap: onClearSession,
              ),
              ListTile(
                leading: const Icon(Icons.replay_rounded),
                title: Text(LocaleKeys.hub_welcomeScreen.tr()),
                trailing: Text(
                  LocaleKeys.hub_replay.tr(),
                  style: const TextStyle(color: FilyColors.accent),
                ),
                onTap: onReplaySplash,
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onClose,
                child: Text(LocaleKeys.common_close.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
