import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show ZLibDecoder;

import '../crypto/crypto_workspace.dart';
import '../doc/ooxml_builder.dart' show computeCrc32;
import '../security/url_sanitizer.dart';

/// Pure-Dart port of `Fily-web/src/utils/zipExtractor.ts`.
///
/// Security caps (plan §5): 60 MB archive, 500 entries, 35 MB per entry,
/// 120 MB cumulative extracted bytes, 250× compression ratio guard (only
/// applied when `compressedSize > 0 && uncompressedSize > 1 MB`).
const int maxZipArchiveBytes = 60 * 1024 * 1024; // 60 MB
const int maxZipEntries = 500;
const int maxZipEntryUncompressedBytes = 35 * 1024 * 1024; // 35 MB
const int maxZipTotalUncompressedBytes = 120 * 1024 * 1024; // 120 MB
const int maxZipCompressionRatio = 250;

/// Zip entry classification (web `ZipEntryKind`).
enum ZipEntryKind { pdf, word, excel, ppt, image, text, zip, other }

/// Web `ZipEntryMeta`.
class ZipEntryMeta {
  const ZipEntryMeta({
    required this.id,
    required this.rawPath,
    required this.safePath,
    required this.fileName,
    required this.folderPath,
    required this.extension,
    required this.kind,
    required this.canOpenInFily,
    required this.compressionMethod,
    required this.compressedSize,
    required this.uncompressedSize,
    required this.crc32,
    required this.localHeaderOffset,
    required this.encrypted,
    required this.supportedCompression,
    required this.blockedTraversal,
    this.lastModifiedIso,
  });

  final String id;
  final String rawPath;
  final String safePath;
  final String fileName;
  final String folderPath;
  final String extension;
  final ZipEntryKind kind;
  final bool canOpenInFily;
  final int compressionMethod;
  final int compressedSize;
  final int uncompressedSize;
  final int crc32;
  final int localHeaderOffset;
  final bool encrypted;
  final bool supportedCompression;
  final bool blockedTraversal;
  final String? lastModifiedIso;
}

/// Web `ZipArchiveManifest`.
class ZipArchiveManifest {
  const ZipArchiveManifest({
    required this.archiveName,
    required this.archiveSize,
    required this.entries,
    required this.folderCount,
    required this.totalCompressedBytes,
    required this.totalUncompressedBytes,
    required this.warnings,
  });

  final String archiveName;
  final int archiveSize;
  final List<ZipEntryMeta> entries;
  final int folderCount;
  final int totalCompressedBytes;
  final int totalUncompressedBytes;
  final List<String> warnings;
}

/// Web `ExtractedZipFile`.
class ExtractedZipFile {
  const ExtractedZipFile({
    required this.entry,
    required this.bytes,
    required this.sha256,
  });

  final ZipEntryMeta entry;
  final Uint8List bytes;
  final String sha256;
}

/// Thrown for every ZIP guard / integrity failure.
final class ZipGuardException implements Exception {
  const ZipGuardException(this.message);

  final String message;

  @override
  String toString() => 'ZipGuardException: $message';
}

/// Sanitized path info (web `sanitizeZipEntryPath` result).
class SanitizedZipPath {
  const SanitizedZipPath({
    required this.safePath,
    required this.fileName,
    required this.folderPath,
    required this.blockedTraversal,
  });

  final String safePath;
  final String fileName;
  final String folderPath;
  final bool blockedTraversal;
}

const Set<String> _filyOpenableExts = {
  'pdf',
  'docx',
  'xlsx',
  'xls',
  'csv',
  'txt',
  'md',
  'markdown',
  'json',
  'html',
  'htm',
  'png',
  'jpg',
  'jpeg',
  'webp',
  'gif',
  'bmp',
  'svg',
};

const Set<String> _textPreviewableExts = {
  'txt',
  'md',
  'markdown',
  'json',
  'csv',
  'html',
  'htm',
  'xml',
  'svg',
  'log',
  'yml',
  'yaml',
  'ini',
  'env',
  'css',
  'js',
  'ts',
};

const Set<String> _imagePreviewableExts = {
  'png',
  'jpg',
  'jpeg',
  'webp',
  'gif',
  'bmp',
  'svg',
};

