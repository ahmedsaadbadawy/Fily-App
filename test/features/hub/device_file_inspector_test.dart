import 'dart:convert';

import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:fily/features/hub/device_file_inspector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<int> benignPdfBytes() => latin1.encode(
        '%PDF-1.4\n1 0 obj\n<< /Type /Catalog >>\nendobj\n'
        '2 0 obj\n<< /Type /Page >>\nendobj\n%%EOF\n',
      );

  List<int> encryptedPdfBytes() => latin1.encode(
        '%PDF-1.4\n1 0 obj\n<< /Type /Page /Encrypt 3 0 R >>\nendobj\n%%EOF\n',
      );

  group('DeviceFileInspection', () {
    test('returns PdfPendingInspection when autoScanBeforeOpen is true',
        () async {
      final result = await DeviceFileInspection.inspect(
        DeviceFileBytes(name: 'contract.pdf', bytes: benignPdfBytes()),
        autoScanBeforeOpen: true,
      );
      expect(result, isA<PdfPendingInspection>());
      final pending = result as PdfPendingInspection;
      expect(pending.fileName, 'contract.pdf');
      expect(pending.passwordPromptOnly, isFalse);
      expect(pending.scan.riskLevel, 'low');
    });

    test('opens benign PDF directly when autoScanBeforeOpen is false',
        () async {
      final result = await DeviceFileInspection.inspect(
        DeviceFileBytes(name: 'clean.pdf', bytes: benignPdfBytes()),
        autoScanBeforeOpen: false,
      );
      expect(result, isA<ReadyInspection>());
      final ready = result as ReadyInspection;
      expect(ready.doc.format, DocFormat.pdf);
      expect(ready.doc.name, 'clean.pdf');
    });

    test('prompts for password when encrypted PDF and autoScan is off',
        () async {
      final result = await DeviceFileInspection.inspect(
        DeviceFileBytes(name: 'locked.pdf', bytes: encryptedPdfBytes()),
        autoScanBeforeOpen: false,
      );
      expect(result, isA<PdfPendingInspection>());
      final pending = result as PdfPendingInspection;
      expect(pending.passwordPromptOnly, isTrue);
      expect(pending.scan.isEncrypted, isTrue);
    });

    test('imports JSON safely and strips __proto__ keys', () async {
      final raw = utf8.encode(
        '{"ok":true,"__proto__":{"polluted":true}}',
      );
      final result = await DeviceFileInspection.inspect(
        DeviceFileBytes(name: 'sample.json', bytes: raw),
        autoScanBeforeOpen: true,
      );
      expect(result, isA<ReadyInspection>());
      final doc = (result as ReadyInspection).doc;
      expect(doc.format, DocFormat.word);
      expect(doc.wordData!.sourceFormat, WordSourceFormat.json);
      expect(doc.wordData!.sections.first.body, isNot(contains('__proto__')));
    });

    test('defers zip and office/image formats in Phase 1', () async {
      final zip = await DeviceFileInspection.inspect(
        const DeviceFileBytes(name: 'archive.zip', bytes: [1, 2, 3, 4]),
        autoScanBeforeOpen: true,
      );
      expect(zip, isA<ZipArchiveInspection>());

      final docx = await DeviceFileInspection.inspect(
        const DeviceFileBytes(name: 'memo.docx', bytes: [1, 2, 3, 4]),
        autoScanBeforeOpen: true,
      );
      expect(docx, isA<DeferredInspection>());
      expect((docx as DeferredInspection).ext, 'docx');
    });
  });
}
