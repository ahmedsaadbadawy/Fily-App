import 'dart:io';

import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../crypto/crypto_workspace.dart';
import '../templates/initial_documents.dart';
import 'secure_key_store.dart';

/// Workspace mode (plan rule §1: the user chooses in Settings → Storage).
enum FilyWorkspaceMode {
  /// Default: encrypted `.fily` envelope in the app sandbox.
  offlineVault,

  /// Memory-only; 15-minute idle auto-clear (see [IdlePrivacyGuard]).
  ephemeral;

  String get wire => name;
}

/// Unencrypted UI settings, persisted in the Hive `fily_settings` box.
///
/// Web `WorkspaceUiSettings` (storage.ts) + `workspaceMode` from the plan's
/// two workspace modes. Defaults mirror `getDefaultWorkspaceSettings()`:
/// Arabic, light theme, appbar controllers hidden, auto-scan OFF, no forced
/// preview, offline vault.
class VaultSettings {
  VaultSettings({
    required this.lang,
    required this.theme,
    required this.workspaceMode,
    required this.showAppbarControllers,
    required this.autoScanBeforeOpen,
    required this.alwaysPreviewBeforeDownload,
  });

  factory VaultSettings.defaults() => VaultSettings(
        lang: 'ar',
        theme: 'light',
        workspaceMode: FilyWorkspaceMode.offlineVault,
        showAppbarControllers: false,
        autoScanBeforeOpen: false,
        alwaysPreviewBeforeDownload: false,
      );

  factory VaultSettings.fromMap(Map<String, dynamic> json) => VaultSettings(
        lang: json['lang'] as String? ?? 'ar',
        theme: json['theme'] as String? ?? 'light',
        workspaceMode: FilyWorkspaceMode.values.firstWhere(
          (m) => m.wire == json['workspaceMode'],
          orElse: () => FilyWorkspaceMode.offlineVault,
        ),
        showAppbarControllers:
            json['showAppbarControllers'] as bool? ?? false,
        autoScanBeforeOpen: json['autoScanBeforeOpen'] as bool? ?? false,
        alwaysPreviewBeforeDownload:
            json['alwaysPreviewBeforeDownload'] as bool? ?? false,
      );

  String lang;
  String theme;
  FilyWorkspaceMode workspaceMode;
  bool showAppbarControllers;
  bool autoScanBeforeOpen;
  bool alwaysPreviewBeforeDownload;

  Map<String, dynamic> toMap() => {
        'lang': lang,
        'theme': theme,
        'workspaceMode': workspaceMode.wire,
        'showAppbarControllers': showAppbarControllers,
        'autoScanBeforeOpen': autoScanBeforeOpen,
        'alwaysPreviewBeforeDownload': alwaysPreviewBeforeDownload,
      };
}

/// One decrypted workspace snapshot (web in-memory state: documents,
/// signatures, activity). Drives are seeded ants on the web, but they
/// are carried here so vault exports/import round-trips losslessly.
class WorkspaceSnapshot {
  const WorkspaceSnapshot({
    required this.documents,
    required this.signatures,
    required this.activity,
    required this.drives,
  });

  final List<Map<String, dynamic>> documents;
  final List<Map<String, dynamic>> signatures;
  final List<Map<String, dynamic>> activity;
  final List<Map<String, dynamic>> drives;

  /// Initial seed (web `INITIAL_DOCUMENTS` / `INITIAL_SIGNATURES` /
  /// `INITIAL_DRIVES`), used on first launch and by ephemeral mode.
  static WorkspaceSnapshot seed() => WorkspaceSnapshot(
        documents: InitialDocuments.documents
            .map((d) => Map<String, dynamic>.from(d.toJson()))
            .toList(),
        signatures: InitialDocuments.signatures
            .map((d) => Map<String, dynamic>.from(d.toJson()))
            .toList(),
        activity: [seedOpenEntry()],
        drives:
            InitialDocuments.drives.map((d) => d.toJson()).toList(),
      );

  /// Web `sessionLog` initial entry (`App.tsx`): the workspace "open" log.
  /// `timestamp` follows the web `toLocaleTimeString([], {hour: '2-digit',
  /// minute: '2-digit'})` shape.
  static Map<String, dynamic> seedOpenEntry() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return {
      'id': 'log-${now.millisecondsSinceEpoch}',
      'timestamp': '${two(now.hour)}:${two(now.minute)}',
      'action': 'open',
      'detail': 'Started memory-only private workspace (zero disk persistence)',
    };
  }
}

/// Thrown when the vault file exists but cannot be read (e.g. wrong
/// passphrase). The app should surface a retry/forgot dialog.
final class VaultError implements Exception {
  VaultError(this.message);

  final String message;

