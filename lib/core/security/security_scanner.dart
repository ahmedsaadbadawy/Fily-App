import 'dart:convert';

import 'package:crypto/crypto.dart' as sha;

import 'url_sanitizer.dart';

/// Pure-Dart port of `Fily-web/src/utils/securityScanner.ts`.
///
/// Platform-free: takes (fileName, sizeBytes, rawBytes) and returns a
/// [PdfPreScanResult]. Runs on file bytes before any PDF engine touches the
/// file; heavy for big files, so callers should run it via `compute()`.
abstract final class SecurityScanner {
  static const int maxFileSizeBytes = 50 * 1024 * 1024; // 50 MB hard cap
  static const int maxPdfObjects = 65000;

  /// Web `validateGeneralFileSize`.
  static void validateFileSize(int sizeBytes) {
    if (sizeBytes == 0) {
      throw const PdfScanException('Selected file is empty (0 bytes).');
    }
    if (sizeBytes > maxFileSizeBytes) {
      throw PdfScanException(
        'File exceeds the ${maxFileSizeBytes ~/ (1024 * 1024)} MB safety limit.',
      );
    }
  }

  /// Web `preScanPdfBytes` — validates & classifies the PDF before opening.
  ///
  /// Throws [PdfScanException] on: 0-byte file, >50 MB file, missing `%PDF-`
  /// header within the first 1024 bytes, or >65 000 `N N obj` markers.
  static PdfPreScanResult preScanPdf(
    List<int> bytes, {
    required String fileName,
  }) {
    validateFileSize(bytes.length);

    // Verify %PDF- magic header within the first 1024 bytes (latin1 decode,
    // not trusting the extension).
    final head =
        latin1.decode(bytes.sublist(0, bytes.length < 1024 ? bytes.length : 1024));
    if (!head.contains('%PDF-')) {
      throw const PdfScanException(
        'Invalid PDF header: this file does not begin with a valid %PDF- signature.',
      );
    }

    final sha256 = sha.sha256.convert(bytes).toString();
    final fullLatin1 = latin1.decode(bytes);

    final objectMatches =
        RegExp(r'\b\d+\s+\d+\s+obj\b').allMatches(fullLatin1).toList();
    final estimatedObjects = objectMatches.length;
    if (estimatedObjects > maxPdfObjects) {
      throw PdfScanException(
        'PDF object count ($estimatedObjects) exceeds the safe parsing ceiling.',
      );
    }

    final pageMatches = RegExp(r'\/Type\s*\/Page\b(?!s)')
        .allMatches(fullLatin1)
        .toList();
    final estimatedPages =
        pageMatches.isEmpty ? 1 : pageMatches.length; // Math.max(1, matches)

    final findings = <String>[];
    final removableItems = <String>[];
    var hasHigh = false;
    var hasMedium = false;

    for (final rule in activePdfTokens) {
      if (rule.regex.hasMatch(fullLatin1)) {
        findings.add(rule.finding);
        removableItems.add(rule.removable);
        if (rule.severity == 'high') {
          hasHigh = true;
        } else {
          hasMedium = true;
        }
      }
    }

    // Extract raw URI strings and classify safe vs unsafe links.
    final detectedUrls = <String>[];
    final blockedUrls = <String>[];
    final uriMatches = RegExp(r'\/URI\s*\(([^)]{1,500})\)')
        .allMatches(fullLatin1)
        .toList();
    for (final m in uriMatches) {
      final candidate = m.group(1)!.trim();
      if (candidate.isEmpty) continue;
      if (UrlSanitizer.isSafeExternalUrl(candidate)) {
        if (!detectedUrls.contains(candidate)) detectedUrls.add(candidate);
      } else {
        hasHigh = true;
        if (!blockedUrls.contains(candidate)) blockedUrls.add(candidate);
      }
    }

    if (blockedUrls.isNotEmpty) {
      final n = blockedUrls.length;
      findings.add(
        'Blocked $n unsafe non-HTTPS link${n == 1 ? '' : 's'} (e.g. javascript: or data:).',
      );
    }

    final isEncrypted = RegExp(r'\/Encrypt\b').hasMatch(fullLatin1);
    final hasDigitalSignature =
        RegExp(r'\/ByteRange\b').hasMatch(fullLatin1) ||
            RegExp(r'\/Sig\b').hasMatch(fullLatin1);

    if (isEncrypted) {
      findings.add('Document is password-protected or encrypted.');
    }
    if (hasDigitalSignature) {
      findings.add('Document contains an embedded digital signature record.');
    }
    if (findings.isEmpty) {
      findings.add('No embedded scripts, auto-actions, or risky payloads detected.');
    }

    return PdfPreScanResult(
      fileName: fileName,
      fileSizeBytes: bytes.length,
      sha256: sha256,
      riskLevel: hasHigh ? 'high' : (hasMedium ? 'medium' : 'low'),
      findings: findings,
      removableItems: removableItems,
      detectedUrls: detectedUrls,
      blockedUrls: blockedUrls,
      isEncrypted: isEncrypted,
      hasDigitalSignature: hasDigitalSignature,
      estimatedObjects: estimatedObjects,
      estimatedPages: estimatedPages,
    );
  }
}

