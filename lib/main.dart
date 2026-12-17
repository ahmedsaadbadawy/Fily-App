import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/di/injection.dart' as di;
import 'core/local/cache_helper.dart';
import 'core/storage/offline_vault_service.dart';
import 'core/storage/settings_store.dart';
import 'core/storage/workspace_store.dart';
import 'generated/codegen_loader.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Hive.initFlutter();
  await CacheHelper.initCache();
  await di.init();

  // Vault bootstrap (plan Phase 0 §8): load persisted settings, then load
  // the encrypted `.fily` workspace (or seed INITIAL_* on first launch).
  final vault = di.sl<OfflineVaultService>();
  final store = di.sl<WorkspaceStore>();
  final settingsStore = di.sl<SettingsStore>();
  await settingsStore.load();
  try {
    final snapshot = await vault.bootstrap(settings: settingsStore.value);
    store.commit(snapshot);
  } on VaultError {
    // Corrupt or locked vault file: keep the app usable with the seed
    // workspace; Settings will surface the passphrase problem.
    store.commit(WorkspaceSnapshot.seed());
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      assetLoader: const CodegenLoader(),
      child: const FilyApp(),
    ),
  );
}
