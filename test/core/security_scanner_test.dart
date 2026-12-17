import 'dart:convert';

import 'package:crypto/crypto.dart' as sha;
import 'package:fily/core/security/security_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

/// latin1 so ASCII PDF text maps 1:1 to bytes.
List<int> pdf(String body) => latin1.encode(body);

void main() {
  group('validateFileSize', () {
    test('rejects 0-byte file', () {
      expect(
        () => SecurityScanner.validateFileSize(0),
        throwsA(isA<PdfScanException>().having(
          (e) => e.message,
          'message',
          'Selected file is empty (0 bytes).',
        )),
      );
    });

    test('rejects file above the 50 MB cap', () {
      SecurityScanner.validateFileSize(SecurityScanner.maxFileSizeBytes);
      expect(
        () =>
            SecurityScanner.validateFileSize(SecurityScanner.maxFileSizeBytes + 1),
        throwsA(isA<PdfScanException>().having(
          (e) => e.message,
          'message',
          'File exceeds the 50 MB safety limit.',
        )),
      );
    });
  });

  group('preScanPdf — validation guards', () {
    test('rejects a file without a %PDF- header', () {
      expect(
        () => SecurityScanner.preScanPdf(pdf('GARBAGE this is not a pdf'),
            fileName: 'x.pdf'),
        throwsA(isA<PdfScanException>().having(
          (e) => e.message,
          'message',
          contains('does not begin with a valid %PDF- signature'),
        )),
      );
    });

    test('rejects a PDF over the object-count ceiling', () {
      final sb = StringBuffer('%PDF-1.4\n');
      for (var i = 1; i <= SecurityScanner.maxPdfObjects + 1; i++) {
        sb.write('$i 0 obj\nendobj\n');
      }
      expect(
        () => SecurityScanner.preScanPdf(pdf(sb.toString()), fileName: 'big.pdf'),
        throwsA(isA<PdfScanException>().having(
          (e) => e.message,
          'message',
          contains('exceeds the safe parsing ceiling'),
        )),
      );
    });
  });

  group('preScanPdf — clean PDF', () {
    test('reports low risk and a no-findings default line', () {
      final bytes = pdf(
        '%PDF-1.4\n'
        '5 0 obj\n<< /Type /Catalog >>\nendobj\n'
        'trailer\n<< /Size 6 /Root 5 0 R >>\nstartxref\n15\n%%EOF',
      );
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'clean.pdf');

      expect(r.riskLevel, 'low');
      expect(r.isLowRisk, isTrue);
      expect(r.findings, [
        'No embedded scripts, auto-actions, or risky payloads detected.',
      ]);
      expect(r.removableItems, isEmpty);
      expect(r.detectedUrls, isEmpty);
      expect(r.blockedUrls, isEmpty);
      expect(r.isEncrypted, isFalse);
      expect(r.hasDigitalSignature, isFalse);
      expect(r.estimatedObjects, 1);
      expect(r.estimatedPages, 1);
      expect(r.sha256, sha.sha256.convert(bytes).toString());
      expect(r.fileName, 'clean.pdf');
      expect(r.fileSizeBytes, bytes.length);
    });
  });

  group('preScanPdf — active-content tokens', () {
    test('flags /JavaScript as high risk', () {
      final bytes = pdf('%PDF-1.4\n1 0 obj\n<< /JavaScript (run) >>\nendobj');
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'js.pdf');
      expect(r.riskLevel, 'high');
      expect(r.hasHighRisk, isTrue);
      expect(r.findings, contains('Contains embedded JavaScript instructions.'));
      expect(r.removableItems, contains('Embedded JavaScript'));
    });

    test('flags /SubmitForm as high risk', () {
      final bytes = pdf('%PDF-1.4\n1 0 obj\n<< /SubmitForm (http://x) >>\nendobj');
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'form.pdf');
      expect(r.riskLevel, 'high');
      expect(r.findings,
          contains('Contains a form submission endpoint (/SubmitForm).'));
    });

    test('flags /EmbeddedFile as medium risk', () {
      final bytes =
          pdf('%PDF-1.4\n1 0 obj\n<< /EmbeddedFile 2 0 R >>\nendobj');
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'emb.pdf');
      expect(r.riskLevel, 'medium');
      expect(r.hasMediumRisk, isTrue);
      expect(r.findings,
          contains('Contains hidden attached files (/EmbeddedFile).'));
    });
  });

  group('preScanPdf — link classification', () {
    test('safe https link is detected, not blocked', () {
      final bytes =
          pdf('%PDF-1.4\n1 0 obj\n<< /URI (https://example.com/docs) >>\nendobj');
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'link.pdf');
      expect(r.detectedUrls, contains('https://example.com/docs'));
      expect(r.blockedUrls, isEmpty);
    });

    test('javascript: link is blocked and escalates to high', () {
      final bytes =
          pdf('%PDF-1.4\n1 0 obj\n<< /URI (javascript:x) >>\nendobj');
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'jslink.pdf');
      expect(r.blockedUrls, contains('javascript:x'));
      expect(r.detectedUrls, isEmpty);
      expect(r.riskLevel, 'high');
      expect(
        r.findings,
        contains(
            'Blocked 1 unsafe non-HTTPS link (e.g. javascript: or data:).'),
      );
    });

    test('two blocked links pluralize the finding', () {
      final bytes = pdf(
        '%PDF-1.4\n'
        '1 0 obj\n<< /URI (javascript:a) >>\n'
        '2 0 obj\n<< /URI (data:text/html,hi) >>\nendobj',
      );
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'multi.pdf');
      expect(r.blockedUrls, hasLength(2));
      expect(
        r.findings,
        contains('Blocked 2 unsafe non-HTTPS links (e.g. javascript: or data:).'),
      );
    });
  });

  group('preScanPdf — encryption & signatures', () {
    test('flags /Encrypt as encrypted (but not a risk token)', () {
      final bytes = pdf(
        '%PDF-1.4\n1 0 obj\n<< >>\nendobj\ntrailer\n<< /Encrypt 10 0 R >>\n%%EOF',
      );
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'enc.pdf');
      expect(r.isEncrypted, isTrue);
      expect(r.findings,
          contains('Document is password-protected or encrypted.'));
      expect(r.riskLevel, 'low'); // encryption itself is not a risk token
    });

    test('flags /ByteRange as a digital signature', () {
      final bytes = pdf(
        '%PDF-1.4\n1 0 obj\n<< /ByteRange [0 0] >>\nendobj\n',
      );
      final r = SecurityScanner.preScanPdf(bytes, fileName: 'sig.pdf');
      expect(r.hasDigitalSignature, isTrue);
      expect(
        r.findings,
        contains('Document contains an embedded digital signature record.'),
      );
    });
  });
}
