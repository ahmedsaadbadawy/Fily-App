import '../excel/formula_engine.dart';
import '../models/doc_format.dart';
import '../models/fily_document.dart';
import '../models/word_models.dart';

/// Tidy-line transform modes ported from `fileConverter.ts` plus the
/// upper/lower text case transforms exposed by the Word editor toolbar.
enum WordTextTransform {
  trim,
  bulletize,
  number,
  normalizeArabic,
  upper,
  lower,
}

String transformWordText(String text, WordTextTransform mode) {
  switch (mode) {
    case WordTextTransform.trim:
      return text
          .split('\n')
          .map((l) => l.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
          .join('\n')
          .replaceAll(RegExp(r'\n{3,}'), '\n\n')
          .trim();
    case WordTextTransform.bulletize:
      return text
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .map((l) => (l.startsWith('•') || l.startsWith('-'))
              ? l
              : '• ${l.replaceFirst(RegExp(r'^\d+[.)]\s*'), '')}')
          .join('\n');
    case WordTextTransform.number:
      var idx = 1;
      return text
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .map((l) =>
              '${idx++}. ${l.replaceFirst(RegExp(r'^[•\-]\s*|^\d+[.)]\s*'), '')}')
          .join('\n');
    case WordTextTransform.normalizeArabic:
      const eastern = '٠١٢٣٤٥٦٧٨٩';
      final digits = text
          .replaceAll(RegExp('\u0640+'), '')
          .split('')
          .map((ch) {
            final i = eastern.indexOf(ch);
            return i >= 0 ? '$i' : ch;
          })
          .join();
      return digits
          .replaceAllMapped(RegExp(r'\s+([،؛؟,.!:,])'), (m) => m.group(1)!)
          .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
          .trim();
    case WordTextTransform.upper:
      return text.toUpperCase();
    case WordTextTransform.lower:
      return text.toLowerCase();
  }
}

/// Replaces every case-insensitive occurrence across all section headings and
/// bodies. Returns the updated [WordData] and the number of replacements.
({WordData data, int count}) replaceInWordData(
  WordData data,
  String query,
  String replacement, {
  bool caseSensitive = false,
}) {
  if (query.isEmpty) return (data: data, count: 0);
  final pattern = RegExp(RegExp.escape(query), caseSensitive: caseSensitive);
  var count = 0;

  String swap(String input) {
    final matches = pattern.allMatches(input);
    if (matches.isEmpty) return input;
    count += matches.length;
    return input.replaceAll(pattern, replacement);
  }

  final sections = [
    for (final s in data.sections)
      s.copyWith(heading: swap(s.heading), body: swap(s.body)),
  ];
  return (
    data: data.copyWith(
      title: swap(data.title),
      subtitle: swap(data.subtitle),
      footerText: data.footerText == null ? null : swap(data.footerText!),
      sections: sections,
    ),
    count: count,
  );
}

/// Counts matches of [query] in the Word document (case-insensitive by default).
int countWordMatches(WordData data, String query, {bool caseSensitive = false}) {
  if (query.isEmpty) return 0;
  final pattern = RegExp(RegExp.escape(query), caseSensitive: caseSensitive);
  var count = 0;
  void scan(String text) => count += pattern.allMatches(text).length;
  scan(data.title);
  scan(data.subtitle);
  if (data.footerText != null) scan(data.footerText!);
  for (final s in data.sections) {
    scan(s.heading);
    scan(s.body);
  }
  return count;
}

/// Word count across the visible text of a [WordData] document.
int countWordDataWords(WordData data) {
  final parts = <String>[
    data.title,
    data.subtitle,
    if (data.footerText != null) data.footerText!,
    for (final s in data.sections) ...[s.heading, s.body],
  ];
  var total = 0;
  for (final part in parts) {
    final trimmed = part.trim();
    if (trimmed.isEmpty) continue;
    total += trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }
  return total;
}

/* --------------------------- Excel stats --------------------------- */

class ExcelColumnStats {
  const ExcelColumnStats({
    required this.count,
    required this.sum,
    required this.avg,
    required this.min,
    required this.max,
  });

  final int count;
  final double sum;
  final double avg;
  final double min;
  final double max;

  static const empty = ExcelColumnStats(
    count: 0,
    sum: 0,
    avg: 0,
    min: 0,
    max: 0,
  );
}

/// Numeric statistics for one column; mirrors web `computeExcelColumnStats`.
ExcelColumnStats computeExcelColumnStats(
  List<List<String>> rows,
  int colIdx,
) {
  final nums = <double>[];
  for (var r = 0; r < rows.length; r++) {
    final val = getNumericCellValue(r, colIdx, rows);
    if (val.isFinite) nums.add(val);
  }
  if (nums.isEmpty) return ExcelColumnStats.empty;
  var sum = 0.0;
  var min = nums.first;
  var max = nums.first;
  for (final n in nums) {
    sum += n;
    if (n < min) min = n;
    if (n > max) max = n;
  }
  return ExcelColumnStats(
    count: nums.length,
    sum: sum,
    avg: sum / nums.length,
    min: min,
    max: max,
  );
}

/* --------------------------- Document text --------------------------- */

String _baseName(String fileName) {
  final dot = fileName.lastIndexOf('.');
  return dot > 0 ? fileName.substring(0, dot) : fileName;
}

