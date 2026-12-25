import '../../core/models/doc_format.dart';
import '../../core/models/drive_source.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/pdf_models.dart';
import '../../core/security/security_scanner.dart';

/// Builds the **minimal** [PdfData] shell the hub needs before the Phase 2
/// PDF engine (`pdfEngine.ts` port) lands.
///
/// Page count comes from the pre-scan; the first page carries a fixed
/// "imported shell" section so stub screens have content to show. Real
/// per-page text/annotations are filled in by the Phase 2 engine.
abstract final class PdfShellBuilder {
  static const String shellHeading = 'SECTION 1. IMPORTED PDF SHELL';
  static const String shellBody =
      'Document imported into Fily. Full page rendering arrives with the '
      'Fily PDF engine (Phase 2).';

  /// Web `pdfData` after `parsePdfWithSafetyPipeline` — condensed per the
  /// locked Phase 1 scope (plan §Phase 1 import decision).
  static PdfData build(PdfPreScanResult scan, PdfOpenMode openMode) =>
      PdfData(
        totalPages: scan.estimatedPages,
        currentPage: 1,
        signed: false,
        needsCounterSign: false,
        pages: [
          PdfPageContent(
            pageNumber: 1,
            headerLeft: headerOf(scan.fileName),
            headerRight: 'DOC-2026',
            sections: const [
              PdfPageSection(heading: shellHeading, body: shellBody),
            ],
          ),
        ],
      );

  /// Creates the import-ready [FilyDocument] for a scanned PDF (web
  /// `onCreateDocument` after the safety modal / auto open). Size label
  /// comes from the pre-scan byte count via [formatFileSize].
  static FilyDocument document({
    required PdfPreScanResult scan,
    required PdfOpenMode openMode,
  }) {
    final ms = DateTime.now().millisecondsSinceEpoch;
    return FilyDocument(
      id: 'doc-$ms${_rand4(ms)}',
      name: scan.fileName,
      format: DocFormat.pdf,
      sizeLabel: formatFileSize(scan.fileSizeBytes),
      editedLabel: 'Just now',
      metaExtra: '${scan.estimatedPages} '
          '${scan.estimatedPages == 1 ? 'page' : 'pages'}',
      drive: DriveSource.local,
      sha256: scan.sha256,
      pdfData: build(scan, openMode),
    );
  }

  /// Web `headerLeft`: file name minus `.pdf`, uppercased.
  static String headerOf(String fileName) {
    final base =
        fileName.toLowerCase().endsWith('.pdf') && fileName.length > 4
            ? fileName.substring(0, fileName.length - 4)
            : fileName;
    return base.toUpperCase();
  }

  /// Web `formatFileSize` (shared with the text importer).
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).round()} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }

  static String _rand4(int seed) {
    const alphabet = '0123456789abcdefghijklmnopqrstuvwxyz';
    final buf = StringBuffer();
    var n = seed % 46656; // 36^3
    while (buf.length < 4) {
      buf.write(alphabet[n % 36]);
      n = n == 0 ? (seed ^ n) ~/ 7 % 46656 : n ~/ 36;
    }
    return buf.toString();
  }
}
