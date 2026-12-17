import 'package:get_it/get_it.dart';

import '../../features/splash/presentation/cubit/splash_cubit.dart';
import '../storage/idle_privacy_guard.dart';
import '../storage/offline_vault_service.dart';
import '../storage/secure_key_store.dart';
import '../storage/settings_store.dart';
import '../storage/workspace_store.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Splash
  // data sources
  // repositories
  // use cases
  // Cubits
  sl.registerFactory(() => SplashCubit());

  // Fily storage / vault (plan Phase 0 §7)
  sl
    ..registerLazySingleton<VaultKeyStore>(() => SecureKeyStore())
    ..registerLazySingleton(
      () => OfflineVaultService(keyStore: sl<VaultKeyStore>()),
    )
    ..registerSingleton(SettingsStore(vault: sl<OfflineVaultService>()),
        dispose: (s) => s.dispose())
    ..registerLazySingleton<IdlePrivacyGuard>(
          () => IdlePrivacyGuard(),
          dispose: (g) => g.dispose(),
        );

  // In-memory workspace (ValueNotifier) — hydrated from the vault during
  // bootstrap before the first frame, then observed by feature UI.
  sl.registerSingleton(
    WorkspaceStore(const WorkspaceSnapshot(
      documents: [],
      signatures: [],
      activity: [],
      drives: [],
    )),
    dispose: (store) => store.dispose(),
  );
}
