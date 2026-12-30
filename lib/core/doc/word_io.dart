import 'dart:convert';
import 'dart:typed_data';

import '../models/word_models.dart';
import 'document_text.dart';
import 'ooxml_builder.dart';
import 'text_document_parser.dart';

/// Word editor import/export across `.txt`, `.md`, `.docx` and `.json`.
///
/// `.docx` round-trips through [buildDocxBinary] / [parseDocxBinary] (pure
/// OOXML ZIP, CRC-32 verified); `.txt` / `.md` / `.json` imports use
/// [TextDocumentParser]. Export formats: plain text, markdown, OOXML docx and
/// a JSON snapshot of the complete [WordData].
abstract final class WordIo {
  static String _extOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return 'txt';
    return fileName.substring(dot + 1).toLowerCase();
  }

  static String baseName(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }

  /// Exports [data] as bytes for the requested extension (`docx`/`txt`/`md`/
  /// `json`). Unknown extensions fall back to plain text.
  static Uint8List exportBytes(
    WordData data,
    String ext, {
    DateTime? timestamp,
  }) {
    switch (ext.toLowerCase()) {
      case 'docx':
        return buildDocxBinary(
          DocxBuildInput(
            title: data.title,
            subtitle: data.subtitle.isEmpty ? null : data.subtitle,
            footerText: data.footerText,
            sections: data.sections,
          ),
          timestamp: timestamp,
        );
      case 'json':
        return Uint8List.fromList(
          utf8.encode(const JsonEncoder.withIndent('  ').convert(data.toJson())),
        );
      case 'md':
      case 'markdown':
        return Uint8List.fromList(utf8.encode(buildWordMarkdown(data)));
      case 'txt':
      default:
        return Uint8List.fromList(utf8.encode(buildWordPlainText(data)));
    }
  }

  /// Imports [bytes] from a file named [fileName] into [WordData].
  static WordData importBytes(String fileName, List<int> bytes) {
    final ext = _extOf(fileName);
    final base = baseName(fileName);

    if (ext == 'docx') {
      final parsed = parseDocxBinary(bytes);
      final sections = parsed.sections.isNotEmpty
          ? parsed.sections
          : [
              WordSection(
                id: 'sec-${DateTime.now().millisecondsSinceEpoch}-0',
                heading: parsed.title.isNotEmpty ? parsed.title : base,
                body: 'Document imported cleanly.',
              ),
            ];
      final result = WordData(
        title: parsed.title.isNotEmpty ? parsed.title : base,
        subtitle: parsed.subtitle,
        footerText: parsed.footerText,
        sourceFormat: WordSourceFormat.docx,
        sections: sections,
        comments: const [],
      );
      return result.copyWith(wordCount: countWordDataWords(result));
    }

    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.startsWith('\uFEFF')) text = text.substring(1);

    if (ext == 'json') {
      try {
        final decoded = jsonDecode(text);
        if (decoded is Map<String, dynamic>) {
          // Support both a raw WordData snapshot and a full FilyDocument-like
          // export that nests `wordData`.
          final source = decoded['wordData'] is Map<String, dynamic>
              ? decoded['wordData'] as Map<String, dynamic>
              : decoded;
          if (source['sections'] is List && source['title'] is String) {
            final data = WordData.fromJson(source);
            final normalized = data.sections.isEmpty
                ? data.copyWith(sections: [
                    WordSection(
                      id: 'sec-${DateTime.now().millisecondsSinceEpoch}-0',
                      heading: data.title.isNotEmpty ? data.title : base,
                      body: '',
                    ),
                  ])
                : data;
            return normalized.copyWith(
              sourceFormat: WordSourceFormat.json,
              wordCount: countWordDataWords(normalized),
            );
          }
        }
      } catch (_) {
        // Fall through to the plain-text / JSON parser below.
      }
    }

    final isMd = ext == 'md' || ext == 'markdown';
    final parsed = TextDocumentParser.parsePlainOrMarkdownDocument(
      fileName,
      text,
      ext == 'json' ? 'json' : (isMd ? ext : 'txt'),
    );
    // Blanks between the title and the first heading can yield an empty
    // synthetic "Overview" section; drop it when real sections exist.
    final rawSections = parsed.sections;
    final filtered = rawSections.length > 1
        ? rawSections
            .where((s) =>
                s.body.trim().isNotEmpty ||
                (s.heading.trim().isNotEmpty && s.heading != 'Overview'))
            .toList()
        : rawSections;
    final result = WordData(
      title: parsed.title,
      subtitle: '',
      sourceFormat: parsed.sourceFormat,
      sections: filtered.isEmpty ? rawSections : filtered,
      comments: const [],
    );
    return result.copyWith(wordCount: countWordDataWords(result));
  }
}
