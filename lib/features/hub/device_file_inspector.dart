import 'dart:convert';

import 'package:crypto/crypto.dart' as sha;

import '../../core/crypto/crypto_workspace.dart';
import '../../core/doc/text_document_parser.dart';
import '../../core/models/doc_format.dart';
import '../../core/models/drive_source.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/pdf_models.dart';
import '../../core/models/word_models.dart';
import '../../core/security/security_scanner.dart';
import '../../core/security/url_sanitizer.dart';
import 'pdf_shell_builder.dart';

/// One picked device file (web `File` → `PlatformFile` with `withData`).
final class DeviceFileBytes {
  const DeviceFileBytes({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;

  int get sizeBytes => bytes.length;

  String get extension => _extOf(name);

  static String _extOf(String name) {
    final lower = name.toLowerCase();
    final dot = lower.lastIndexOf('.');
    return dot >= 0 && dot < lower.length - 1
        ? lower.substring(dot + 1)
        : '';
  }
}

/// Result of inspecting one device file (web `IncomingFileCheck` + the
/// Phase 1 deferral decision, plan §1.1).
sealed class IncomingFileInspection {
  const IncomingFileInspection();
}

/// The PDF needs the safety modal (web `pdf-pending`).
final class PdfPendingInspection extends IncomingFileInspection {
  const PdfPendingInspection({
    required this.fileName,
    required this.scan,
    this.passwordPromptOnly = false,
  });

  final String fileName;
  final PdfPreScanResult scan;

  /// Web `passwordPromptOnly`: auto-scan is OFF but the engine could not
  /// open the file without a password — the scan was run to explain why.
  final bool passwordPromptOnly;
}

/// The document is import-ready as-is (web `ready`).
final class ReadyInspection extends IncomingFileInspection {
  const ReadyInspection({required this.doc});

  final FilyDocument doc;
}

/// A `.zip` archive (web `zip-archive`). Phase 1 has no ZIP engine
/// (`archive` lands in a later phase) — the hub shows the deferred notice.
final class ZipArchiveInspection extends IncomingFileInspection {
  const ZipArchiveInspection({required this.fileName});

  final String fileName;
}

/// A format whose package is scheduled for a later phase (plan §1.1):
/// `.xlsx / .xls / .csv / .docx / .html / .htm / images`. No doc created.
final class DeferredInspection extends IncomingFileInspection {
  const DeferredInspection({required this.fileName, required this.ext});

  final String fileName;
  final String ext;
}

/// Pure, isolate-safe inspection (web `inspectAndParseDeviceFile`) with the
/// Phase 1 scope: PDF → scan/pending, text/markdown/json → Word doc,
/// everything else → deferred/zip. Runs via `compute()`.
final class DeviceFileInspection {
  static Future<IncomingFileInspection> inspect(
    DeviceFileBytes file, {
    required bool autoScanBeforeOpen,
  }) async {
    SecurityScanner.validateFileSize(file.sizeBytes);
    final ext = file.extension;
    final safeName = UrlSanitizer.sanitizeFilename(file.name);
    final sizeLabel = PdfShellBuilder.formatFileSize(file.sizeBytes);

    switch (ext) {
      case 'zip':
        return ZipArchiveInspection(fileName: safeName);
      case 'pdf':
        final scan = SecurityScanner.preScanPdf(file.bytes, fileName: safeName);
        if (autoScanBeforeOpen) {
          return PdfPendingInspection(fileName: safeName, scan: scan);
        }
        // Auto-scan OFF: the web tries a safe-copy parse and only falls
        // back to the password prompt for protected files. Phase 1 has no
        // PDF engine yet, so we mirror the observable behaviour: the
        // pre-scan's `isEncrypted` flag (the engine's
        // PdfPasswordRequiredError trigger) decides the fallback.
        if (scan.isEncrypted) {
          return PdfPendingInspection(
            fileName: safeName,
            scan: scan,
            passwordPromptOnly: true,
          );
        }
        return ReadyInspection(
          doc: PdfShellBuilder.document(
            scan: scan,
            openMode: PdfOpenMode.safeCopy,
          ),
        );
      case 'txt':
      case 'md':
      case 'markdown':
      case 'json':
        return _textDocument(file, ext, safeName, sizeLabel);
      default:
        // Images, office formats, html — accepted by the picker (1:1 accept
        // list) but their packages are gated to later phases (plan §1.1).
        return DeferredInspection(fileName: safeName, ext: ext.isEmpty ? file.name : ext);
    }
  }

  static ReadyInspection _textDocument(
    DeviceFileBytes file,
    String ext,
    String safeName,
    String sizeLabel,
  ) {
    var text = utf8.decode(file.bytes, allowMalformed: true);
    if (ext == 'json') {
      try {
        Object? decoded = jsonDecode(text);
        decoded = CryptoWorkspace.sanitizeJsonValue(decoded);
        text = const JsonEncoder.withIndent('  ').convert(decoded);
      } on FormatException {
        // Web: on parse error keep the raw text.
      }
    }
    final nowSeed = DateTime.now().millisecondsSinceEpoch;
    final parsed = TextDocumentParser.parsePlainOrMarkdownDocument(
      safeName,
      text,
      ext,
      nowSeed: nowSeed,
    );
    final n = parsed.sections.length;
    final sourceFormat = parsed.sourceFormat.name.toUpperCase();
    final doc = FilyDocument(
      id: 'doc-$nowSeed${_rand4(nowSeed)}',
      name: safeName,
      format: DocFormat.word,
      sizeLabel: sizeLabel,
      editedLabel: 'Imported from device',
      metaExtra: '$n ${n == 1 ? 'section' : 'sections'}',
      drive: DriveSource.local,
      sha256: sha.sha256.convert(file.bytes).toString(),
      wordData: WordData(
        title: parsed.title,
        subtitle: '$sourceFormat · $sizeLabel',
        sourceFormat: parsed.sourceFormat,
        sections: parsed.sections,
        comments: const [],
      ),
    );
    return ReadyInspection(doc: doc);
  }

  /// Web `Math.random().toString(36).slice(2, 6)`-shaped 4-char salt.
  static String _rand4(int seed) {
    const alphabet = '0123456789abcdefghijklmnopqrstuvwxyz';
    final buf = StringBuffer();
    var n = seed % 46656;
    while (buf.length < 4) {
      buf.write(alphabet[n % 36]);
      n = n == 0 ? (seed ^ n) ~/ 7 % 46656 : n ~/ 36;
    }
    return buf.toString();
  }
}
