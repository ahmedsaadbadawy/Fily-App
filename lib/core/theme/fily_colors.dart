import 'package:flutter/material.dart';

/// Exact Fily design tokens ported verbatim from
/// `Fily-web/src/index.css` (`@theme` block). Do NOT "modernize" these values.
abstract final class FilyColors {
  // --- Document format & semantic colors ---
  static const Color docPdf = Color(0xFFD32F2F);
  static const Color docPdfContainer = Color(0xFFFFEBEE);
  static const Color docWord = Color(0xFF1E58A4);
  static const Color docWordContainer = Color(0xFFE8F0FE);
  static const Color docExcel = Color(0xFF0E7A3E);
  static const Color docExcelContainer = Color(0xFFE6F4EA);
  static const Color docPpt = Color(0xFFD13438);
  static const Color docPptContainer = Color(0xFFFCE8E6);
  static const Color accent = Color(0xFF2563EB);
  static const Color accentSubtle = Color(0xFFEFF6FF);
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFDC2626);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color slate950 = Color(0xFF0F172A);

  // --- Annotation highlight palette (web: amber / emerald / blue / red) ---
  static const Color highlightAmber = Color(0xFFF59E0B);
  static const Color highlightEmerald = Color(0xFF10B981);
  static const Color highlightBlue = Color(0xFF3B82F6);
  static const Color highlightRed = Color(0xFFEF4444);

  static Color highlightFor(String color) => switch (color) {
        'emerald' => highlightEmerald,
        'blue' => highlightBlue,
        'red' => highlightRed,
        _ => highlightAmber, // 'amber' is the default
      };

  /// Format→color map used by hub rows and file glyphs.
  static const Map<String, (Color, Color)> docFormatColors = {
    'pdf': (docPdf, docPdfContainer),
    'word': (docWord, docWordContainer),
    'excel': (docExcel, docExcelContainer),
    'ppt': (docPpt, docPptContainer),
  };
}