  @override
  String toString() => 'VaultError: $message';
}

/// Owns the on-disk `.fily` vault (encrypted) and the unencrypted UI
/// settings in Hive.
///
/// Vault shape (one JSON object inside the encrypted envelope):
/// `{documents, signatures, activity, drives}` — the four web state slices,
/// stored as plain maps so any web-wire document parses into
/// [FilyDocument.fromJson] without a second conversion layer.
final class OfflineVaultService {
  OfflineVaultService({required this._keyStore, String? vaultPath})
      : _explicitVaultPath = vaultPath;

  static const String _settingsBox = 'fily_settings';
  static const String _settingsKey = 'settings';
  static const String _fileName = 'fily_vault.fily';

  static const String _kDocuments = 'documents';
  static const String _kSignatures = 'signatures';
  static const String _kActivity = 'activity';
  static const String _kDrives = 'drives';

  final VaultKeyStore _keyStore;
  final String? _explicitVaultPath;

  /// `<Application Support>/fily_vault.fily` (overridable in tests).
  Future<String> get vaultPath async {
    final explicit = _explicitVaultPath;
    if (explicit != null) return explicit;
    final dir = await getApplicationSupportDirectory();
    return p.join(dir.path, _fileName);
  }

  // --- Settings (Hive, unencrypted — plan: "no secrets") --------

  Future<Box<dynamic>> _openSettings() async {
    if (!Hive.isBoxOpen(_settingsBox)) {
      await Hive.openBox<dynamic>(_settingsBox);
    }
    final box = Hive.box<dynamic>(_settingsBox);
    return box;
  }

  Future<VaultSettings> loadSettings() async {
    final box = await _openSettings();
    final raw = box.get(_settingsKey);
    if (raw is Map) {
      return VaultSettings.fromMap(Map<String, dynamic>.from(raw));
    }
    return VaultSettings.defaults();
  }

  Future<void> saveSettings(VaultSettings settings) async {
    final box = await _openSettings();
    await box.put(_settingsKey, settings.toMap());
  }

  /// Convenience setters used by the app (theme/lang/mode toggles).
  Future<void> updateSettings(
    VaultSettings Function(VaultSettings current) update,
  ) async {
    final current = await loadSettings();
    final next = update(current);
    await saveSettings(next);
  }

  // --- Vault file -------------------------------------------------

  /// True when an encrypted `.fily` file already exists on disk.
  Future<bool> vaultExists() async {
    final file = File(await vaultPath);
    return file.existsSync();
  }

  /// Reads the vault path for export (Tools → Export Encrypted .fily).
  Future<String> readVaultBytes() async {
    final file = File(await vaultPath);
    if (!file.existsSync()) {
      throw  VaultError('No Fily vault file exists yet.');
    }
    return file.readAsStringSync();
  }

  /// Writes raw (already-encrypted) envelope text — used when importing a
  /// user-supplied `.fily` backup after verifying the passphrase.
  Future<void> writeVaultBytes(String envelopeText) async {
    final file = File(await vaultPath);
    await file.create(recursive: true);
    await file.writeAsString(envelopeText, flush: true);
  }

  Future<void> deleteVaultFile() async {
    final file = File(await vaultPath);
    if (file.existsSync()) {
      await file.delete();
    }
    await _keyStore.clearPassphrase();
  }

