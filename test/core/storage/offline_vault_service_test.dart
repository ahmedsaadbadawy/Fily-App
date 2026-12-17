import 'dart:io';

import 'package:fily/core/crypto/crypto_workspace.dart';
import 'package:fily/core/storage/offline_vault_service.dart';
import 'package:fily/core/storage/secure_key_store.dart';
import 'package:fily/core/templates/initial_documents.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;

// The Hive settings box name is a private const in OfflineVaultService;
// this is the on-disk box name the service uses for UI settings.
const _settingsBox = 'fily_settings';

/// In-memory passphrase store — no platform channels in tests.
final class FakeKeyStore implements VaultKeyStore {
  String? _passphrase;

  @override
  Future<String?> readPassphrase() async => _passphrase;

  @override
  Future<void> writePassphrase(String passphrase) async {
    _passphrase = passphrase;
  }

  @override
  Future<bool> hasPassphrase() async => _passphrase != null;

  @override
  Future<void> clearPassphrase() async => _passphrase = null;
}

void main() {
  late Directory tmp;
  late FakeKeyStore keyStore;
  late OfflineVaultService vault;
  late String vaultFile;
  late VaultSettings vaultSettings;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('fily_vault_test.');
    // Fresh process per test file: Hive is initialized exactly once.
    Hive.init(p.join(tmp.path, 'hive'));
  });

  setUp(() {
    keyStore = FakeKeyStore();
    vaultFile = p.join(tmp.path, 'vault.fily');
    vault = OfflineVaultService(keyStore: keyStore, vaultPath: vaultFile);
    vaultSettings = VaultSettings.defaults();
  });

  tearDown(() async {
    final file = File(vaultFile);
    if (file.existsSync()) await file.delete();
    if (Hive.isBoxOpen(_settingsBox)) {
      await Hive.box(_settingsBox).close();
    }
  });

  tearDownAll(() async {
    await tmp.delete(recursive: true);
  });

  group('bootstrap', () {
    test(
        'first launch (offline vault): seeds INITIAL_* + stores '
        'auto-generated passphrase', () async {
      final snap = await vault.bootstrap(settings: vaultSettings);

      // The on-disk file is the encrypted envelope — not plaintext.
      final text = await File(vaultFile).readAsString();
      expect(text, contains('"format": "fily-encrypted-v1"'));
      expect(text, contains('"iterations": ${CryptoWorkspace.pbkdf2Iterations}'));
      expect(text, isNot(contains('doc-lease-pdf')));

      // Passphrase auto-generated and kept at rest (Keychain in prod).
      final stored = await keyStore.readPassphrase();
      expect(stored, isNotNull);
      expect(stored!.trim().length,
          greaterThanOrEqualTo(CryptoWorkspace.minPassphraseLength));

      // Seed contents 1:1 from the web templates.
      expect(snap.documents, hasLength(InitialDocuments.documents.length));
      expect(snap.documents.first['id'], 'doc-lease-pdf');
      expect(snap.signatures, hasLength(InitialDocuments.signatures.length));
      expect(snap.drives, hasLength(InitialDocuments.drives.length));

      // Web `sessionLog` seed entry (App.tsx): the "open" log line.
      expect(snap.activity, hasLength(1));
      expect(snap.activity.first['action'], 'open');
      expect(
        snap.activity.first['detail'],
        'Started memory-only private workspace (zero disk persistence)',
      );
    });

    test('first launch (ephemeral): in-memory seed, nothing on disk',
        () async {
      vaultSettings.workspaceMode = FilyWorkspaceMode.ephemeral;
      final snap = await vault.bootstrap(settings: vaultSettings);

      expect(File(vaultFile).existsSync(), isFalse);
      expect(await keyStore.readPassphrase(), isNull);
      expect(snap.documents, isNotEmpty);
      expect(snap.activity.first['action'], 'open');
    });

    test('vault file exists without a stored passphrase → VaultError',
        () async {
      await vault.bootstrap(settings: vaultSettings);
      await keyStore.clearPassphrase();

      expect(
        vault.bootstrap(settings: vaultSettings),
        throwsA(isA<VaultError>()),
      );
    });

    test('wrong stored passphrase → VaultError (GCM auth failure)', () async {
      await vault.bootstrap(settings: vaultSettings);
      await keyStore.writePassphrase('wrong-passphrase');

      expect(
        vault.bootstrap(settings: vaultSettings),
        throwsA(isA<VaultError>()),
      );
    });
  });

  group('saveWorkspace round-trip', () {
    test('mutated payload survives a service restart (relaunch)', () async {
      final seeded = await vault.bootstrap(settings: vaultSettings);

      final edited = WorkspaceSnapshot(
        documents: [
          ...seeded.documents,
          {'id': 'doc-roundtrip', 'title': 'Round trip marker'},
        ],
        signatures: seeded.signatures,
        activity: [
          {
            'id': 'log-roundtrip',
            'timestamp': '12:00',
            'action': 'create',
            'detail': 'Round trip',
          },
          ...seeded.activity,
        ],
        drives: seeded.drives,
      );
      await vault.saveWorkspace(edited);

      // Fresh service instance = app relaunch.
      final reloaded = await OfflineVaultService(
        keyStore: keyStore,
        vaultPath: vaultFile,
      ).bootstrap(settings: vaultSettings);

      expect(
        reloaded.documents.any((d) => d['id'] == 'doc-roundtrip'),
        isTrue,
      );
      expect(reloaded.documents,
          hasLength(seeded.documents.length + 1));
      expect(reloaded.activity.first['id'], 'log-roundtrip');
      expect(reloaded.activity, hasLength(seeded.activity.length + 1));
      expect(reloaded.signatures.length, seeded.signatures.length);
      expect(reloaded.drives.length, seeded.drives.length);
    });

    test('setPassphrase re-keys the vault and preserves the data',
        () async {
      final seeded = await vault.bootstrap(settings: vaultSettings);
      await vault.setPassphrase('brand-new-passphrase');

      final reloaded = await vault.bootstrap(settings: vaultSettings);
      expect(await keyStore.readPassphrase(), 'brand-new-passphrase');
      expect(reloaded.documents.length, seeded.documents.length);
      expect(reloaded.documents.first, seeded.documents.first);
      expect(reloaded.activity.length, seeded.activity.length);
    });

    test('short new passphrase is rejected (web rule: ≥ 6 chars)',
        () async {
      await vault.bootstrap(settings: vaultSettings);
      expect(
        vault.setPassphrase('abc'),
        throwsA(isA<FilyCryptoException>()),
      );
    });
  });

  group('loadWorkspace', () {
    test('loadWorkspace without any stored passphrase → VaultError',
        () async {
      expect(
        vault.loadWorkspace(),
        throwsA(
          isA<VaultError>().having(
            (e) => e.message,
            'message',
            'No vault passphrase stored.',
          ),
        ),
      );
    });
  });

  group('settings (Hive `fily_settings` box)', () {
    test('loadSettings returns web defaults on first run', () async {
      final defaults = VaultSettings.defaults();
      final loaded = await vault.loadSettings();
      expect(loaded.lang, defaults.lang);
      expect(loaded.theme, defaults.theme);
      expect(loaded.workspaceMode, defaults.workspaceMode);
      expect(loaded.showAppbarControllers, defaults.showAppbarControllers);
      expect(loaded.autoScanBeforeOpen, defaults.autoScanBeforeOpen);
      expect(
          loaded.alwaysPreviewBeforeDownload,
          defaults.alwaysPreviewBeforeDownload);
    });

    test('saveSettings → loadSettings round-trips every field', () async {
      await vault.saveSettings(VaultSettings(
        lang: 'en',
        theme: 'dark',
        workspaceMode: FilyWorkspaceMode.ephemeral,
        showAppbarControllers: true,
        autoScanBeforeOpen: true,
        alwaysPreviewBeforeDownload: false,
      ));

      final reloaded = await vault.loadSettings();
      expect(reloaded.lang, 'en');
      expect(reloaded.theme, 'dark');
      expect(reloaded.workspaceMode, FilyWorkspaceMode.ephemeral);
      expect(reloaded.showAppbarControllers, isTrue);
      expect(reloaded.autoScanBeforeOpen, isTrue);
      expect(reloaded.alwaysPreviewBeforeDownload, isFalse);
    });
  });
}
