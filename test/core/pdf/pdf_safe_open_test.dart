import 'dart:convert';

import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/pdf/pdf_safe_open.dart';
import 'package:fily/core/security/security_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PdfSafeOpen', () {
    test('safeCopy strips active tokens while preserving length', () {
      final raw = latin1.encode(
        '%PDF-1.4\n1 0 obj\n<< /OpenAction << /JS (alert(1)) /JavaScript true >> /Type /Page >>\nendobj\n%%EOF\n',
      );
      final scan = SecurityScanner.preScanPdf(raw, fileName: 'risky.pdf');
      final res = PdfSafeOpen.process(
        raw,
        scan: scan,
        openMode: PdfOpenMode.safeCopy,
      );
      final out = latin1.decode(res.bytes);
      expect(res.removedTokens, containsAll(['/JavaScript', '/JS', '/OpenAction']));
      expect(out, isNot(contains('/JavaScript')));
      expect(out, isNot(contains('/OpenAction')));
      expect(res.bytes.length, raw.length);
      expect(res.securityReport.riskLevel, RiskLevel.low);
    });

    test('encrypted PDF without password throws PdfPasswordRequiredException',
        () {
      final raw = latin1.encode(
        '%PDF-1.4\n1 0 obj\n<< /Type /Page /Encrypt 3 0 R >>\nendobj\n%%EOF\n',
      );
      final scan = SecurityScanner.preScanPdf(raw, fileName: 'secret.pdf');
      expect(
        () => PdfSafeOpen.process(
          raw,
          scan: scan,
          openMode: PdfOpenMode.safeCopy,
        ),
        throwsA(isA<PdfPasswordRequiredException>()),
      );
    });

    test('asIs leaves bytes unchanged', () {
      final raw = latin1.encode(
        '%PDF-1.4\n1 0 obj\n<< /Type /Page /JS (1) >>\nendobj\n%%EOF\n',
      );
      final scan = SecurityScanner.preScanPdf(raw, fileName: 'keep.pdf');
      final res = PdfSafeOpen.process(
        raw,
        scan: scan,
        openMode: PdfOpenMode.asIs,
      );
      expect(res.bytes, raw);
      expect(res.removedTokens, isEmpty);
    });
  });
}
