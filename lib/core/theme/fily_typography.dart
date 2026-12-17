import 'package:flutter/material.dart';

/// Font family + role resolution for Fily.
///
/// Port of `Fily-web/src/index.css` `@theme` font tokens:
///  - display / headline / label : Red Hat Text (LTR) → Cairo (AR)
///  - title / body               : Radio Canada Big (LTR) → Cairo (AR)
///  - mono                       : JetBrains Mono (both locales)
///  - signature                  : Caveat (typed signatures)
///
/// On the web the `[dir="rtl"]` selector swaps the font stacks; here the
/// active locale drives the choice (ar → Cairo). Missing glyphs (e.g. Arabic
/// inside an English-locale document) fall back to other bundled fonts at the
/// engine level, so no per-glyph fallback list is needed.
abstract final class FilyFonts {
  static const String redHatText = 'RedHatText';
  static const String radioCanadaBig = 'RadioCanadaBig';
  static const String cairo = 'Cairo';
  static const String jetbrainsMono = 'JetBrainsMono';
  static const String caveat = 'Caveat';

  static bool _resolveArabic(BuildContext? context, bool? arabic) =>
      arabic ?? (context != null && Localizations.localeOf(context).languageCode == 'ar');

  static String display(BuildContext? context, {bool? arabic}) =>
      _resolveArabic(context, arabic) ? cairo : redHatText;

  static String headline(BuildContext? context, {bool? arabic}) =>
      _resolveArabic(context, arabic) ? cairo : redHatText;

  static String label(BuildContext? context, {bool? arabic}) =>
      _resolveArabic(context, arabic) ? cairo : redHatText;

  static String title(BuildContext? context, {bool? arabic}) =>
      _resolveArabic(context, arabic) ? cairo : radioCanadaBig;

  static String body(BuildContext? context, {bool? arabic}) =>
      _resolveArabic(context, arabic) ? cairo : radioCanadaBig;

  static const String mono = jetbrainsMono;
  static const String signature = caveat;
}

/// Role-based [TextStyle] factories (sizes/weights per Fily-web usage).
///
/// Pass a real [BuildContext] to resolve fonts for the active locale, or
/// pass `arabic:` explicitly (used by [FilyTheme], snapshots, and tests).
abstract final class FilyTypography {
  /// `font-variant-numeric: tabular-nums` — use for counters, page numbers,
  /// file sizes, cell values, hashes.
  static const List<FontFeature> tabularNumbers = [FontFeature.tabularFigures()];

  static TextStyle display(BuildContext? context,
          {double size = 34,
          FontWeight weight = FontWeight.w700,
          Color? color,
          bool? arabic}) =>
      TextStyle(
        fontFamily: FilyFonts.display(context, arabic: arabic),
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.15,
        letterSpacing: -0.2,
      );

  static TextStyle headline(BuildContext? context,
          {double size = 20,
          FontWeight weight = FontWeight.w700,
          Color? color,
          bool? arabic}) =>
      TextStyle(
        fontFamily: FilyFonts.headline(context, arabic: arabic),
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.25,
      );

  static TextStyle label(BuildContext? context,
          {double size = 13,
          FontWeight weight = FontWeight.w700,
          Color? color,
          bool? arabic,
          bool tabular = false}) =>
      TextStyle(
        fontFamily: FilyFonts.label(context, arabic: arabic),
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.3,
        fontFeatures: tabular ? tabularNumbers : null,
      );

  static TextStyle title(BuildContext? context,
          {double size = 16,
          FontWeight weight = FontWeight.w600,
          Color? color,
          bool? arabic,
          bool tabular = false}) =>
      TextStyle(
        fontFamily: FilyFonts.title(context, arabic: arabic),
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.3,
        fontFeatures: tabular ? tabularNumbers : null,
      );

  static TextStyle body(BuildContext? context,
          {double size = 14,
          FontWeight weight = FontWeight.w400,
          Color? color,
          bool? arabic,
          bool tabular = false}) =>
      TextStyle(
        fontFamily: FilyFonts.body(context, arabic: arabic),
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.45,
        fontFeatures: tabular ? tabularNumbers : null,
      );

  static TextStyle mono(
          {double size = 12,
          FontWeight weight = FontWeight.w500,
          Color? color,
          bool tabular = true}) =>
      TextStyle(
        fontFamily: FilyFonts.mono,
        fontSize: size,
        fontWeight: weight,
        color: color,
        fontFeatures:
            tabular ? const [FontFeature.tabularFigures()] : null,
      );

  static TextStyle signature({double size = 32, Color? color}) => TextStyle(
        fontFamily: FilyFonts.signature,
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
      );
}
