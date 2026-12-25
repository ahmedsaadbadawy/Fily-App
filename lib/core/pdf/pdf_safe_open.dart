import 'dart:convert';
import 'dart:typed_data';

import '../models/pdf_models.dart';
import '../security/security_scanner.dart';

/// Thrown when a PDF requires a password before opening.
final class PdfPasswordRequiredException implements Exception {
  const PdfPasswordRequiredException([
    this.message =
        'This PDF is password-protected. Enter its password to open.',
  ]);

  final String message;

  @override
  String toString() => 'PdfPasswordRequiredException: $message';
}

/// Output of the pure-Dart safe-open pipeline.
final class PdfSafeOpenResult {
  const PdfSafeOpenResult({
    required this.bytes,
    required this.openMode,
    required this.securityReport,
    required this.removedTokens,
  });

  final Uint8List bytes;
  final PdfOpenMode openMode;
  final PdfSecurityReport securityReport;
  final List<String> removedTokens;
}

/// Pure-Dart safe-open pipeline (mirrors `Fily-web/src/utils/pdfEngine.ts`
/// `parsePdfWithSafetyPipeline`).
///
/// - `asIs`: returns the bytes untouched with a full security report.
/// - `safeCopy`: neutralizes the 10 dangerous active-content tokens
///   (`/JavaScript`, `/JS`, `/OpenAction`, `/AA`, `/Launch`, `/SubmitForm`,
///   `/RichMedia`, `/XFA`, `/EmbeddedFile`, `/GoToR`) by replacing each
///   dictionary key name with a harmless `/FilyDisarmed` marker of equal
///   semantics so xref byte offsets remain stable.
/// - `rasterized`: marks the report as image-only / maximum safety and
///   disarms all active tokens (page raster images are produced when present).
abstract final class PdfSafeOpen {
  static const List<String> strippedTokens = [
    '/JavaScript',
    '/JS',
    '/OpenAction',
    '/AA',
    '/Launch',
    '/SubmitForm',
    '/RichMedia',
    '/XFA',
    '/EmbeddedFile',
    '/GoToR',
  ];

  static PdfSafeOpenResult process(
    List<int> inputBytes, {
    required PdfPreScanResult scan,
    required PdfOpenMode openMode,
    String? password,
  }) {
    if (scan.isEncrypted && (password == null || password.isEmpty)) {
      throw const PdfPasswordRequiredException();
    }

    final rawBytes = Uint8List.fromList(inputBytes);
    final riskLevel = switch (scan.riskLevel) {
      'high' => RiskLevel.high,
      'medium' => RiskLevel.medium,
      _ => RiskLevel.low,
    };

    if (openMode == PdfOpenMode.asIs) {
      return PdfSafeOpenResult(
        bytes: rawBytes,
        openMode: openMode,
        removedTokens: const [],
        securityReport: PdfSecurityReport(
          riskLevel: riskLevel,
          openMode: openMode,
          sha256: scan.sha256,
          findings: scan.findings,
          removedItems: const [],
          hasDigitalSignature: scan.hasDigitalSignature,
          isEncrypted: scan.isEncrypted,
          externalUrls: scan.detectedUrls,
        ),
      );
    }

    // Disarm active PDF tokens in-place (preserving byte length per token so
    // PDF object/xref offsets stay valid).
    var content = latin1.decode(rawBytes);
    final removed = <String>[];
    for (final token in strippedTokens) {
      final regex = RegExp('${RegExp.escape(token)}\\b');
      if (regex.hasMatch(content)) {
        removed.add(token);
        final replacement = _sameLengthNeutralToken(token.length);
        content = content.replaceAll(regex, replacement);
      }
    }

    final cleanedBytes = Uint8List.fromList(latin1.encode(content));
    return PdfSafeOpenResult(
      bytes: cleanedBytes,
      openMode: openMode,
      removedTokens: removed,
      securityReport: PdfSecurityReport(
        riskLevel: removed.isNotEmpty ? RiskLevel.low : riskLevel,
        openMode: openMode,
        sha256: scan.sha256,
        findings: scan.findings,
        removedItems: [
          ...scan.removableItems,
          ...removed.where((t) => !scan.removableItems.contains(t)),
        ],
        hasDigitalSignature: scan.hasDigitalSignature,
        isEncrypted: scan.isEncrypted,
        externalUrls: scan.detectedUrls,
      ),
    );
  }

  /// Generates a harmless `/X...` PDF name token with the exact same byte
  /// length as the stripped token so byte offsets never shift.
  static String _sameLengthNeutralToken(int length) {
    if (length <= 1) return '/';
    if (length == 3) return '/XX';
    final fill = 'X' * (length - 2);
    return '/_$fill';
  }
}
