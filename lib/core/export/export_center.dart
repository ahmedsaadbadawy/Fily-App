import 'dart:typed_data';

import '../crypto/crypto_workspace.dart';
import '../doc/ooxml_builder.dart';
import '../doc/word_io.dart';
import '../excel/xlsx_io.dart';
import '../models/doc_format.dart';
import '../models/fily_document.dart';
import '../models/pdf_models.dart';
import '../security/url_sanitizer.dart';
import '../pdf/pdf_builder.dart';
import '../pdf/pdf_export_options.dart';

/// Fixed archive timestamp used by deterministic export builders.
final DateTime fixedExportTimestamp = DateTime.utc(2026, 1, 1);

/// Result of one core export operation.
class ExportedFile {
  const ExportedFile({
    required this.filename,
    required this.bytes,
    required this.sha256,
    required this.format,
  });

  final String filename;
  final Uint8List bytes;
  final String sha256;
  final String format;
}

/// Pending (unapplied) redaction count shown as an amber warning block in the
/// Export Center. Exports are still allowed with a warning, matching web.
int pendingRedactionCount(FilyDocument doc) =>
    doc.pdfData?.pendingRedactions ?? 0;

String exportBaseName(String docName) {
  final dot = docName.lastIndexOf('.');
  return UrlSanitizer.sanitizeFilename(
    dot > 0 ? docName.substring(0, dot) : docName,
    '',
  ).ifEmpty('fily_document');
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

/// Web `ExportCenterModal` PDF filename (`base + mode suffix + .pdf`).
String exportPdfFileName(String docName, PdfExportMode mode) {
  final base = exportBaseName(docName);
  return UrlSanitizer.sanitizeFilename(
    '$base${mode.filenameSuffix}.pdf',
    '.pdf',
  );
}

/// Default watermark value: `CONFIDENTIAL · YYYY-MM-DD` (localized prefix).
String defaultWatermarkText({
  bool arabic = false,
  DateTime? now,
}) {
  final date = (now ?? DateTime.now()).toIso8601String().split('T').first;
  return '${arabic ? 'سري للغاية' : 'CONFIDENTIAL'} · $date';
}

/// Resolves the export page scope against [pdf]. Returns `null` for all pages.
List<int>? resolveExportPageNumbers(
  PdfData pdf, {
  required PdfExportPageScope scope,
  String customRange = '1',
}) {
  return resolvePdfPageSelection(
    totalPages: pdf.totalPages,
    currentPage: pdf.currentPage,
    scope: scope,
    customRange: customRange,
  );
}

/// Builds a clean/exported PDF with SHA-256 of the exact emitted bytes.
Future<ExportedFile> buildPdfExport(
  FilyDocument doc,
  PdfExportOptions options,
) async {
  final pdf = doc.pdfData;
  if (pdf == null) {
    throw StateError('Document has no PDF payload.');
  }
  final bytes = await PdfBuilder.buildExportBytes(
    pdf,
    docName: doc.name,
    options: options,
  );
  return ExportedFile(
    filename: exportPdfFileName(doc.name, options.mode),
    bytes: bytes,
    sha256: CryptoWorkspace.computeSha256Hex(bytes),
    format: 'pdf',
  );
}

/// Export Center for non-PDF documents (native format re-export).
ExportedFile buildNativeDocumentExport(FilyDocument doc) {
  final base = exportBaseName(doc.name);
  switch (doc.format) {
    case DocFormat.pdf:
      throw StateError('Use buildPdfExport for PDF documents.');
    case DocFormat.word:
      final data = doc.wordData;
      if (data == null) throw StateError('Document has no Word payload.');
      final bytes = WordIo.exportBytes(
        data,
        'docx',
        timestamp: fixedExportTimestamp,
      );
      return ExportedFile(
        filename: '$base.docx',
        bytes: bytes,
        sha256: CryptoWorkspace.computeSha256Hex(bytes),
        format: 'docx',
      );
    case DocFormat.excel:
      final data = doc.excelData;
      if (data == null) throw StateError('Document has no Excel payload.');
      final bytes = XlsxIo.export(data, timestamp: fixedExportTimestamp);
      return ExportedFile(
        filename: '$base.xlsx',
        bytes: bytes,
        sha256: CryptoWorkspace.computeSha256Hex(bytes),
        format: 'xlsx',
      );
    case DocFormat.ppt:
      final data = doc.pptData;
      if (data == null) throw StateError('Document has no PPT payload.');
      final bytes = buildPptxBinary(
        PptxBuildInput(title: base, slides: data.slides),
        timestamp: fixedExportTimestamp,
      );
      return ExportedFile(
        filename: '$base.pptx',
        bytes: bytes,
        sha256: CryptoWorkspace.computeSha256Hex(bytes),
        format: 'pptx',
      );
  }
}

/// Builds the Export Center output for any supported document format.
Future<ExportedFile> buildDocumentExport(
  FilyDocument doc, {
  PdfExportOptions pdfOptions = const PdfExportOptions(),
}) {
  if (doc.format == DocFormat.pdf) return buildPdfExport(doc, pdfOptions);
  return Future.value(buildNativeDocumentExport(doc));
}
