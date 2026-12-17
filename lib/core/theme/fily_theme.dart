import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'fily_colors.dart';
import 'fily_typography.dart';

/// ThemeData for Fily — light & dark palettes ported verbatim from
/// `Fily-web/src/index.css` (`--color-light-*` / `--color-dark-*` tokens).
abstract final class FilyTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    const light = <String, Color>{
      'primary': Color(0xFF1E293B),
      'onPrimary': Color(0xFFFFFFFF),
      'primaryContainer': Color(0xFFF1F5F9),
      'onPrimaryContainer': Color(0xFF0F172A),
      'surface': Color(0xFFFFFFFF),
      'onSurface': Color(0xFF0F172A),
      'surfaceContainerLow': Color(0xFFF8FAFC),
      'surfaceContainer': Color(0xFFF1F5F9),
      'surfaceContainerHigh': Color(0xFFE2E8F0),
      'onSurfaceVariant': Color(0xFF475569),
      'outline': Color(0xFFCBD5E1),
      'outlineVariant': Color(0xFFE2E8F0),
    };
    const dark = <String, Color>{
      'primary': Color(0xFFE2E8F0),
      'onPrimary': Color(0xFF0F172A),
      'primaryContainer': Color(0xFF334155),
      'onPrimaryContainer': Color(0xFFF8FAFC),
      'surface': Color(0xFF0B0F17),
      'onSurface': Color(0xFFF8FAFC),
      'surfaceContainerLow': Color(0xFF111827),
      'surfaceContainer': Color(0xFF1E293B),
      'surfaceContainerHigh': Color(0xFF334155),
      'onSurfaceVariant': Color(0xFF94A3B8),
      'outline': Color(0xFF475569),
      'outlineVariant': Color(0xFF334155),
    };
    final token = isLight ? light : dark;
    Color t(String key) => token[key]!;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: t('primary'),
      onPrimary: t('onPrimary'),
      primaryContainer: t('primaryContainer'),
      onPrimaryContainer: t('onPrimaryContainer'),
      secondary: FilyColors.accent,
      onSecondary: FilyColors.pureWhite,
      secondaryContainer: FilyColors.accentSubtle,
      onSecondaryContainer: const Color(0xFF1D4ED8),
      error: FilyColors.error,
      onError: FilyColors.pureWhite,
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: const Color(0xFF7F1D1D),
      surface: t('surface'),
      onSurface: t('onSurface'),
      surfaceContainerLowest: t('surface'),
      surfaceContainerLow: t('surfaceContainerLow'),
      surfaceContainer: t('surfaceContainer'),
      surfaceContainerHigh: t('surfaceContainerHigh'),
      surfaceContainerHighest: t('surfaceContainerHigh'),
      onSurfaceVariant: t('onSurfaceVariant'),
      outline: t('outline'),
      outlineVariant: t('outlineVariant'),
      inverseSurface: t('primaryContainer'),
      onInverseSurface: t('onPrimary'),
      inversePrimary: FilyColors.warning,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: t('surfaceContainerLow'),
      textTheme: _textTheme(t('onSurface'), t('onSurfaceVariant')),
      dividerColor: t('outlineVariant'),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: t('surface'),
        foregroundColor: t('onSurface'),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: FilyTypography.headline(
          null,
          size: 17,
          color: t('onSurface'),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: t('surface'),
        selectedItemColor: t('onSurface'),
        unselectedItemColor: t('onSurfaceVariant'),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: FilyTypography.label(
          null,
          size: 11,
          weight: FontWeight.w700,
          color: t('onSurface'),
        ),
        unselectedLabelStyle: FilyTypography.label(
          null,
          size: 11,
          color: t('onSurfaceVariant'),
        ),
      ),
      cardTheme: CardThemeData(
        color: t('surface'),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: t('outlineVariant')),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: t('surface'),
        filled: true,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: t('outline')),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: t('outline')),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FilyColors.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FilyColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FilyColors.error, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t('surfaceContainer'),
        selectedColor: FilyColors.accentSubtle,
        labelStyle: FilyTypography.label(null, weight: FontWeight.w600),
        side: BorderSide(color: t('outlineVariant')),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t('surface'),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: t('outlineVariant')),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isLight ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        contentTextStyle:
            TextStyle(color: isLight ? FilyColors.pureWhite : const Color(0xFF0F172A)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: t('onSurfaceVariant'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme:
          DividerThemeData(color: t('outlineVariant'), thickness: 1),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: FilyColors.accent),
    );
  }

  static TextTheme _textTheme(Color onSurface, Color onSurfaceVariant) {
    // ThemeData is built once per theme (no widget context yet); runtime
    // widgets re-resolve per-locale fonts via their real BuildContext.
    return TextTheme(
      displayLarge:
          FilyTypography.display(null, size: 36.sp, color: onSurface),
      displayMedium:
          FilyTypography.display(null, size: 30.sp, color: onSurface),
      displaySmall:
          FilyTypography.display(null, size: 26.sp, color: onSurface),
      headlineMedium:
          FilyTypography.headline(null, size: 22.sp, color: onSurface),
      headlineSmall:
          FilyTypography.headline(null, size: 19.sp, color: onSurface),
      titleLarge: FilyTypography.title(null, size: 17.sp, color: onSurface),
      titleMedium: FilyTypography.title(null, size: 15.sp, color: onSurface),
      titleSmall: FilyTypography.title(
        null,
        size: 13.sp,
        color: onSurface,
        weight: FontWeight.w600,
      ),
      bodyLarge: FilyTypography.body(null, size: 15.sp, color: onSurface),
      bodyMedium: FilyTypography.body(null, size: 14.sp, color: onSurface),
      bodySmall: FilyTypography.body(null, size: 12.sp, color: onSurfaceVariant),
      labelLarge: FilyTypography.label(null, size: 14.sp, color: onSurface),
      labelMedium: FilyTypography.label(null, size: 12.sp, color: onSurface),
      labelSmall:
          FilyTypography.label(null, size: 11.sp, color: onSurfaceVariant),
    );
  }
}
