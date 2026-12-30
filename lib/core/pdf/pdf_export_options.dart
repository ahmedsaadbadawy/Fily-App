/// Export Center option models (pure Dart, shared by the rasterizer, PDF
/// builder, export core, and feature UI).
enum PdfExportMode { standard, safeCopy, rasterized }

enum PdfExportQuality { standard, compact }

enum PdfExportPageScope { all, current, custom }

extension PdfExportModeX on PdfExportMode {
  /// Filename suffix matching web `ExportCenterModal`.
  String get filenameSuffix => switch (this) {
        PdfExportMode.standard => '_edited',
        PdfExportMode.safeCopy => '_safe',
        PdfExportMode.rasterized => '_raster_safe',
      };

  String get label => switch (this) {
        PdfExportMode.standard => 'standard',
        PdfExportMode.safeCopy => 'safe-copy',
        PdfExportMode.rasterized => 'rasterized',
      };
}

extension PdfExportQualityX on PdfExportQuality {
  /// JPEG quality used for rasterized pages / image previews.
  double get rasterJpegQuality =>
      this == PdfExportQuality.compact ? 0.62 : 0.86;
}

/// Parses the web `customRange` syntax (`"1-3, 5"`). Returns sorted unique
/// 1-based page numbers clamped to `1..totalPages`; empty when nothing valid.
List<int> parsePdfPageRange(String raw, int totalPages) {
  if (totalPages < 1) return const [];
  final picked = <int>{};
  for (final part in raw.split(',')) {
    final trimmed = part.trim();
    if (trimmed.isEmpty) continue;
    if (trimmed.contains('-')) {
      final bounds = trimmed.split('-');
      if (bounds.length < 2) continue;
      final a = int.tryParse(bounds.first.trim());
      final b = int.tryParse(bounds[1].trim());
      if (a == null || b == null) continue;
      final start = (a < b ? a : b).clamp(1, totalPages);
      final end = (a < b ? b : a).clamp(1, totalPages);
      if (start <= end) {
        for (var i = start; i <= end; i++) {
          picked.add(i);
        }
      }
    } else {
      final n = int.tryParse(trimmed);
      if (n != null && n >= 1 && n <= totalPages) picked.add(n);
    }
  }
  final list = picked.toList()..sort();
  return list;
}

/// Applies [scope] to [totalPages]/[currentPage] exactly like the web export
/// modal. `null` means all pages.
List<int>? resolvePdfPageSelection({
  required int totalPages,
  required int currentPage,
  required PdfExportPageScope scope,
  String customRange = '1',
}) {
  switch (scope) {
    case PdfExportPageScope.all:
      return null;
    case PdfExportPageScope.current:
      return [currentPage.clamp(1, totalPages < 1 ? 1 : totalPages)];
    case PdfExportPageScope.custom:
      final picked = parsePdfPageRange(customRange, totalPages);
      return picked.isEmpty ? null : picked;
  }
}

/// Immutable options for one PDF export.
class PdfExportOptions {
  const PdfExportOptions({
    this.mode = PdfExportMode.safeCopy,
    this.stripMetadata = true,
    this.watermarkText,
    this.watermarkOpacity = 0.35,
    this.pageNumbers,
    this.quality = PdfExportQuality.standard,
    this.jpegQuality,
  });

  final PdfExportMode mode;
  final bool stripMetadata;
  final String? watermarkText;
  final double watermarkOpacity;

  /// Selected 1-based pages. `null` or empty selects every page.
  final List<int>? pageNumbers;
  final PdfExportQuality quality;

  /// Overrides [quality]'s raster JPEG quality when provided.
  final double? jpegQuality;

  double get effectiveJpegQuality =>
      jpegQuality ?? quality.rasterJpegQuality;

  PdfExportOptions copyWith({
    PdfExportMode? mode,
    bool? stripMetadata,
    String? watermarkText,
    bool clearWatermark = false,
    double? watermarkOpacity,
    List<int>? pageNumbers,
    bool clearPageNumbers = false,
    PdfExportQuality? quality,
    double? jpegQuality,
  }) {
    return PdfExportOptions(
      mode: mode ?? this.mode,
      stripMetadata: stripMetadata ?? this.stripMetadata,
      watermarkText:
          clearWatermark ? null : (watermarkText ?? this.watermarkText),
      watermarkOpacity: watermarkOpacity ?? this.watermarkOpacity,
      pageNumbers:
          clearPageNumbers ? null : (pageNumbers ?? this.pageNumbers),
      quality: quality ?? this.quality,
      jpegQuality: jpegQuality ?? this.jpegQuality,
    );
  }
}
