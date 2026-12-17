import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/di/injection.dart';
import 'core/storage/idle_privacy_guard.dart';
import 'core/storage/offline_vault_service.dart';
import 'core/storage/settings_store.dart';
import 'core/theme/fily_theme.dart';
import 'core/utils/global_keys.dart';
import 'features/splash/idle_guard_scope.dart';
import 'features/splash/presentation/views/splash_view.dart';

/// Root widget (plan: `app.dart — MaterialApp: FilyTheme(light/dark),
/// locale dir, IdlePrivacyGuard`).
///
/// - Theme + locale + locale direction follow the persisted
///   [SettingsStore] (Hive `fily_settings`), applied at boot in `main.dart`
///   (`EasyLocalization.startLocale`) and updated live on toggle.
/// - Ephemeral Privacy mode wraps the whole navigation tree in
///   [IdleGuardScope] (15-min idle auto-clear + 2-min warning banner).
class FilyApp extends StatefulWidget {
  const FilyApp({super.key});

  @override
  State<FilyApp> createState() => _FilyAppState();
}

class _FilyAppState extends State<FilyApp> {
  late final SettingsStore _settings = sl<SettingsStore>();

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettings);
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettings);
    super.dispose();
  }

  void _onSettings() => setState(() {});

  /// Re-entering ephemeral mode (after a Settings → Storage toggle):
  /// the [IdleGuardScope] (re)starts the guard. `stop()` is called via
  /// [IdleGuardScope.deactivate] when the mode is switched away.
  @override
  Widget build(BuildContext context) {
    final s = _settings.value;
    final isArabic = s.lang == 'ar';
    final dark = s.theme == 'dark';

    Widget home = const SplashView();
    if (s.workspaceMode == FilyWorkspaceMode.ephemeral) {
      home = IdleGuardScope(
        guard: sl<IdlePrivacyGuard>(),
        child: home,
      );
    }

    return ScreenUtilInit(
      designSize: const Size(428, 993),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: Locale(isArabic ? 'ar' : 'en'),
        theme: FilyTheme.light(),
        darkTheme: FilyTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: home,
      ),
    );
  }
}
