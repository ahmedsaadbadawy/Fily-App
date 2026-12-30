import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fily/core/crypto/crypto_workspace.dart';
import 'package:fily/core/doc/ooxml_builder.dart';
import 'package:fily/core/zip/zip_guard.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _u8(List<int> data) => Uint8List.fromList(data);

Uint8List _singleEntryZip(String name, Uint8List data) =>
    buildZipArchive([ZipEntryInput(name: name, data: data)]);

int _centralOffset(Uint8List zip) {
  final view = ByteData.sublistView(zip);
  final eocd = zip.length - 22;
  expect(view.getUint32(eocd, Endian.little), 0x06054b50);
  return view.getUint32(eocd + 16, Endian.little);
}

void _patchUint16(Uint8List bytes, int offset, int value) {
  ByteData.sublistView(bytes).setUint16(offset, value, Endian.little);
}

void _patchUint32(Uint8List bytes, int offset, int value) {
  ByteData.sublistView(bytes).setUint32(offset, value, Endian.little);
}

void main() {
  group('ZIP manifest inspection', () {
    test('classifies entries, skips macOS metadata, dedups safe paths', () {
      final zip = buildZipArchive([
        ZipEntryInput(name: 'docs/', data: _u8([])),
        ZipEntryInput(name: 'docs/report.txt', data: _u8(utf8.encode('hello'))),
        ZipEntryInput(name: 'docs/report.txt', data: _u8(utf8.encode('second'))),
        ZipEntryInput(name: '__MACOSX/._report.txt', data: _u8([1, 2, 3])),
        ZipEntryInput(name: '.DS_Store', data: _u8([4, 5, 6])),
        ZipEntryInput(name: 'photo.png', data: _u8([137, 80, 78, 71])),
        ZipEntryInput(name: 'slides.pptx', data: _u8([1])),
        ZipEntryInput(name: 'data.csv', data: _u8([1])),
        ZipEntryInput(name: 'unknown.bin', data: _u8([1])),
      ]);

      final manifest = inspectZipArchive(zip, archiveName: 'bundle.zip');
      expect(manifest.archiveName, 'bundle.zip');
      expect(manifest.folderCount, 1);
      expect(manifest.entries.map((e) => e.safePath).toList(), [
        'docs/report.txt',
        'docs/report_2.txt',
        'photo.png',
        'slides.pptx',
        'data.csv',
        'unknown.bin',
      ]);
      expect(manifest.entries.map((e) => e.kind).toList(), [
        ZipEntryKind.text,
        ZipEntryKind.text,
        ZipEntryKind.image,
        ZipEntryKind.ppt,
        ZipEntryKind.excel,
        ZipEntryKind.other,
      ]);
      expect(manifest.entries[0].canOpenInFily, isTrue);
      expect(manifest.entries[5].canOpenInFily, isFalse);
      expect(manifest.entries[1].fileName, 'report_2.txt');
      expect(manifest.warnings, isEmpty);
    });

    test('sanitizes traversal, absolute and Windows drive paths', () {
      final zip = buildZipArchive([
        ZipEntryInput(name: '../../evil.txt', data: _u8(utf8.encode('x'))),
        ZipEntryInput(name: 'A:\\Windows\\system.txt', data: _u8(utf8.encode('y'))),
        ZipEntryInput(name: '/etc/passwd', data: _u8(utf8.encode('z'))),
        ZipEntryInput(name: 'safe.txt', data: _u8(utf8.encode('ok'))),
      ]);

      final manifest = inspectZipArchive(zip, archiveName: 'traversal.zip');
      final byRaw = {
        for (final e in manifest.entries) e.rawPath: e,
      };
      expect(byRaw['../../evil.txt']!.safePath, 'evil.txt');
      expect(byRaw['../../evil.txt']!.blockedTraversal, isTrue);
      expect(byRaw['../../evil.txt']!.fileName, 'evil.txt');
      expect(byRaw['A:\\Windows\\system.txt']!.safePath,
          'Windows/system.txt');
      expect(byRaw['A:\\Windows\\system.txt']!.blockedTraversal, isTrue);
      expect(byRaw['safe.txt']!.blockedTraversal, isFalse);
      // Leading-slash paths cannot be authored through `buildZipArchive`
      // (it strips them), so assert the sanitizer directly as well.
      final absolute = sanitizeZipEntryPath('/etc/passwd');
      expect(absolute.safePath, 'etc/passwd');
      expect(absolute.blockedTraversal, isTrue);
      final drive = sanitizeZipEntryPath('A:\\Windows\\system.txt');
      expect(drive.safePath, 'Windows/system.txt');
      expect(drive.blockedTraversal, isTrue);
      expect(
        manifest.warnings.any((w) => w.toLowerCase().contains('traversal')),
        isTrue,
      );
    });

    test('rejects archives above the 60 MB cap', () {
      expect(
        () => inspectZipArchive(Uint8List(maxZipArchiveBytes + 1)),
        throwsA(isA<ZipGuardException>()),
      );
    });

    test('caps listing at 500 entries with a warning', () {
      final zip = buildZipArchive([
        for (var i = 0; i < 501; i++)
          ZipEntryInput(name: 'f$i.txt', data: _u8(utf8.encode('$i'))),
      ]);
      final manifest = inspectZipArchive(zip);
      expect(manifest.entries.length, 500);
      expect(manifest.warnings.any((w) => w.contains('Stopped listing')),
          isTrue);
    });

    test('decodes DOS timestamps and rejects invalid ones', () {
      expect(decodeDosDateTime(0, 0), isNull);
      final date = ((2026 - 1980) << 9) | (12 << 5) | 25;
      final time = (10 << 11) | (30 << 5) | (15 ~/ 2);
      expect(decodeDosDateTime(time, date), '2026-12-25T10:30:14.000Z');
      // Invalid month (13) returns null.
      expect(decodeDosDateTime(0, (2026 - 1980) << 9 | (13 << 5) | 1), isNull);
    });
  });

  group('ZIP extraction guards', () {
    test('extracts stored entries, verifies CRC-32 and hashes batch', () {
      final zip = buildZipArchive([
        ZipEntryInput(name: 'a.txt', data: _u8(utf8.encode('alpha'))),
        ZipEntryInput(name: 'b.txt', data: _u8(utf8.encode('beta'))),
      ]);
      final manifest = inspectZipArchive(zip);
      final batch = extractZipEntriesBatch(zip, manifest.entries);
      expect(batch.length, 2);
      expect(utf8.decode(batch[0].bytes), 'alpha');
      expect(batch[1].sha256,
          CryptoWorkspace.computeSha256Hex(_u8(utf8.encode('beta'))));
    });

    test('blocks a synthetic >250x compression ratio entry', () {
      final zip = _singleEntryZip('bomb.txt', _u8(utf8.encode('x')));
      final cd = _centralOffset(zip);
      const declaredUncompressed = 2 * 1024 * 1024;
      const declaredCompressed = 1024;
      _patchUint32(zip, cd + 20, declaredCompressed);
      _patchUint32(zip, cd + 24, declaredUncompressed);

      final manifest = inspectZipArchive(zip);
      expect(manifest.entries.single.uncompressedSize,
          declaredUncompressed);
      expect(
        () => extractZipEntryBytes(zip, manifest.entries.single),
        throwsA(
          isA<ZipGuardException>().having(
            (e) => e.message,
            'message',
            contains('compression ratio'),
          ),
        ),
      );
    });

    test('flags and rejects encrypted entries', () {
      final zip = _singleEntryZip('secret.txt', _u8(utf8.encode('secret')));
      final view = ByteData.sublistView(zip);
      final cd = _centralOffset(zip);
      // Set general purpose bit 0 in both local and central headers.
      _patchUint16(zip, 6, view.getUint16(6, Endian.little) | 0x0001);
      _patchUint16(zip, cd + 8, view.getUint16(cd + 8, Endian.little) | 0x0001);

      final manifest = inspectZipArchive(zip);
      final entry = manifest.entries.single;
      expect(entry.encrypted, isTrue);
      expect(entry.canOpenInFily, isFalse);
      expect(
        () => extractZipEntryBytes(zip, entry),
        throwsA(
          isA<ZipGuardException>().having(
            (e) => e.message,
            'message',
            contains('password-encrypted'),
          ),
        ),
      );
    });

    test('flags and rejects unsupported compression methods', () {
      final zip = _singleEntryZip('method.txt', _u8(utf8.encode('data')));
      final cd = _centralOffset(zip);
      // Method 9 = Deflate64 (unsupported).
      _patchUint16(zip, cd + 10, 9);

      final manifest = inspectZipArchive(zip);
      final entry = manifest.entries.single;
      expect(entry.compressionMethod, 9);
      expect(entry.supportedCompression, isFalse);
      expect(entry.canOpenInFily, isFalse);
      expect(
        () => extractZipEntryBytes(zip, entry),
        throwsA(
          isA<ZipGuardException>().having(
            (e) => e.message,
            'message',
            contains('unsupported compression'),
          ),
        ),
      );
    });

    test('rejects CRC-32 mismatch on corrupted payload', () {
      final zip = _singleEntryZip('corrupt.txt', _u8(utf8.encode('hello')));
      final dataStart = 30 + utf8.encode('corrupt.txt').length;
      zip[dataStart] = zip[dataStart] ^ 0xff;

      final entry = inspectZipArchive(zip).entries.single;
      expect(
        () => extractZipEntryBytes(zip, entry),
        throwsA(
          isA<ZipGuardException>().having(
            (e) => e.message,
            'message',
            contains('CRC-32'),
          ),
        ),
      );
    });

    test('extracts real deflated entries with archive zlib', () {
      // Build a deflated ZIP using package:archive's ZipEncoder.
      final archive = Archive()
        ..addFile(ArchiveFile('deflated.txt', 5, utf8.encode('hello')));
      final zip = Uint8List.fromList(ZipEncoder().encode(archive));
      final manifest = inspectZipArchive(zip);
      final entry = manifest.entries.single;
      expect(entry.supportedCompression, isTrue);
      final extracted = extractZipEntryBytes(zip, entry);
      expect(utf8.decode(extracted), 'hello');
    });

    test('previews text capped and images returned as bytes', () {
      final bigText = 'a' * (maxZipTextPreviewBytes + 2048);
      final zip = buildZipArchive([
        ZipEntryInput(name: 'big.txt', data: _u8(utf8.encode(bigText))),
        ZipEntryInput(name: 'pic.png', data: _u8([137, 80, 78, 71])),
      ]);
      final manifest = inspectZipArchive(zip);
      final textPreview = previewZipEntry(zip, manifest.entries[0]);
      expect(textPreview.isImage, isFalse);
      expect(textPreview.truncated, isTrue);
      expect(textPreview.text!.length, maxZipTextPreviewChars);

      final imagePreview = previewZipEntry(zip, manifest.entries[1]);
      expect(imagePreview.isImage, isTrue);
      expect(imagePreview.imageBytes, [137, 80, 78, 71]);
    });
  });
}
