import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/crypto/crypto_workspace.dart';
import '../../core/models/doc_format.dart';
import '../../core/models/drive_source.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/hub_bottom_tab.dart';
import '../../core/models/pdf_models.dart';
import '../../core/models/workspace_models.dart';
import '../../core/security/security_scanner.dart';
import '../../core/storage/idle_privacy_guard.dart';
import '../../core/storage/offline_vault_service.dart';
import '../../core/storage/settings_store.dart';
import '../../core/storage/workspace_store.dart';
import 'device_file_inspector.dart';
import 'pdf_shell_builder.dart';

/// Web DocumentHub local state enum: the 3 document-view tabs (NOT the
/// bottom tabs).
enum HubDocView { recent, pinned, drive }

/// Web `formatFilter: 'all' | DocFormat`.
enum HubFormatFilter { all, pdf, word, excel, ppt }

/// Web `sortBy: 'recent' | 'name' | 'format'` (mobile cycles the order).
enum HubSortBy { recent, name, format }

/// Web `encryptedBackupMode`: the inline .fily passphrase dialog.
enum BackupDialogKind { export, import }

class BackupDialogState extends Equatable {
  const BackupDialogState({required this.kind, this.rawText});

  final BackupDialogKind kind;
  final String? rawText;

  @override
  List<Object?> get props => [kind, rawText];
}

/// Web `pendingPdfScan`.
class PendingPdfScan {
  const PendingPdfScan({
    required this.fileName,
    required this.scan,
    this.passwordError,
    this.isOpening = false,
  });

  final String fileName;
  final PdfPreScanResult scan;
  final String? passwordError;
  final bool isOpening;

  PendingPdfScan copyWith({String? passwordError, bool? isOpening}) =>
      PendingPdfScan(
        fileName: fileName,
        scan: scan,
        passwordError: passwordError ?? this.passwordError,
        isOpening: isOpening ?? this.isOpening,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingPdfScan &&
          other.fileName == fileName &&
          other.scan == scan &&
          other.passwordError == passwordError &&
          other.isOpening == isOpening;

  @override
  int get hashCode =>
      Object.hash(fileName, scan.hashCode, passwordError, isOpening);
}

/// Sentinel for nullable `copyWith` params on [HubState].
const Object _unset = Object();

class HubState extends Equatable {
  const HubState({
    this.bottomTab = HubBottomTab.documents,
    this.viewTab = HubDocView.recent,
    this.formatFilter = HubFormatFilter.all,
    this.driveFilter,
    this.searchQuery = '',
    this.sortBy = HubSortBy.recent,
    this.isImporting = false,
    this.pendingScan,
    this.backupDialog,
    this.backupNotice,
    this.showCreateModal = false,
    this.showSignatureModal = false,
    this.showAccountSheet = false,
    this.renamingDoc,
  });

  final HubBottomTab bottomTab;
  final HubDocView viewTab;
  final HubFormatFilter formatFilter;
  final DriveSource? driveFilter;
  final String searchQuery;
  final HubSortBy sortBy;
  final bool isImporting;
  final PendingPdfScan? pendingScan;
  final BackupDialogState? backupDialog;

  /// Inline text under the Tools `.fily` card (stays until replaced).
  final String? backupNotice;

  final bool showCreateModal;
  final bool showSignatureModal;
  final bool showAccountSheet;
  final FilyDocument? renamingDoc;