String buildMarkdownFromDocument(FilyDocument doc) {
  if (doc.format == DocFormat.word && doc.wordData != null) {
    final w = doc.wordData!;
    return [
      '# ${w.title}',
      if (w.subtitle.isNotEmpty) '_${w.subtitle}_',
      '',
      for (final s in w.sections) ...['## ${s.heading}', '', s.body, ''],
      if (w.footerText != null && w.footerText!.isNotEmpty)
        '---\n${w.footerText}',
    ].join('\n');
  }
  if (doc.format == DocFormat.excel && doc.excelData != null) {
    final e = doc.excelData!;
    final header = '| ${e.columns.join(' | ')} |';
    final sep = '| ${e.columns.map((_) => '---').join(' | ')} |';
    final body = [
      for (var r = 0; r < e.rows.length; r++)
        '| ${[
          for (var c = 0; c < e.rows[r].length; c++)
            evaluateCell(r, c, e.rows),
        ].join(' | ')} |',
    ];
    return ['# ${_baseName(doc.name)}', '', header, sep, ...body].join('\n');
  }
  if (doc.format == DocFormat.ppt && doc.pptData != null) {
    return [
      '# ${_baseName(doc.name)}',
      '',
      for (final s in doc.pptData!.slides) ...[
        '## Slide ${s.slideNumber}: ${s.title}',
        if (s.subtitle != null && s.subtitle!.isNotEmpty) '_${s.subtitle}_',
        for (final b in s.bullets ?? const <String>[]) '- $b',
        for (final m in s.metrics ?? const []) '- **${m.label}**: ${m.value} (${m.delta})',
        if (s.speakerNotes.trim().isNotEmpty) '> Notes: ${s.speakerNotes}',
        '',
      ],
    ].join('\n');
  }
  final pdf = doc.pdfData;
  if (pdf == null) return '# ${doc.name}\n';
  return [
    '# ${_baseName(doc.name)}',
    '',
    for (final p in pdf.pages) ...[
      '## Page ${p.pageNumber}',
      for (final s in p.sections) ...['### ${s.heading}', s.body],
      '',
    ],
  ].join('\n');
}

String buildPlainTextFromDocument(FilyDocument doc) {
  return buildMarkdownFromDocument(doc)
      .replaceAll(RegExp(r'^#{1,3}\s+', multiLine: true), '')
      .replaceAll(RegExp(r'^>\s+', multiLine: true), '')
      .replaceAll('**', '');
}

/// Plain-text body export for the Word editor (`.txt`).
String buildWordPlainText(WordData data) {
  final parts = <String>[
    data.title,
    if (data.subtitle.isNotEmpty) data.subtitle,
    for (final s in data.sections) ...[
      if (s.heading.isNotEmpty) s.heading,
      if (s.body.isNotEmpty) s.body,
    ],
    if (data.footerText != null && data.footerText!.isNotEmpty)
      data.footerText!,
  ];
  return parts.where((p) => p.isNotEmpty).join('\n\n');
}

/// Markdown body export for the Word editor (`.md`).
String buildWordMarkdown(WordData data) {
  return [
    if (data.title.isNotEmpty) '# ${data.title}',
    if (data.subtitle.isNotEmpty) '_${data.subtitle}_',
    for (final s in data.sections) ...[
      if (s.heading.isNotEmpty) '## ${s.heading}',
      if (s.body.isNotEmpty) s.body,
    ],
    if (data.footerText != null && data.footerText!.isNotEmpty)
      '---\n${data.footerText}',
  ].join('\n\n');
}

/* --------------------------- Document stats --------------------------- */

class DocumentStats {
  const DocumentStats({
    required this.words,
    required this.characters,
    required this.readingMinutes,
    required this.unitsLabel,
    required this.unitsCount,
    required this.annotationsCount,
  });

  final int words;
  final int characters;
  final int readingMinutes;
  final String unitsLabel;
  final int unitsCount;
  final int annotationsCount;
}

DocumentStats computeDocumentStatistics(FilyDocument doc) {
  final plain = buildPlainTextFromDocument(doc).trim();
  final words =
      plain.isEmpty ? 0 : plain.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final characters = plain.replaceAll(RegExp(r'\s'), '').length;
  final readingMinutes = words == 0 ? 1 : (words / 200).ceil();

  if (doc.format == DocFormat.pdf && doc.pdfData != null) {
    final p = doc.pdfData!;
    final ann = p.notes.length +
        p.stamps.length +
        p.textBoxes.length +
        p.signatures.length +
        p.strokes.length +
        (p.shapes?.length ?? 0);
    return DocumentStats(
      words: words,
      characters: characters,
      readingMinutes: readingMinutes,
      unitsLabel: 'pages',
      unitsCount: p.totalPages,
      annotationsCount: ann,
    );
  }
  if (doc.format == DocFormat.word && doc.wordData != null) {
    final w = doc.wordData!;
    return DocumentStats(
      words: words,
      characters: characters,
      readingMinutes: readingMinutes,
      unitsLabel: 'sections',
      unitsCount: w.sections.length,
      annotationsCount: w.comments.length,
    );
  }
  if (doc.format == DocFormat.excel && doc.excelData != null) {
    final e = doc.excelData!;
    return DocumentStats(
      words: words,
      characters: characters,
      readingMinutes: readingMinutes,
      unitsLabel: 'rows',
      unitsCount: e.rows.length,
      annotationsCount: e.sheets?.length ?? 1,
    );
  }
  final slides = doc.pptData?.slides.length ?? 0;
  return DocumentStats(
    words: words,
    characters: characters,
    readingMinutes: readingMinutes,
    unitsLabel: 'slides',
    unitsCount: slides,
    annotationsCount: doc.pptData?.inkStrokes.keys.length ?? 0,
  );
}
