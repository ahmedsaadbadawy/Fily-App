import '../models/word_models.dart';

/// Pure-Dart port of `Fily-web/src/utils/textDocumentParser.ts`
/// (`parsePlainOrMarkdownDocument`) — the import-side sectionizer for
/// `.txt` / `.md` / `.markdown` / `.json` imports.
///
/// Deterministic when [nowSeed] is pinned (section ids embed the seed), so
/// tests can assert exact ids. The renderer tokenizers
/// (`parseInlineMarkdown` / `parseMarkdownBlocks`) are Phase 3 (Word editor)
/// and intentionally not ported here.
abstract final class TextDocumentParser {
  static const int maxSections = 60;

  static const List<String> _textExts = ['md', 'markdown', 'txt', 'json'];

  /// Web `baseTitle`: `fileName` minus a trailing text/markdown/json
  /// extension, falling back to the raw name.
  static String baseTitleOf(String fileName) {
    final lower = fileName.toLowerCase();
    for (final ext in _textExts) {
      if (lower.endsWith('.$ext')) {
        final stripped =
            fileName.substring(0, fileName.length - (ext.length + 1));
        if (stripped.trim().isNotEmpty) return stripped;
      }
    }
    return fileName;
  }

  /// Web `parsePlainOrMarkdownDocument(fileName, rawText, ext, nowSeed)`.
  ///
  /// [ext] is the lowercased extension (`md`, `markdown`, `txt`, `json`).
  static ({String title, WordSourceFormat sourceFormat, List<WordSection> sections})
      parsePlainOrMarkdownDocument(
    String fileName,
    String rawText,
    String ext, {
    int? nowSeed,
  }) {
    final seed = nowSeed ?? DateTime.now().millisecondsSinceEpoch;
    final normalized = rawText.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final baseTitle = baseTitleOf(fileName);
    final isMarkdown = ext == 'md' || ext == 'markdown';

    if (normalized.trim().isEmpty) {
      return (
        title: baseTitle,
        sourceFormat: isMarkdown
            ? WordSourceFormat.md
            : (ext == 'json' ? WordSourceFormat.json : WordSourceFormat.txt),
        sections: [
          WordSection(
            id: '${isMarkdown ? 'md' : 'txt'}-$seed-0',
            heading: baseTitle,
            body: normalized.trim(),
          ),
        ],
      );
    }

    if (isMarkdown) {
      return _parseMarkdown(normalized, baseTitle, seed);
    }
    return _parsePlainText(normalized, baseTitle, seed,
        sourceFormat:
            ext == 'json' ? WordSourceFormat.json : WordSourceFormat.txt);
  }

  // --- Markdown -------------------------------------------------------------

  static ({String title, WordSourceFormat sourceFormat, List<WordSection> sections})
      _parseMarkdown(String text, String baseTitle, int seed) {
    var docTitle = baseTitle;
    final sections = <WordSection>[];
    final buffer = <String>[];
    String? currentHeading;
    var h1AsTitleCaptured = false;

    void flush() {
      if (buffer.isEmpty && currentHeading == null) return;
      if (sections.length >= maxSections) {
        buffer.clear();
        currentHeading = null;
        return;
      }
      final headingText = currentHeading?.trim().isNotEmpty == true
          ? currentHeading!.trim()
          : null;
      final resolved = headingText ??
          (sections.isEmpty ? 'Overview' : 'Section ${sections.length + 1}');
      sections.add(WordSection(
        id: 'md-$seed-${sections.length}',
        heading: resolved,
        body: buffer.join('\n').trim(),
      ));
      buffer.clear();
      currentHeading = null;
    }

    for (final rawLine in text.split('\n')) {
      final line = rawLine;
      final h1 = RegExp(r'^#\s+(.*)$').firstMatch(line);
      final h23 = RegExp(r'^(##|###)\s+(.*)$').firstMatch(line);
      if (h1 != null) {
        final headingText = h1.group(1)!.trim();
        // The FIRST H1 becomes the document title only when nothing has
        // been sectionized yet and the body buffer is empty; it is skipped
        // (not rendered as a section).
        if (!h1AsTitleCaptured &&
            sections.isEmpty &&
            buffer.isEmpty &&
            currentHeading == null) {
          docTitle = headingText.isEmpty ? baseTitle : headingText;
          h1AsTitleCaptured = true;
          continue;
        }
        flush();
        currentHeading = headingText;
        continue;
      }
      if (h23 != null) {
        flush();
        currentHeading = h23.group(2)!.trim();
        continue;
      }
      // Plain line: belongs to the current section body (the cap is
      // enforced at flush time; over-cap lines are dropped then).
      buffer.add(line);
    }
    flush();

    return (
      title: docTitle,
      sourceFormat: WordSourceFormat.md,
      sections: sections,
    );
  }

  // --- Plain text / JSON ------------------------------------------------------

  static ({String title, WordSourceFormat sourceFormat, List<WordSection> sections})
      _parsePlainText(
    String text,
    String baseTitle,
    int seed, {
    required WordSourceFormat sourceFormat,
  }) {
    final paragraphs = text
        .split(RegExp(r'\n{2,}'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final capped =
        paragraphs.length > maxSections ? paragraphs.sublist(0, maxSections) : paragraphs;

    final sections = capped
        .asMap()
        .entries
        .map((e) => WordSection(
              id: 'txt-$seed-${e.key}',
              heading: e.key == 0 ? baseTitle : 'Section ${e.key + 1}',
              body: e.value,
            ))
        .toList();

    if (sections.isEmpty) {
      sections.add(WordSection(
        id: 'txt-$seed-0',
        heading: baseTitle,
        body: text.trim(),
      ));
    }

    return (
      title: baseTitle,
      sourceFormat: sourceFormat,
      sections: sections,
    );
  }
}
