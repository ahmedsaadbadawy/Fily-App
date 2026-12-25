import 'package:flutter/material.dart';

import '../../core/models/ppt_models.dart';

/// Resolved color palette for one presentation theme variant.
class SlidePalette {
  const SlidePalette({
    required this.background,
    required this.accent,
    required this.text,
    required this.muted,
  });

  final Color background;
  final Color accent;
  final Color text;
  final Color muted;
}

/// Four presentation themes matching the PPTX/PDF palette (indigo, slate,
/// crimson and emerald).
abstract final class SlideTheme {
  static const Map<SlideThemeVariant, SlidePalette> palettes = {
    SlideThemeVariant.indigo: SlidePalette(
      background: Color(0xFF1E1B4B),
      accent: Color(0xFF818CF8),
      text: Color(0xFFF8FAFC),
      muted: Color(0xFFCBD5E1),
    ),
    SlideThemeVariant.slate: SlidePalette(
      background: Color(0xFF0F172A),
      accent: Color(0xFF38BDF8),
      text: Color(0xFFF8FAFC),
      muted: Color(0xFFCBD5E1),
    ),
    SlideThemeVariant.crimson: SlidePalette(
      background: Color(0xFF450A0A),
      accent: Color(0xFFFB7185),
      text: Color(0xFFF8FAFC),
      muted: Color(0xFFFECDD3),
    ),
    SlideThemeVariant.emerald: SlidePalette(
      background: Color(0xFF064E3B),
      accent: Color(0xFF34D399),
      text: Color(0xFFF8FAFC),
      muted: Color(0xFFD1FAE5),
    ),
  };

  static const Map<SlideThemeVariant, String> accentHex = {
    SlideThemeVariant.indigo: '#818CF8',
    SlideThemeVariant.slate: '#38BDF8',
    SlideThemeVariant.crimson: '#FB7185',
    SlideThemeVariant.emerald: '#34D399',
  };

  static SlidePalette of(SlideThemeVariant? variant) =>
      palettes[variant] ?? palettes[SlideThemeVariant.indigo]!;

  static String hexOf(SlideThemeVariant? variant) =>
      accentHex[variant] ?? accentHex[SlideThemeVariant.indigo]!;
}