/// Text previews are capped at 1 MB of decoded source bytes and 80 000
/// characters (web `MAX_TEXT_PREVIEW_CHARS`).
const int maxZipTextPreviewBytes = 1024 * 1024;
const int maxZipTextPreviewChars = 80000;

String _extOf(String fileName) {
  final dot = fileName.lastIndexOf('.');
  if (dot < 0 || dot == fileName.length - 1) return '';
  return fileName.substring(dot + 1).toLowerCase();
}

bool isFilyOpenableExtension(String fileName) =>
    _filyOpenableExts.contains(_extOf(fileName));

bool isTextPreviewableExtension(String fileName) =>
    _textPreviewableExts.contains(_extOf(fileName));

bool isImagePreviewableExtension(String fileName) =>
    _imagePreviewableExts.contains(_extOf(fileName));

ZipEntryKind classifyZipEntryKind(String fileName) {
  final ext = _extOf(fileName);
  if (ext == 'pdf') return ZipEntryKind.pdf;
  if (ext == 'docx' || ext == 'doc') return ZipEntryKind.word;
  if (ext == 'xlsx' || ext == 'xls' || ext == 'csv') return ZipEntryKind.excel;
  if (ext == 'pptx' || ext == 'ppt') return ZipEntryKind.ppt;
  if (_imagePreviewableExts.contains(ext)) return ZipEntryKind.image;
  if (ext == 'zip') return ZipEntryKind.zip;
  if (_textPreviewableExts.contains(ext)) return ZipEntryKind.text;
  return ZipEntryKind.other;
}

/// Web `sanitizeZipEntryPath` — normalizes traversal (`..`), absolute paths
/// and Windows drive prefixes, replacing unsafe chars with `_`.
SanitizedZipPath sanitizeZipEntryPath(String rawPath) {
  final cleanedRaw = rawPath.replaceAll('\u0000', '').replaceAll('\\', '/');
  final hadAbsoluteOrDrive = RegExp(r'^/+|^[A-Za-z]:').hasMatch(cleanedRaw);
  final stripped = cleanedRaw
      .replaceFirst(RegExp(r'^[A-Za-z]:'), '')
      .replaceFirst(RegExp(r'^/+'), '');
  final rawSegments = stripped
      .split('/')
      .where((seg) => seg.isNotEmpty && seg != '.')
      .toList();

  var hadDotDot = false;
  final safeSegments = <String>[];
  for (final seg in rawSegments) {
    if (seg == '..') {
      hadDotDot = true;
      continue;
    }
    final cleanSeg =
        seg.replaceAll(RegExp(r'[<>:"|?*\x00-\x1f]'), '_').trim();
    if (cleanSeg.isNotEmpty) {
      safeSegments.add(cleanSeg);
    }
  }

  final rawLeaf =
      safeSegments.isNotEmpty ? safeSegments.last : 'extracted_file';
  final fileName = UrlSanitizer.sanitizeFilename(rawLeaf);
  final folderSegments = safeSegments.length > 1
      ? safeSegments.sublist(0, safeSegments.length - 1)
      : const <String>[];
  final folderPath = folderSegments.join('/');
  final safePath = folderPath.isNotEmpty ? '$folderPath/$fileName' : fileName;

  return SanitizedZipPath(
    safePath: safePath,
    fileName: fileName,
    folderPath: folderPath,
    blockedTraversal: hadAbsoluteOrDrive || hadDotDot,
  );
}

/// Web `decodeDosDateTime`.
String? decodeDosDateTime(int dosTime, int dosDate) {
  if (dosDate == 0) return null;
  final year = ((dosDate >> 9) & 0x7f) + 1980;
  final month = (dosDate >> 5) & 0x0f;
  final day = dosDate & 0x1f;
  final hour = (dosTime >> 11) & 0x1f;
  final minute = (dosTime >> 5) & 0x3f;
  final second = (dosTime & 0x1f) * 2;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  if (hour > 23 || minute > 59 || second > 59) return null;
  final dt = DateTime.utc(year, month, day, hour, minute, second);
  if (dt.month != month || dt.day != day) return null;
  return dt.toIso8601String();
}