  /// Decrypted workspace payload shape:
  /// `{'documents': [...], 'signatures': [...], 'activity': [...], 'drives': [...]}`
  Future<Map<String, dynamic>> _readRaw(String passphrase) async {
    final envelope = await File(await vaultPath).readAsString();
    final dynamic decoded =
        await CryptoWorkspace.decryptWorkspacePayload<dynamic>(
      envelope,
      passphrase,
    );
    if (decoded is! Map) {
      throw  VaultError('Vault payload is not a workspace object.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<void> _writeRaw(
    Map<String, dynamic> payload,
    String passphrase,
  ) async {
    final envelope = await CryptoWorkspace.encryptWorkspacePayload(
      payload,
      passphrase,
    );
    final file = File(await vaultPath);
    await file.create(recursive: true);
    await file.writeAsString(envelope, flush: true);
  }

  // --- Bootstrap ---------------------------------------------------

  /// First-launch bootstrap (main.dart):
  ///  1. no vault file + no stored passphrase → seed `INITIAL_*` + store a
  ///     generated passphrase (offline vault mode); returns `seeded: true`.
  ///  2. vault file exists → decrypt with the stored passphrase and return
  ///     the snapshot.
  ///  3. ephemeral mode with no vault yet → in-memory seed, nothing on disk.
  ///
  /// Throws [VaultError] when the file exists but does not decrypt (the
  /// caller shows a passphrase-retry / reset dialog).
  Future<WorkspaceSnapshot> bootstrap({
    required VaultSettings settings,
    String? generatedPassphrase,
  }) async {
    if (await vaultExists()) {
      final stored = await _keyStore.readPassphrase();
      if (stored == null || stored.isEmpty) {
        throw  VaultError(
          'A Fily vault was found but no stored passphrase exists.',
        );
      }
      try {
        final raw = await _readRaw(stored);
        return WorkspaceSnapshot(
          documents: _asDocumentList(raw[_kDocuments]),
          signatures: _asDocumentList(raw[_kSignatures]),
          activity: _asDocumentList(raw[_kActivity]),
          drives: _asDocumentList(raw[_kDrives]),
        );
      } on FilyCryptoException catch (e) {
        throw VaultError(e.message);
      }
    }

    final seed = _seedPayload();
    if (settings.workspaceMode == FilyWorkspaceMode.offlineVault) {
      final passphrase =
          generatedPassphrase ?? await _generatePassphrase();
      await _keyStore.writePassphrase(passphrase);
      await _writeRaw(seed, passphrase);
    }
    return _snapshotFromPayload(seed);
  }

  /// Loads an existing vault (Settings → switch mode / app relaunch).
  Future<WorkspaceSnapshot> loadWorkspace() async {
    final stored = await _keyStore.readPassphrase();
    if (stored == null || stored.isEmpty) {
      throw  VaultError('No vault passphrase stored.');
    }
    try {
      final raw = await _readRaw(stored);
      return WorkspaceSnapshot(
        documents: _asDocumentList(raw[_kDocuments]),
        signatures: _asDocumentList(raw[_kSignatures]),
        activity: _asDocumentList(raw[_kActivity]),
        drives: _asDocumentList(raw[_kDrives]),
      );
    } on FilyCryptoException catch (e) {
      throw VaultError(e.message);
    }
  }

  /// Persists the current in-memory workspace (offline vault mode only).
  Future<void> saveWorkspace(WorkspaceSnapshot snapshot) async {
    final passphrase = await _keyStore.readPassphrase();
    if (passphrase == null || passphrase.isEmpty) {
      return; // ephemeral mode: nothing to persist
    }
    await _writeRaw(
      _payloadFromSnapshot(snapshot),
      passphrase,
    );
  }

  // --- Passphrase control (Settings → Storage) ---------------------

  /// First-launch auto-generated passphrase (kept in the Keychain).
  Future<String> _generatePassphrase() async {
    final compact =
        DateTime.now()
            .toUtc()
            .toIso8601String()
            .replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    return 'fily-$compact';
  }

  /// Rotates the passphrase by re-encrypting the vault under the new key.
  Future<void> setPassphrase(String nextPassphrase) async {
    if (nextPassphrase.trim().length <
        CryptoWorkspace.minPassphraseLength) {
      throw  FilyCryptoException(
        'Passphrase must be at least 6 characters.',
      );
    }
    if (!await vaultExists()) {
      throw  VaultError('No Fily vault exists to re-key yet.');
    }
    final stored = await _keyStore.readPassphrase();
    if (stored == null || stored.isEmpty) {
      await _keyStore.writePassphrase(nextPassphrase);
      return;
    }
    final raw = await _readRaw(stored);
    await _writeRaw(raw, nextPassphrase);
    await _keyStore.writePassphrase(nextPassphrase);
  }

  // --- Mapping helpers ----------------------------------------------

  static List<Map<String, dynamic>> _asDocumentList(dynamic raw) {
    if (raw is! List) return  [];
    return raw
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  Map<String, dynamic> _payloadFromSnapshot(WorkspaceSnapshot s) => {
        _kDocuments: s.documents,
        _kSignatures: s.signatures,
        _kActivity: s.activity,
        _kDrives: s.drives,
      };

  Map<String, dynamic> _seedPayload() => {
        _kDocuments: InitialDocuments.documents
            .map((d) => Map<String, dynamic>.from(d.toJson()))
            .toList(),
        _kSignatures: InitialDocuments.signatures
            .map((d) => Map<String, dynamic>.from(d.toJson()))
            .toList(),
        _kActivity: [WorkspaceSnapshot.seedOpenEntry()],
        _kDrives:
            InitialDocuments.drives.map((d) => d.toJson()).toList(),
      };

  static WorkspaceSnapshot _snapshotFromPayload(Map<String, dynamic> raw) =>
      WorkspaceSnapshot(
        documents: _asDocumentList(raw[_kDocuments]),
        signatures: _asDocumentList(raw[_kSignatures]),
        activity: _asDocumentList(raw[_kActivity]),
        drives: _asDocumentList(raw[_kDrives]),
      );
}