  HubState copyWith({
    HubBottomTab? bottomTab,
    HubDocView? viewTab,
    HubFormatFilter? formatFilter,
    DriveSource? driveFilter,
    bool clearDriveFilter = false,
    String? searchQuery,
    HubSortBy? sortBy,
    bool? isImporting,
    Object? pendingScan = _unset,
    Object? backupDialog = _unset,
    Object? backupNotice = _unset,
    bool? showCreateModal,
    bool? showSignatureModal,
    bool? showAccountSheet,
    Object? renamingDoc = _unset,
  }) {
    return HubState(
      bottomTab: bottomTab ?? this.bottomTab,
      viewTab: viewTab ?? this.viewTab,
      formatFilter: formatFilter ?? this.formatFilter,
      driveFilter: clearDriveFilter
          ? null
          : (driveFilter ?? this.driveFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      isImporting: isImporting ?? this.isImporting,
      pendingScan: pendingScan == _unset
          ? this.pendingScan
          : pendingScan as PendingPdfScan?,
      backupDialog: backupDialog == _unset
          ? this.backupDialog
          : backupDialog as BackupDialogState?,
      backupNotice: backupNotice == _unset
          ? this.backupNotice
          : backupNotice as String?,
      showCreateModal: showCreateModal ?? this.showCreateModal,
      showSignatureModal: showSignatureModal ?? this.showSignatureModal,
      showAccountSheet: showAccountSheet ?? this.showAccountSheet,
      renamingDoc:
          renamingDoc == _unset ? this.renamingDoc : renamingDoc as FilyDocument?,
    );
  }

  @override
  List<Object?> get props => [
        bottomTab,
        viewTab,
        formatFilter,
        driveFilter,
        searchQuery,
        sortBy,
        isImporting,
        pendingScan,
        backupDialog,
        backupNotice,
        showCreateModal,
        showSignatureModal,
        showAccountSheet,
        renamingDoc,
      ];
}

/// Drives the Fily hub (web `DocumentHub.tsx` state + `App.tsx` mutations).
///
/// Reads/writes [WorkspaceStore] (the single source of truth for documents,
/// signatures, activity, drives) and [SettingsStore] for UI toggles.
/// Activity strings are the English, non-localized web verbatims.
class HubCubit extends Cubit<HubState> {
  HubCubit({
    required this._workspace,
    required this._settings,
  }) : super(const HubState());

  final WorkspaceStore _workspace;
  final SettingsStore _settings;

  WorkspaceStore get workspace => _workspace;
  SettingsStore get settings => _settings;
  VaultSettings get settingsValue => _settings.value;
  bool get isEphemeral =>
      _settings.value.workspaceMode == FilyWorkspaceMode.ephemeral;

  List<FilyDocument> get documents => _workspace.documents;
  List<SavedSignature> get signatures => _workspace.signatures;
  List<SessionActivityEntry> get activity => _workspace.activity;
  List<ConnectedDrive> get drives => _workspace.drives;

  // --- Derived (web `filteredDocuments`) -----------------------------------

  Map<String, int> get formatCounts => {
        'all': _workspace.documents.length,
        'pdf':
            _workspace.documents.where((d) => d.format == DocFormat.pdf).length,
        'word': _workspace.documents
            .where((d) => d.format == DocFormat.word)
            .length,
        'excel': _workspace.documents
            .where((d) => d.format == DocFormat.excel)
            .length,
        'ppt': _workspace.documents
            .where((d) => d.format == DocFormat.ppt)
            .length,
      };

  int get pinnedCount =>
      _workspace.documents.where((d) => d.pinned).length;

  /// Web `filteredDocuments` — format + view-tab + drive + search filters,
  /// then sort (name/format localeCompare; recent = keep array order, which
  /// is newest-first because mutations prepend).
  List<FilyDocument> filteredDocuments() {
    final q = state.searchQuery.trim().toLowerCase();
    final list = _workspace.documents
        .where(
          (doc) =>
              (state.formatFilter == HubFormatFilter.all ||
                  doc.format == _formatOf(state.formatFilter)) &&
              (state.viewTab != HubDocView.pinned || doc.pinned) &&
              (state.viewTab != HubDocView.drive ||
                  state.driveFilter == null ||
                  doc.drive == state.driveFilter) &&
              (q.isEmpty ||
                  _metaMatch(doc, q) ||
                  (_metaMatchMetaFalse(doc, q) && _contentMatch(doc, q))),
        )
        .toList();
    switch (state.sortBy) {
      case HubSortBy.name:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case HubSortBy.format:
        list.sort((a, b) => a.format.name.compareTo(b.format.name));
      case HubSortBy.recent:
        break;
    }
    return list;
  }

  static DocFormat _formatOf(HubFormatFilter f) => switch (f) {
        HubFormatFilter.all => DocFormat.pdf, // unreachable (guarded)
        HubFormatFilter.pdf => DocFormat.pdf,
        HubFormatFilter.word => DocFormat.word,
        HubFormatFilter.excel => DocFormat.excel,
        HubFormatFilter.ppt => DocFormat.ppt,
      };

  static bool _metaMatch(FilyDocument doc, String q) {
    final meta =
        '${doc.name} ${doc.format.name} ${doc.metaExtra}'.toLowerCase();
    return meta.contains(q);
  }

