import 'dart:convert';

import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/models/workspace_models.dart';
import 'package:fily/core/security/security_scanner.dart';
import 'package:fily/core/storage/offline_vault_service.dart';
import 'package:fily/core/storage/secure_key_store.dart';
import 'package:fily/core/storage/settings_store.dart';
import 'package:fily/core/storage/workspace_store.dart';
import 'package:fily/features/hub/hub_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryKeyStore implements VaultKeyStore {
  String? _passphrase;

  @override
  Future<void> clearPassphrase() async => _passphrase = null;

  @override
  Future<bool> hasPassphrase() async =>
      _passphrase != null && _passphrase!.isNotEmpty;

  @override
  Future<String?> readPassphrase() async => _passphrase;

  @override
  Future<void> writePassphrase(String passphrase) async =>
      _passphrase = passphrase;
}

void main() {
  late WorkspaceStore workspace;
  late SettingsStore settings;
  late HubCubit cubit;

  setUp(() {
    final vault = OfflineVaultService(keyStore: _MemoryKeyStore());
    workspace = WorkspaceStore(WorkspaceSnapshot.seed());
    settings = SettingsStore(vault: vault, initial: VaultSettings.defaults());
    cubit = HubCubit(workspace: workspace, settings: settings);
  });

  tearDown(() async {
    await cubit.close();
    settings.dispose();
    workspace.dispose();
  });

  group('HubCubit state transitions', () {
    test('togglePin flips pinned state and updates pinnedCount', () {
      final target = cubit.documents.first;
      final before = cubit.pinnedCount;
      cubit.togglePin(target.id);
      final after = cubit.documents.firstWhere((d) => d.id == target.id);
      expect(after.pinned, !target.pinned);
      expect(cubit.pinnedCount, target.pinned ? before - 1 : before + 1);
    });

    test('rename rejects blank string and stamps editedLabel on success', () {
      final target = cubit.documents.first;
      expect(cubit.rename(target.id, '   '), isFalse);
      expect(cubit.rename(target.id, 'Quarterly_Report.pdf'), isTrue);
      final updated = cubit.documents.firstWhere((d) => d.id == target.id);
      expect(updated.name, 'Quarterly_Report.pdf');
      expect(updated.editedLabel, 'Renamed just now');
    });

    test('duplicate inserts _copy before extension and logs create', () {
      final target = cubit.documents.first;
      final copy = cubit.duplicate(target.id);
      expect(copy, isNotNull);
      expect(copy!.name, contains('_copy'));
      expect(cubit.activity.first.action, SessionAction.create);
      expect(cubit.activity.first.detail, 'Duplicated ${target.name}');
    });

    test('deleteDocument removes target and logs clear', () {
      final target = cubit.documents.first;
      final countBefore = cubit.documents.length;
      final removed = cubit.deleteDocument(target.id);
      expect(removed?.id, target.id);
      expect(cubit.documents.length, countBefore - 1);
      expect(cubit.activity.first.action, SessionAction.clear);
    });

    test('filters by format, drive, pinned, and search query', () {
      cubit.setFormatFilter(HubFormatFilter.pdf);
      expect(
        cubit.filteredDocuments().every((d) => d.format == DocFormat.pdf),
        isTrue,
      );

      cubit.resetFilters();
      cubit.setViewTab(HubDocView.drive);
      cubit.setDriveFilter(DriveSource.local);
      expect(
        cubit.filteredDocuments().every((d) => d.drive == DriveSource.local),
        isTrue,
      );

      cubit.setViewTab(HubDocView.recent);
      final target = cubit.documents.first;
      cubit.setSearchQuery(target.name.substring(0, 4).toLowerCase());
      expect(cubit.filteredDocuments().any((d) => d.id == target.id), isTrue);
    });

    test('confirmPdfOpen creates shell doc and logs raw open mode', () {
      const scan = PdfPreScanResult(
        fileName: 'nda.pdf',
        fileSizeBytes: 2048,
        sha256: 'abc123',
        riskLevel: 'low',
        findings: ['Clean'],
        removableItems: [],
        detectedUrls: [],
        blockedUrls: [],
        isEncrypted: false,
        hasDigitalSignature: false,
        estimatedObjects: 2,
        estimatedPages: 3,
      );
      cubit.emit(
        cubit.state.copyWith(
          pendingScan: const PendingPdfScan(fileName: 'nda.pdf', scan: scan),
        ),
      );
      final created = cubit.confirmPdfOpen(PdfOpenMode.safeCopy);
      expect(created.name, 'nda.pdf');
      expect(created.pdfData!.totalPages, 3);
      expect(cubit.state.pendingScan, isNull);
      expect(cubit.activity.first.action, SessionAction.open);
      expect(cubit.activity.first.detail, 'Opened nda.pdf (safe-copy)');
    });

    test('encrypt and decrypt .fily workspace round-trip', () async {
      final originalCount = cubit.documents.length;
      final exported = await cubit.encryptWorkspaceBytes('correct-horse');
      final text = utf8.decode(exported.bytes);
      expect(text, contains('"fily-encrypted-v1"'));

      final bad = await cubit.decryptAndImportWorkspace(text, 'wrong-pass');
      expect(bad, 'wrong-passphrase');

      cubit.clearSession();
      expect(cubit.documents, isEmpty);

      final ok = await cubit.decryptAndImportWorkspace(text, 'correct-horse');
      expect(ok, 'decrypted');
      expect(cubit.documents.length, originalCount);
    });
  });
}
