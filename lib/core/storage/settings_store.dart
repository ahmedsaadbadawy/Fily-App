import 'package:flutter/foundation.dart';

import 'offline_vault_service.dart';

/// Observable, app-wide UI settings (the plan's Hive-backed
/// `fily_settings`). [FilyApp] listens to this to apply theme/locale;
/// feature UI (hub appbar, splash language toggle) updates through
/// [update], which persists via [OfflineVaultService.saveSettings].
final class SettingsStore extends ValueNotifier<VaultSettings> {
  SettingsStore({required this._vault, VaultSettings? initial})
      : super(initial ?? VaultSettings.defaults());

  final OfflineVaultService _vault;

  /// Loads settings from Hive (called once during bootstrap).
  Future<VaultSettings> load() async {
    value = await _vault.loadSettings();
    return value;
  }

  /// Applies `mutate` to a copy of the current settings, persists, and
  /// notifies.
  Future<void> update(void Function(VaultSettings next) mutate) async {
    final current = value;
    final next = VaultSettings(
      lang: current.lang,
      theme: current.theme,
      workspaceMode: current.workspaceMode,
      showAppbarControllers: current.showAppbarControllers,
      autoScanBeforeOpen: current.autoScanBeforeOpen,
      alwaysPreviewBeforeDownload: current.alwaysPreviewBeforeDownload,
    );
    mutate(next);
    value = next;
    await _vault.saveSettings(next);
  }
}