  /// `q` does NOT match the meta — gates the deeper content scan (web:
  /// contentMatch only when metaMatch is false).
  static bool _metaMatchMetaFalse(FilyDocument doc, String q) =>
      !_metaMatch(doc, q);

  static bool _contentMatch(FilyDocument doc, String q) {
    final pdf = doc.pdfData;
    if (pdf != null) {
      for (final page in pdf.pages) {
        for (final section in page.sections) {
          if ('${section.heading} ${section.body}'.toLowerCase().contains(q)) {
            return true;
          }
        }
      }
    }
    final word = doc.wordData;
    if (word != null) {
      for (final section in word.sections) {
        if ('${section.heading} ${section.body}'.toLowerCase().contains(q)) {
          return true;
        }
      }
    }
    final ppt = doc.pptData;
    if (ppt != null) {
      for (final slide in ppt.slides) {
        if (slide.title.toLowerCase().contains(q)) return true;
        final bullets = slide.bullets;
        if (bullets != null &&
            bullets.any((b) => b.toLowerCase().contains(q))) {
          return true;
        }
      }
    }
    final excel = doc.excelData;
    if (excel != null) {
      for (final row in excel.rows) {
        if (row.any((cell) => cell.toLowerCase().contains(q))) {
          return true;
        }
      }
    }
    return false;
  }

  /// Web `ndaDoc` / `expenseDoc` lookup for the quick-review cards.
  FilyDocument? get ndaDoc => documents
          .where((d) => d.id == 'doc-nda-pdf')
          .firstOrNull ??
      documents.where((d) => d.format == DocFormat.pdf).firstOrNull;

  FilyDocument? get expenseDoc => documents
          .where((d) => d.id == 'doc-expenses-excel')
          .firstOrNull ??
      documents.where((d) => d.format == DocFormat.excel).firstOrNull;

  FilyDocument? get firstWordDoc =>
      documents.where((d) => d.format == DocFormat.word).firstOrNull;

  FilyDocument? get firstPptDoc =>
      documents.where((d) => d.format == DocFormat.ppt).firstOrNull;

  List<FilyDocument> get pdfDocs =>
      documents.where((d) => d.format == DocFormat.pdf).toList();

  // --- Hub chrome (pure state) ----------------------------------------------

  void setBottomTab(HubBottomTab tab) =>
      emit(state.copyWith(bottomTab: tab));

  /// Web document-view tablist (recent / pinned / drive). Switching to
  /// `drive` resets the drive filter to 'all' (web: chips appear, default
  /// all).
  void setViewTab(HubDocView tab) =>
      emit(state.copyWith(viewTab: tab, clearDriveFilter: true));

  void setDriveFilter(DriveSource? drive) =>
      emit(state.copyWith(driveFilter: drive));

  void setSearchQuery(String query) =>
      emit(state.copyWith(searchQuery: query));

  void setFormatFilter(HubFormatFilter filter) =>
      emit(state.copyWith(formatFilter: filter));

  /// Web sort menu (sets) + mobile cycle button — same target state.
  void setSortBy(HubSortBy sort) => emit(state.copyWith(sortBy: sort));

  /// Mobile sort button cycles recent → name → format → recent.
  void cycleSort() {
    emit(
      state.copyWith(
        sortBy: switch (state.sortBy) {
          HubSortBy.recent => HubSortBy.name,
          HubSortBy.name => HubSortBy.format,
          HubSortBy.format => HubSortBy.recent,
        },
      ),
    );
  }

  /// Web "Reset Filters" (empty state) — search cleared, all formats,
  /// recent view.
  void resetFilters() =>
      emit(state.copyWith(searchQuery: '', formatFilter: HubFormatFilter.all));

  // --- Modal / dialog toggles --------------------------------------------------

  void showCreate({bool open = true}) =>
      emit(state.copyWith(showCreateModal: open));

  void showSignaturePad({bool open = true}) =>
      emit(state.copyWith(showSignatureModal: open));

  void showAccountSheet({bool open = true}) =>
      emit(state.copyWith(showAccountSheet: open));

  void startRename(FilyDocument doc) =>
      emit(state.copyWith(renamingDoc: doc));

  void closeRename() => emit(state.copyWith(renamingDoc: null));

  void openBackupDialog({required BackupDialogKind kind, String? rawText}) =>
      emit(
        state.copyWith(backupDialog: BackupDialogState(
              kind: kind,
              rawText: rawText,
            )),
      );