/// Thrown by [SecurityScanner] for validation failures before/over the caps.
final class PdfScanException implements Exception {
  const PdfScanException(this.message);

  final String message;

  @override
  String toString() => 'PdfScanException: $message';
}

/// One active-PDF-token rule. The 11 rules below are ported verbatim
/// (token, regex, severity, finding, removable) from the web
/// `ACTIVE_PDF_TOKENS` array.
final class ActivePdfToken {
  const ActivePdfToken({
    required this.name,
    required this.regex,
    required this.severity,
    required this.finding,
    required this.removable,
  });

  /// e.g. `/JavaScript`
  final String name;
  final RegExp regex;
  /// 'high' or 'medium'
  final String severity;
  final String finding;
  final String removable;
}

/// The 11 active-content tokens (web `ACTIVE_PDF_TOKENS`, verbatim).
final List<ActivePdfToken> activePdfTokens = [
  ActivePdfToken(
    name: '/JavaScript',
    regex: RegExp(r'\/JavaScript\b'),
    severity: 'high',
    finding: 'Contains embedded JavaScript instructions.',
    removable: 'Embedded JavaScript',
  ),
  ActivePdfToken(
    name: '/JS',
    regex: RegExp(r'\/JS\b'),
    severity: 'high',
    finding: 'Contains a /JS script action dictionary.',
    removable: 'Script action (/JS)',
  ),
  ActivePdfToken(
    name: '/OpenAction',
    regex: RegExp(r'\/OpenAction\b'),
    severity: 'high',
    finding: 'Defines an automatic /OpenAction trigger when opened.',
    removable: 'Auto-open action (/OpenAction)',
  ),
  ActivePdfToken(
    name: '/AA',
    regex: RegExp(r'\/AA\b'),
    severity: 'high',
    finding: 'Defines Additional Actions (/AA) on page or document events.',
    removable: 'Event triggers (/AA)',
  ),
  ActivePdfToken(
    name: '/Launch',
    regex: RegExp(r'\/Launch\b'),
    severity: 'high',
    finding: 'Contains a /Launch action capable of invoking external commands.',
    removable: 'External launch action (/Launch)',
  ),
  ActivePdfToken(
    name: '/SubmitForm',
    regex: RegExp(r'\/SubmitForm\b'),
    severity: 'high',
    finding: 'Contains a form submission endpoint (/SubmitForm).',
    removable: 'Form submit action (/SubmitForm)',
  ),
  ActivePdfToken(
    name: '/RichMedia',
    regex: RegExp(r'\/RichMedia\b'),
    severity: 'high',
    finding: 'Embeds interactive /RichMedia binary payloads.',
    removable: 'RichMedia payload',
  ),
  ActivePdfToken(
    name: '/XFA',
    regex: RegExp(r'\/XFA\b'),
    severity: 'high',
    finding: 'Uses XML Forms Architecture (/XFA) dynamic scripts.',
    removable: 'XFA dynamic forms',
  ),
  ActivePdfToken(
    name: '/EmbeddedFile',
    regex: RegExp(r'\/EmbeddedFile\b'),
    severity: 'medium',
    finding: 'Contains hidden attached files (/EmbeddedFile).',
    removable: 'Embedded file attachments',
  ),
  ActivePdfToken(
    name: '/GoToR',
    regex: RegExp(r'\/GoToR\b'),
    severity: 'medium',
    finding: 'Contains remote file navigation links (/GoToR).',
    removable: 'Remote file jumps (/GoToR)',
  ),
  ActivePdfToken(
    name: '/URI',
    regex: RegExp(r'\/URI\b'),
    severity: 'medium',
    finding: 'Contains outbound web or protocol links (/URI).',
    removable: 'Active link annotations',
  ),
];

/// Web `PdfPreScanResult` — ported field-for-field.
final class PdfPreScanResult {
  const PdfPreScanResult({
    required this.fileName,
    required this.fileSizeBytes,
    required this.sha256,
    required this.riskLevel,
    required this.findings,
    required this.removableItems,
    required this.detectedUrls,
    required this.blockedUrls,
    required this.isEncrypted,
    required this.hasDigitalSignature,
    required this.estimatedObjects,
    required this.estimatedPages,
  });

  final String fileName;
  final int fileSizeBytes;
  final String sha256;

  /// 'low' | 'medium' | 'high'
  final String riskLevel;
  final List<String> findings;
  final List<String> removableItems;

  /// http/https links detected in the file (safe to open).
  final List<String> detectedUrls;

  /// Non-http(s) links found in the file (blocked; e.g. javascript:).
  final List<String> blockedUrls;

  final bool isEncrypted;
  final bool hasDigitalSignature;
  final int estimatedObjects;
  final int estimatedPages;

  bool get hasHighRisk => riskLevel == 'high';
  bool get hasMediumRisk => riskLevel == 'medium';
  bool get isLowRisk => riskLevel == 'low';
}