String _decodeZipString(Uint8List bytes, bool utf8Flag) {
  if (utf8Flag) {
    return utf8.decode(bytes, allowMalformed: true);
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

int _readUint64AsNumber(ByteData view, int offset) {
  final low = view.getUint32(offset, Endian.little);
  final high = view.getUint32(offset + 4, Endian.little);
  return high * 0x100000000 + low;
}

int _findEocdOffset(Uint8List bytes, ByteData view) {
  if (bytes.length < 22) return -1;
  final minOffset = bytes.length - 22 - 65535 < 0
      ? 0
      : bytes.length - 22 - 65535;
  for (var i = bytes.length - 22; i >= minOffset; i--) {
    if (view.getUint32(i, Endian.little) == 0x06054b50) {
      final commentLen = view.getUint16(i + 20, Endian.little);
      if (i + 22 + commentLen == bytes.length) return i;
    }
  }
  // Fallback scan ignoring exact trailing comment length match.
  for (var i = bytes.length - 22; i >= minOffset; i--) {
    if (view.getUint32(i, Endian.little) == 0x06054b50) return i;
  }
  return -1;
}

/// Web `inspectZipArchive` — parses the central directory with all caps and
/// warnings, never extracting entry payloads.
ZipArchiveManifest inspectZipArchive(
  Uint8List bytes, {
  String archiveName = 'archive.zip',
}) {
  if (bytes.isEmpty) {
    throw const ZipGuardException('Archive is empty (0 bytes).');
  }
  if (bytes.length > maxZipArchiveBytes) {
    throw const ZipGuardException(
      'Archive exceeds maximum ${maxZipArchiveBytes ~/ (1024 * 1024)} MB limit.',
    );
  }

  final view = ByteData.sublistView(bytes);
  final eocdOffset = _findEocdOffset(bytes, view);
  if (eocdOffset < 0) {
    throw const ZipGuardException(
      'Invalid or corrupted ZIP file (missing End of Central Directory).',
    );
  }

  var cdSize = view.getUint32(eocdOffset + 12, Endian.little);
  var cdOffset = view.getUint32(eocdOffset + 16, Endian.little);

  // ZIP64 central directory resolution.
  if (cdOffset == 0xffffffff || cdSize == 0xffffffff) {
    final locatorOffset = eocdOffset - 20;
    if (locatorOffset >= 0 &&
        view.getUint32(locatorOffset, Endian.little) == 0x07064b50) {
      final zip64EocdOffset = _readUint64AsNumber(view, locatorOffset + 8);
      if (zip64EocdOffset >= 0 &&
          zip64EocdOffset + 56 <= bytes.length &&
          view.getUint32(zip64EocdOffset, Endian.little) == 0x06064b50) {
        cdSize = _readUint64AsNumber(view, zip64EocdOffset + 40);
        cdOffset = _readUint64AsNumber(view, zip64EocdOffset + 48);
      }
    }
  }

  if (cdOffset < 0 || cdOffset + cdSize > bytes.length) {
    throw const ZipGuardException('Invalid ZIP central directory bounds.');
  }

  final entries = <ZipEntryMeta>[];
  final warnings = <String>[];
  final seenPaths = <String>{};
  var folderCount = 0;
  var totalCompressedBytes = 0;
  var totalUncompressedBytes = 0;

  var cursor = cdOffset;
  final cdEnd = cdOffset + cdSize;

  while (cursor + 46 <= cdEnd) {
    final sig = view.getUint32(cursor, Endian.little);
    if (sig != 0x02014b50) break;

    final gpFlags = view.getUint16(cursor + 8, Endian.little);
    final compressionMethod = view.getUint16(cursor + 10, Endian.little);
    final dosTime = view.getUint16(cursor + 12, Endian.little);
    final dosDate = view.getUint16(cursor + 14, Endian.little);
    final crc32 = view.getUint32(cursor + 16, Endian.little);
    var compressedSize = view.getUint32(cursor + 20, Endian.little);
    var uncompressedSize = view.getUint32(cursor + 24, Endian.little);
    final nameLen = view.getUint16(cursor + 28, Endian.little);
    final extraLen = view.getUint16(cursor + 30, Endian.little);
    final commentLen = view.getUint16(cursor + 32, Endian.little);
    final externalAttrs = view.getUint32(cursor + 38, Endian.little);
    var localHeaderOffset = view.getUint32(cursor + 42, Endian.little);

    final nameStart = cursor + 46;
    final extraStart = nameStart + nameLen;
    final nextCursor = extraStart + extraLen + commentLen;
    if (nextCursor > bytes.length) {
      throw const ZipGuardException('Corrupted ZIP entry header.');
    }

    final utf8Flag = (gpFlags & 0x0800) != 0;
    final rawPath = _decodeZipString(
      Uint8List.sublistView(bytes, nameStart, extraStart),
      utf8Flag,
    );

    // Parse ZIP64 extra field (0x0001) when 32-bit fields overflow.
    if (extraLen >= 4 &&
        (uncompressedSize == 0xffffffff ||
            compressedSize == 0xffffffff ||
            localHeaderOffset == 0xffffffff)) {
      var exPos = extraStart;
      final exEnd = extraStart + extraLen;
      while (exPos + 4 <= exEnd) {
        final tag = view.getUint16(exPos, Endian.little);
        final size = view.getUint16(exPos + 2, Endian.little);
        if (tag == 0x0001 && exPos + 4 + size <= exEnd) {
          var fieldPos = exPos + 4;
          if (uncompressedSize == 0xffffffff &&
              fieldPos + 8 <= exPos + 4 + size) {
            uncompressedSize = _readUint64AsNumber(view, fieldPos);
            fieldPos += 8;
          }
          if (compressedSize == 0xffffffff &&
              fieldPos + 8 <= exPos + 4 + size) {
            compressedSize = _readUint64AsNumber(view, fieldPos);
            fieldPos += 8;
          }
          if (localHeaderOffset == 0xffffffff &&
              fieldPos + 8 <= exPos + 4 + size) {
            localHeaderOffset = _readUint64AsNumber(view, fieldPos);
          }
          break;
        }
        exPos += 4 + size;
      }
    }

    final isDirectory =
        rawPath.endsWith('/') || (externalAttrs & 0x10) != 0;
    cursor = nextCursor;

    // Ignore macOS metadata resource forks / folders cleanly.
    if (isDirectory) {
      folderCount += 1;
      continue;
    }
    if (rawPath.startsWith('__MACOSX/') ||
        rawPath.endsWith('/.DS_Store') ||
        rawPath == '.DS_Store') {
      continue;
    }

    if (entries.length >= maxZipEntries) {
      warnings.add(
        'Stopped listing after $maxZipEntries files (safety cap).',
      );
      break;
    }

    final sanitized = sanitizeZipEntryPath(rawPath);
    if (sanitized.blockedTraversal &&
        !warnings.any((w) => w.contains('traversal'))) {
      warnings.add(
        'Normalized unsafe path traversal sequences (Zip Slip protection).',
      );
    }

    var uniqueSafePath = sanitized.safePath;
    if (seenPaths.contains(uniqueSafePath.toLowerCase())) {
      final dot = sanitized.fileName.lastIndexOf('.');
      final stem =
          dot > 0 ? sanitized.fileName.substring(0, dot) : sanitized.fileName;
      final extPart = dot > 0 ? sanitized.fileName.substring(dot) : '';
      final deduped = '${stem}_${entries.length + 1}$extPart';
      uniqueSafePath = sanitized.folderPath.isNotEmpty
          ? '${sanitized.folderPath}/$deduped'
          : deduped;
    }
    seenPaths.add(uniqueSafePath.toLowerCase());

    final encrypted = (gpFlags & 0x0001) != 0;
    final supportedCompression =
        compressionMethod == 0 || compressionMethod == 8;
    final ext = _extOf(sanitized.fileName);
    final kind = classifyZipEntryKind(sanitized.fileName);
    final canOpenInFily = !encrypted &&
        supportedCompression &&
        isFilyOpenableExtension(sanitized.fileName);

    totalCompressedBytes += compressedSize;
    totalUncompressedBytes += uncompressedSize;

    entries.add(ZipEntryMeta(
      id: 'zip-entry-${entries.length}-$localHeaderOffset',
      rawPath: rawPath,
      safePath: uniqueSafePath,
      fileName: uniqueSafePath.split('/').last,
      folderPath: sanitized.folderPath,
      extension: ext,
      kind: kind,
      canOpenInFily: canOpenInFily,
      compressionMethod: compressionMethod,
      compressedSize: compressedSize,
      uncompressedSize: uncompressedSize,
      crc32: crc32,
      localHeaderOffset: localHeaderOffset,
      encrypted: encrypted,
      supportedCompression: supportedCompression,
      blockedTraversal: sanitized.blockedTraversal,
      lastModifiedIso: decodeDosDateTime(dosTime, dosDate),
    ));
  }

  if (totalUncompressedBytes > maxZipTotalUncompressedBytes) {
    warnings.add(
      'Archive declared total size '
      '(${_roundMb(totalUncompressedBytes)} MB) exceeds safe session limit.',
    );
  }

  return ZipArchiveManifest(
    archiveName: UrlSanitizer.sanitizeFilename(archiveName, '.zip'),
    archiveSize: bytes.length,
    entries: entries,
    folderCount: folderCount,
    totalCompressedBytes: totalCompressedBytes,
    totalUncompressedBytes: totalUncompressedBytes,
    warnings: warnings,
  );
}

int _roundMb(int bytes) => (bytes / (1024 * 1024)).round();

/// Web `extractZipEntryBytes` — validates entry guards, inflates raw deflate
/// with a hard output cap, and verifies CRC-32.
Uint8List extractZipEntryBytes(
  Uint8List archiveBytes,
  ZipEntryMeta entry,
) {
  if (entry.encrypted) {
    throw ZipGuardException(
      '"${entry.fileName}" is password-encrypted and cannot be extracted.',
    );
  }
  if (!entry.supportedCompression) {
    throw ZipGuardException(
      '"${entry.fileName}" uses unsupported compression method '
      '(${entry.compressionMethod}).',
    );
  }
  if (entry.uncompressedSize > maxZipEntryUncompressedBytes) {
    throw ZipGuardException(
      '"${entry.fileName}" exceeds the '
      '${maxZipEntryUncompressedBytes ~/ (1024 * 1024)} MB per-file safety cap.',
    );
  }
  if (entry.compressedSize > 0 &&
      entry.uncompressedSize > 1024 * 1024 &&
      entry.uncompressedSize / entry.compressedSize >
          maxZipCompressionRatio) {
    throw ZipGuardException(
      'Blocked "${entry.fileName}": suspicious compression ratio '
      '(zip-bomb guard).',
    );
  }

  final view = ByteData.sublistView(archiveBytes);
  final lfh = entry.localHeaderOffset;
  if (lfh < 0 || lfh + 30 > archiveBytes.length) {
    throw ZipGuardException(
      'Invalid local header offset for "${entry.fileName}".',
    );
  }
  if (view.getUint32(lfh, Endian.little) != 0x04034b50) {
    throw ZipGuardException(
      'Corrupted local header signature for "${entry.fileName}".',
    );
  }

  final localNameLen = view.getUint16(lfh + 26, Endian.little);
  final localExtraLen = view.getUint16(lfh + 28, Endian.little);
  final dataStart = lfh + 30 + localNameLen + localExtraLen;
  final dataEnd = dataStart + entry.compressedSize;
  if (dataEnd > archiveBytes.length) {
    throw ZipGuardException(
      'Truncated compressed payload for "${entry.fileName}".',
    );
  }

  final compressedSlice =
      Uint8List.sublistView(archiveBytes, dataStart, dataEnd);
  Uint8List output;

  if (entry.compressionMethod == 0) {
    output = Uint8List.fromList(compressedSlice);
  } else {
    try {
      output = ZLibDecoder().decodeBytes(
        compressedSlice,
        raw: true,
        maxOutputSize: maxZipEntryUncompressedBytes,
      );
    } catch (_) {
      throw ZipGuardException(
        'Blocked entry "${entry.fileName}": decompression failed or '
        'exceeded safe zip-bomb limit.',
      );
    }
  }

  if (entry.crc32 != 0 || output.isNotEmpty) {
    final actualCrc = computeCrc32(output);
    if (actualCrc != entry.crc32) {
      throw ZipGuardException(
        'CRC-32 integrity check failed for "${entry.fileName}".',
      );
    }
  }

  return output;
}

/// Web `extractZipEntriesBatch` — cumulative 120 MB guard + SHA-256 per file.
List<ExtractedZipFile> extractZipEntriesBatch(
  Uint8List archiveBytes,
  List<ZipEntryMeta> entries,
) {
  var cumulativeBytes = 0;
  final results = <ExtractedZipFile>[];

  for (final entry in entries) {
    final bytes = extractZipEntryBytes(archiveBytes, entry);
    cumulativeBytes += bytes.length;
    if (cumulativeBytes > maxZipTotalUncompressedBytes) {
      throw const ZipGuardException(
        'Batch extraction aborted: cumulative size exceeded safe memory limit.',
      );
    }
    results.add(ExtractedZipFile(
      entry: entry,
      bytes: bytes,
      sha256: CryptoWorkspace.computeSha256Hex(bytes),
    ));
  }

  return results;
}

/// Result of a text / image preview extraction.
class ZipEntryPreview {
  const ZipEntryPreview({
    required this.entry,
    required this.sha256,
    required this.isImage,
    this.text,
    this.imageBytes,
    this.truncated = false,
  });

  final ZipEntryMeta entry;
  final String sha256;
  final bool isImage;
  final String? text;
  final Uint8List? imageBytes;
  final bool truncated;
}

/// Extracts one entry for preview: image entries return bytes for a preview
/// widget, everything else returns UTF-8 text capped at 1 MB / 80 000 chars.
ZipEntryPreview previewZipEntry(
  Uint8List archiveBytes,
  ZipEntryMeta entry,
) {
  final raw = extractZipEntryBytes(archiveBytes, entry);
  final sha256 = CryptoWorkspace.computeSha256Hex(raw);
  if (isImagePreviewableExtension(entry.fileName)) {
    return ZipEntryPreview(
      entry: entry,
      sha256: sha256,
      isImage: true,
      imageBytes: raw,
    );
  }
  final capped = raw.length > maxZipTextPreviewBytes
      ? Uint8List.sublistView(raw, 0, maxZipTextPreviewBytes)
      : raw;
  final decoded = utf8.decode(capped, allowMalformed: true);
  final truncated =
      raw.length > maxZipTextPreviewBytes ||
          decoded.length > maxZipTextPreviewChars;
  final text = decoded.length > maxZipTextPreviewChars
      ? decoded.substring(0, maxZipTextPreviewChars)
      : decoded;
  return ZipEntryPreview(
    entry: entry,
    sha256: sha256,
    isImage: false,
    text: text,
    truncated: truncated,
  );
}

/// Web `getMimeTypeForExtension`.
String getMimeTypeForExtension(String fileName) {
  switch (_extOf(fileName)) {
    case 'pdf':
      return 'application/pdf';
    case 'docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'xlsx':
      return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    case 'xls':
      return 'application/vnd.ms-excel';
    case 'pptx':
      return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    case 'csv':
      return 'text/csv;charset=utf-8';
    case 'md':
    case 'markdown':
      return 'text/markdown;charset=utf-8';
    case 'txt':
      return 'text/plain;charset=utf-8';
    case 'json':
      return 'application/json;charset=utf-8';
    case 'html':
    case 'htm':
      return 'text/html;charset=utf-8';
    case 'png':
      return 'image/png';
    case 'jpg':
    case 'jpeg':
      return 'image/jpeg';
    case 'webp':
      return 'image/webp';
    case 'gif':
      return 'image/gif';
    case 'bmp':
      return 'image/bmp';
    case 'svg':
      return 'image/svg+xml';
    case 'zip':
      return 'application/zip';
    default:
      return 'application/octet-stream';
  }
}

/// Web `formatByteSize`.
String formatByteSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.round()} KB';
  return '${(kb / 1024).toStringAsFixed(1)} MB';
}