  void closeBackupDialog() {
    emit(state.copyWith(backupDialog: null));
  }

  void setBackupNotice(String? notice) =>
      emit(state.copyWith(backupNotice: notice));

  // --- Document mutations (web App.tsx strings) --------------------------------

  /// Web `handleOpenDocument` — logs `Opened {name}` (intent is NOT part of
  /// the log line). Navigation itself is the view's job (stub screen).
  void openDocument(FilyDocument doc) =>
      _workspace.log(action: SessionAction.open, detail: 'Opened ${doc.name}');

  void togglePin(String docId) => _workspace.togglePin(docId);

  bool rename(String docId, String newName) => _workspace.rename(docId, newName);

  FilyDocument? duplicate(String docId) => _workspace.duplicate(docId);

  FilyDocument? deleteDocument(String docId) => _workspace.delete(docId);

  void createDocument(FilyDocument doc) => _workspace.createDocument(doc);

  void addSignature(SavedSignature sig) => _workspace.addSignature(sig);

  void deleteSignature(String sigId) => _workspace.deleteSignature(sigId);

  void toggleDrive(DriveSource id) => _workspace.toggleDrive(id);

  void resetDemoWorkspace() => _workspace.resetDemoWorkspace();

  /// Web `handleClearSessionMemory` — manual reason from the hub UI.
  void clearSession() => _workspace.clear(reason: WipeReason.manual);

  // --- Settings toggles (web top-bar / account sheet / Tools) ------------------

  void toggleTheme() => unawaited(
        _settings.update(
          (s) => s.theme = s.theme == 'dark' ? 'light' : 'dark',
        ),
      );

  void toggleLanguage() => unawaited(
        _settings.update((s) => s.lang = s.lang == 'ar' ? 'en' : 'ar'),
      );

  void toggleShowAppbarControllers() => unawaited(
        _settings.update(
          (s) => s.showAppbarControllers = !s.showAppbarControllers,
        ),
      );

  void toggleAutoScanBeforeOpen() => unawaited(
        _settings.update(
          (s) => s.autoScanBeforeOpen = !s.autoScanBeforeOpen,
        ),
      );

  void toggleAlwaysPreviewBeforeDownload() => unawaited(
        _settings.update(
          (s) => s.alwaysPreviewBeforeDownload =
              !s.alwaysPreviewBeforeDownload,
        ),
      );

  // --- Import pipeline (web `handleDeviceFiles`) --------------------------------

  /// Inspects + imports a batch of device files (FAB "Open File", create
  /// modal import, zip "open extracted").
  ///
  /// - PDFs go through the safety scan (honoring `autoScanBeforeOpen`) →
  ///   [PendingPdfScan] state (the view opens [PdfSafetyModal]), or are
  ///   created directly when the scan is off.
  /// - `.txt/.md/.json` become Word-style docs immediately.
  /// - Formats whose packages arrive in later phases return a deferred
  ///   notice (toast) and no doc.
  ///
  /// Returns the single ready doc when exactly one landed (caller navigates
  /// to it), else null.
  Future<FilyDocument?> importDeviceFiles(List<DeviceFileBytes> files) async {
    if (files.isEmpty) return null;
    emit(state.copyWith(isImporting: true));
    FilyDocument? lastReady;
    var importedCount = 0;
    for (final file in files) {
      try {
        final inspection = await compute(
          _inspectDeviceFileIsolate,
          _DeviceFileInspectionArg(
            name: file.name,
            bytes: file.bytes,
            autoScanBeforeOpen: _settings.value.autoScanBeforeOpen,
          ),
        );
        if (inspection is ZipArchiveInspection) {
          emit(state.copyWith(isImporting: false));
          lastImportDeferred = inspection.fileName;
          return null;
        }
        if (inspection is PdfPendingInspection) {
          if (!inspection.passwordPromptOnly) {
            _workspace.log(
              action: SessionAction.scan,
              detail:
                  'Scanned ${file.name} (${inspection.scan.riskLevel.toUpperCase()} risk)',
            );
          }
          _pendingBytes = file.bytes;
          emit(
            state.copyWith(
              isImporting: false,
              pendingScan: PendingPdfScan(
                fileName: file.name,
                scan: inspection.scan,
                passwordError: inspection.passwordPromptOnly
                    ? 'pending-pdf-password-notice'
                    : null,
                isOpening: false,
              ),
            ),
          );
          return null; // stop after first PDF (web: `return`)
        }
        if (inspection is DeferredInspection) {
          lastImportDeferred = '${inspection.fileName} (.${inspection.ext})';
          continue;
        }
        final ready = inspection as ReadyInspection;
        _workspace.createDocument(ready.doc);
        lastReady ??= ready.doc;
        importedCount++;
      } catch (e) {
        rethrow;
      }
    }
    if (importedCount == 1 && lastReady != null) {
      // The localized toasts + navigation happen in the view layer.
    }
    emit(state.copyWith(isImporting: false));
    if (importedCount > 1) {
      importToastMessages = _multiFileMessages(importedCount);
    } else if (importedCount == 1 && lastReady != null) {
      importToastMessages = _singleFileMessages(lastReady.name);
    } else {
      importToastMessages = null;
    }
    return importedCount == 1 ? lastReady : null;
  }

  /// Last deferred filename set when a picked file belongs to Phase 2–4.
  String? lastImportDeferred;

  /// View-layer bridge: localized toast payload set by the last import run
  /// (`(text, isWarning)`). Null = nothing to show.
  Object? importToastMessages;

  static List<Object> _singleFileMessages(String name) => [name, false];

  static List<Object> _multiFileMessages(int n) => [n, false];

  // --- PDF open flow (web `handleConfirmPdfOpen`) --------------------------------

  /// Builds the Phase-1 minimal [PdfData] shell from the pre-scan (real page
  /// parsing = Phase 2 `pdfEngine` port) and creates the document.
  ///
  /// Logs `open` with the raw openMode value (web verbatim) and returns the
  /// created doc so the view can navigate + toast.
  FilyDocument confirmPdfOpen(PdfOpenMode openMode, {String? password}) {
    final pending = state.pendingScan;
    if (pending == null) throw StateError('No pending PDF scan to open.');
    emit(
      state.copyWith(
        pendingScan: pending.copyWith(isOpening: true),
      ),
    );

    final doc = PdfShellBuilder.document(
      scan: pending.scan,
      openMode: openMode,
    );

    emit(state.copyWith(pendingScan: null));
    _pendingBytes = null;
    _workspace.createDocument(doc);
    final modeWire = switch (openMode) {
      PdfOpenMode.asIs => 'as-is',
      PdfOpenMode.safeCopy => 'safe-copy',
      PdfOpenMode.rasterized => 'rasterized',
    };
    _workspace.log(
      action: SessionAction.open,
      detail: 'Opened ${doc.name} ($modeWire)',
    );
    pdfOpenToastMode = openMode;
    pdfOpenToastName = doc.name;
    return doc;
  }

  /// Open-mode toast metadata set by the last [confirmPdfOpen] call.
  PdfOpenMode? pdfOpenToastMode;
  String? pdfOpenToastName;

  /// The raw imported PDF bytes for the current pending scan (kept for the
  /// Phase 2 engine; the Phase-1 shell only needs the scan result).
  // ignore: unused_field
  List<int>? _pendingBytes;

  void cancelPendingScan() {
    _pendingBytes = null;
    emit(state.copyWith(pendingScan: null));
  }

  /// Re-enters the password prompt with an error (web:
  /// `PdfPasswordRequiredError` catch). Phase 1 has no engine so this is
  /// used by retry-after-cancel flows; the scanner itself never throws a
  /// password error.
  void setPendingScanPasswordError(String error) {
    final pending = state.pendingScan;
    if (pending == null) return;
    emit(
      state.copyWith(
        pendingScan: pending.copyWith(passwordError: error, isOpening: false),
      ),
    );
  }

  // --- Encrypted .fily workspace (web Tools card + backup dialog) --------------

  /// Encrypts the current `{documents, signatures}` (web payload shape) to
  /// the `fily-encrypted-v1` envelope bytes. The view saves via
  /// `FilePicker.saveFile`.
  Future<Uint8ListProxy> encryptWorkspaceBytes(String passphrase) async {
    final payload = {
      'documents': _workspace.documents.map((d) => d.toJson()).toList(),
      'signatures':
          _workspace.signatures.map((s) => s.toJson()).toList(),
    };
    final envelope = await CryptoWorkspace.encryptWorkspacePayload(
      payload,
      passphrase,
    );
    return Uint8ListProxy(utf8.encoder.convert(envelope));
  }

  /// After a successful save (web): close the dialog, notice + activity.
  void finishEncryptedExport() {
    emit(state.copyWith(backupDialog: null));
    _workspace.log(
      action: SessionAction.export,
      detail: 'Exported encrypted .fily workspace',
    );
    exportDone = true;
  }

  bool exportDone = false;

  void exportFailed(String message) {
    emit(state.copyWith(backupNotice: message));
  }

  /// Web `handleImportWorkspaceFile` — branch on the `"fily-encrypted-v1"`
  /// marker. Encrypted text opens the passphrase dialog; plain JSON imports
  /// immediately (or sets an error notice).
  Future<void> importWorkspaceFileText(String text) async {
    if (text.contains('"fily-encrypted-v1"')) {
      emit(
        state.copyWith(
          backupDialog: BackupDialogState(
            kind: BackupDialogKind.import,
            rawText: text,
          ),
        ),
      );
      return;
    }
    try {
      final dynamic decoded = jsonDecode(text);
      if (decoded is! Map) throw const FormatException('not an object');
      final dynamic docsRaw = decoded['documents'];
      final dynamic sigsRaw = decoded['signatures'];
      if (docsRaw is List && docsRaw.isNotEmpty) {
        final docs = docsRaw
            .whereType<Map>()
            .map((m) => FilyDocument.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        final sigs = sigsRaw is List
            ? sigsRaw
                .whereType<Map>()
                .map((m) => SavedSignature.fromJson(Map<String, dynamic>.from(m)))
                .toList()
            : _workspace.signatures;
        _workspace.importWorkspace(documents: docs, signatures: sigs);
        importWorkspaceNotice = 'restored';
        importWorkspaceCount = docs.length;
      } else {
        importWorkspaceNotice = 'invalid';
      }
    } on FormatException {
      importWorkspaceNotice = 'unreadable';
    } catch (_) {
      importWorkspaceNotice = 'unreadable';
    }
  }

  /// Raw-JSON import result set by the last [importWorkspaceFileText] call:
  /// `'restored' | 'invalid' | 'unreadable'` with the doc count.
  String? importWorkspaceNotice;
  int importWorkspaceCount = 0;

  /// Web `handleDecryptWorkspace` — decrypt the dialog's `.fily` text with
  /// the passphrase and import. Returns a result token the view maps to the
  /// exact localized notice / error strings.
  Future<String> decryptAndImportWorkspace(
    String rawText,
    String passphrase,
  ) async {
    try {
      final dynamic decoded = await CryptoWorkspace.decryptWorkspacePayload<
          dynamic>(rawText, passphrase);
      if (decoded is! Map) throw const FormatException('not an object');
      final dynamic docsRaw = decoded['documents'];
      if (docsRaw is! List) {
        return 'no-documents';
      }
      final docs = docsRaw
          .whereType<Map>()
          .map((m) => FilyDocument.fromJson(Map<String, dynamic>.from(m)))
          .toList();
      final dynamic sigsRaw = decoded['signatures'];
      final sigs = sigsRaw is List
          ? sigsRaw
              .whereType<Map>()
              .map((m) => SavedSignature.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : _workspace.signatures;
      _workspace.importWorkspace(documents: docs, signatures: sigs);
      return 'decrypted';
    } on FilyCryptoException {
      return 'wrong-passphrase';
    } catch (_) {
      return 'wrong-passphrase';
    }
  }

  /// Success path of a decrypt-import (web): close dialog + notice.
  void finishDecryptedImport(int count) {
    emit(state.copyWith(backupDialog: null));
    importWorkspaceNotice = 'decrypted';
    importWorkspaceCount = count;
  }
}

class _DeviceFileInspectionArg {
  const _DeviceFileInspectionArg({
    required this.name,
    required this.bytes,
    required this.autoScanBeforeOpen,
  });

  final String name;
  final List<int> bytes;
  final bool autoScanBeforeOpen;
}

Future<IncomingFileInspection> _inspectDeviceFileIsolate(
  _DeviceFileInspectionArg arg,
) =>
    DeviceFileInspection.inspect(
      DeviceFileBytes(name: arg.name, bytes: arg.bytes),
      autoScanBeforeOpen: arg.autoScanBeforeOpen,
    );

/// Small transport for `compute()`-friendly `Uint8List` results.
class Uint8ListProxy {
  const Uint8ListProxy(this.bytes);

  final List<int> bytes;
}
