import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart' as pw_pdf;
import 'package:pdf/widgets.dart' as pw;

import '../crypto/crypto_workspace.dart';
import '../doc/document_mutations.dart' show normalizeExcelSheets;
import '../doc/ooxml_builder.dart';
import '../excel/formula_engine.dart' show evaluateCell;
import '../excel/xlsx_io.dart';
import '../models/doc_format.dart';
import '../models/drive_source.dart';
import '../models/excel_models.dart';
import '../models/fily_document.dart';
import '../models/pdf_models.dart';
import '../models/ppt_models.dart';
import '../models/word_models.dart';
import '../pdf/pdf_builder.dart';
import '../pdf/pdf_export_options.dart';
import '../pdf/pdf_page_rasterizer.dart';
import '../security/url_sanitizer.dart';

/// Conversion targets (web `ConvertTargetFormat`).
enum ConvertTargetFormat {
  pdf,
  docx,
  xlsx,
  pptx,
  png,
  jpeg,
  webp,
  md,
  txt,
  csv,
  html,
  json,
}

extension ConvertTargetFormatX on ConvertTargetFormat {
  String get extension => switch (this) {
        ConvertTargetFormat.pdf => 'pdf',
        ConvertTargetFormat.docx => 'docx',
        ConvertTargetFormat.xlsx => 'xlsx',
        ConvertTargetFormat.pptx => 'pptx',
        ConvertTargetFormat.png => 'png',
        ConvertTargetFormat.jpeg => 'jpg',
        ConvertTargetFormat.webp => 'webp',
        ConvertTargetFormat.md => 'md',
        ConvertTargetFormat.txt => 'txt',
        ConvertTargetFormat.csv => 'csv',
        ConvertTargetFormat.html => 'html',
        ConvertTargetFormat.json => 'json',
      };

  String get mimeType => switch (this) {
        ConvertTargetFormat.pdf => 'application/pdf',
        ConvertTargetFormat.docx =>
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        ConvertTargetFormat.xlsx =>
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ConvertTargetFormat.pptx =>
          'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        ConvertTargetFormat.png => 'image/png',
        ConvertTargetFormat.jpeg => 'image/jpeg',
        ConvertTargetFormat.webp => 'image/webp',
        ConvertTargetFormat.md => 'text/markdown;charset=utf-8',
        ConvertTargetFormat.txt => 'text/plain;charset=utf-8',
        ConvertTargetFormat.csv => 'text/csv;charset=utf-8',
        ConvertTargetFormat.html => 'text/html;charset=utf-8',
        ConvertTargetFormat.json => 'application/json;charset=utf-8',
      };
}

/// Web `ImagePageSize`.
enum ImagePageSize { fit, a4, letter }

/// Web `ImageAssetInput`.
class ImageAssetInput {
  const ImageAssetInput({
    required this.id,
    required this.name,
    required this.dataUrl,
    required this.width,
    required this.height,
  });

  final String id;
  final String name;
  final String dataUrl;
  final int width;
  final int height;

  Uint8List? get bytes {
    final comma = dataUrl.indexOf(',');
    if (comma < 0 || !dataUrl.substring(0, comma).contains(';base64')) {
      return null;
    }
    try {
      return base64Decode(dataUrl.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }
}

/// One emitted file (web `ConvertedOutputFile`).
class ConvertedOutputFile {
  const ConvertedOutputFile({
    required this.filename,
    required this.bytes,
    required this.sha256,
    required this.format,
  });

  final String filename;
  final Uint8List bytes;
  final String sha256;
  final ConvertTargetFormat format;

  String get ext => format.extension;

  String get metaLabel => '${bytes.length} B · ${format.extension.toUpperCase()}';
}

/// Result of executing a conversion (web `ConvertExecutionResult`).
class ConvertedResult {
  const ConvertedResult({
    this.workspaceDoc,
    required this.files,
    required this.summary,
  });

  final FilyDocument? workspaceDoc;
  final List<ConvertedOutputFile> files;
  final String summary;

  /// Convenience accessors for single-file callers.
  Uint8List get bytes => files.first.bytes;
  String get ext => files.first.ext;
  String get filename => files.first.filename;
  String get metaLabel => files.first.metaLabel;
  String get sha256 => files.first.sha256;
}

/// Options accepted by `executeFormatConversion`.
class ConversionOptions {
  const ConversionOptions({
    this.pageNumbers,
    this.jpegQuality = 0.9,
    this.exportedAt,
  });

  final List<int>? pageNumbers;
  final double jpegQuality;

  /// Fixed timestamp for deterministic JSON snapshots in tests; defaults to
  /// now when omitted.
  final DateTime? exportedAt;
}

/// Fixed archive timestamp used so converter bytes are SHA-256 stable.
final DateTime _fixedTimestamp = DateTime.utc(2026, 1, 1);

String _baseName(String name) {
  final dot = name.lastIndexOf('.');
  final raw = dot > 0 ? name.substring(0, dot) : name;
  final clean = UrlSanitizer.sanitizeFilename(raw, '');
  return clean.isEmpty ? 'fily_document' : clean;
}

String _uniqueId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}';

/// Exact Phase 4 conversion matrix from the execution plan.
List<ConvertTargetFormat> availableConversions(DocFormat source) {
  switch (source) {
    case DocFormat.pdf:
      return const [
        ConvertTargetFormat.docx,
        ConvertTargetFormat.xlsx,
        ConvertTargetFormat.pptx,
        ConvertTargetFormat.png,
        ConvertTargetFormat.jpeg,
        ConvertTargetFormat.webp,
        ConvertTargetFormat.md,
        ConvertTargetFormat.txt,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ];
    case DocFormat.word:
      return const [
        ConvertTargetFormat.pdf,
        ConvertTargetFormat.docx,
        ConvertTargetFormat.pptx,
        ConvertTargetFormat.md,
        ConvertTargetFormat.txt,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ];
    case DocFormat.excel:
      return const [
        ConvertTargetFormat.pdf,
        ConvertTargetFormat.xlsx,
        ConvertTargetFormat.csv,
        ConvertTargetFormat.docx,
        ConvertTargetFormat.md,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ];
    case DocFormat.ppt:
      return const [
        ConvertTargetFormat.pdf,
        ConvertTargetFormat.pptx,
        ConvertTargetFormat.docx,
        ConvertTargetFormat.md,
        ConvertTargetFormat.txt,
        ConvertTargetFormat.html,
        ConvertTargetFormat.json,
      ];
  }
}

bool canOpenFormatInFily(ConvertTargetFormat target) =>
    target == ConvertTargetFormat.pdf ||
    target == ConvertTargetFormat.docx ||
    target == ConvertTargetFormat.xlsx ||
    target == ConvertTargetFormat.pptx;

/* ------------------------ PDF text extraction ------------------------ */

/// Web `extractPdfPageTextBlocks` — respects edits/deletions/redactions and
/// falls back to section headings/bodies.
Map<String, dynamic> extractPdfPageTextBlocks(PdfPageContent page) {
  final items = (page.textItems ?? const <PdfTextItem>[])
      .where((it) => !it.deleted)
      .toList();
  if (items.isNotEmpty) {
    final sorted = [...items]..sort((a, b) {
        final yDiff = a.yPct - b.yPct;
        if (yDiff.abs() > 1.2) return yDiff.compareTo(0);
        return a.dir == TextDir.rtl
            ? (b.xPct - a.xPct).compareTo(0)
            : (a.xPct - b.xPct).compareTo(0);
      });
    final lines = <String>[];
    var currentLine = <String>[];
    var currentY = sorted.first.yPct;
    for (final item in sorted) {
      final rawText =
          item.redacted ? '████████' : (item.editedText ?? item.text);
      if (rawText.trim().isEmpty) continue;
      if ((item.yPct - currentY).abs() > 1.4 && currentLine.isNotEmpty) {
        lines.add(currentLine.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim());
        currentLine = [rawText.trim()];
        currentY = item.yPct;
      } else {
        currentLine.add(rawText.trim());
      }
    }
    if (currentLine.isNotEmpty) {
      lines.add(currentLine.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim());
    }
    final heading = page.sections.isNotEmpty &&
            page.sections.first.heading.isNotEmpty
        ? page.sections.first.heading
        : (page.headerLeft.isNotEmpty
            ? page.headerLeft
            : 'Page ${page.pageNumber}');
    return {
      'heading': heading,
      'lines': lines.where((l) => l.isNotEmpty).toList(),
    };
  }

  final lines = <String>[];
  for (final sec in page.sections) {
    if (sec.heading.trim().isNotEmpty) lines.add(sec.heading.trim());
    for (final part in sec.body.split(RegExp(r'\n+'))) {
      if (part.trim().isNotEmpty) lines.add(part.trim());
    }
  }
  final heading = page.sections.isNotEmpty &&
          page.sections.first.heading.isNotEmpty
      ? page.sections.first.heading
      : (page.headerLeft.isNotEmpty
          ? page.headerLeft
          : 'Page ${page.pageNumber}');
  return {'heading': heading, 'lines': lines};
}

String _extractedHeading(Map<String, dynamic> extracted) =>
    extracted['heading'] as String? ?? '';

List<String> _extractedLines(Map<String, dynamic> extracted) =>
    (extracted['lines'] as List?)?.cast<String>() ?? const <String>[];

/* --------------------------- Format helpers --------------------------- */

String escapeHtml(String input) {
  return input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}

bool _hasArabic(String text) => RegExp(r'[\u0600-\u06FF]').hasMatch(text);

String neutralizeCsvCell(String raw) {
  final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(raw.trimLeft())
      ? "'$raw"
      : raw;
  if (RegExp(r'[",\n\r]').hasMatch(safe)) {
    return '"${safe.replaceAll('"', '""')}"';
  }
  return safe;
}

/// CSV export with UTF-8 BOM + formula-injection neutralization.
String buildCsvStringFromExcel(FilyDocument doc) {
  final excel = doc.excelData;
  if (excel == null) {
    throw StateError('CSV export requires a spreadsheet or converted table.');
  }
  final lines = <String>[
    excel.columns.map(neutralizeCsvCell).join(','),
    ...excel.rows.asMap().entries.map((entry) {
      final rIdx = entry.key;
      final row = entry.value;
      return row.asMap().entries
          .map((c) => neutralizeCsvCell(
              evaluateCell(rIdx, c.key, excel.rows)))
          .join(',');
    }),
  ];
  return '\uFEFF${lines.join('\r\n')}';
}

/* --------------------- Document -> text/markdown/html --------------------- */

String buildMarkdownFromDocument(FilyDocument doc) {
  if (doc.format == DocFormat.word && doc.wordData != null) {
    final word = doc.wordData!;
    return [
      '# ${word.title}',
      if (word.subtitle.isNotEmpty) '_${word.subtitle}_',
      '',
      ...word.sections.expand((s) => ['## ${s.heading}', '', s.body, '']),
      if ((word.footerText ?? '').isNotEmpty) '---\n${word.footerText}',
    ].join('\n');
  }
  if (doc.format == DocFormat.excel && doc.excelData != null) {
    final excel = doc.excelData!;
    final header = '| ${excel.columns.join(' | ')} |';
    final sep = '| ${excel.columns.map((_) => '---').join(' | ')} |';
    final body = excel.rows.asMap().entries.map((entry) {
      final rIdx = entry.key;
      final row = entry.value;
      return '| ${row.asMap().entries.map((c) => evaluateCell(rIdx, c.key, excel.rows)).join(' | ')} |';
    });
    return ['# ${_baseName(doc.name)}', '', header, sep, ...body].join('\n');
  }
  if (doc.format == DocFormat.ppt && doc.pptData != null) {
    final ppt = doc.pptData!;
    return [
      '# ${_baseName(doc.name)}',
      '',
      ...ppt.slides.expand((s) => [
            '## Slide ${s.slideNumber}: ${s.title}',
            if ((s.subtitle ?? '').isNotEmpty) '_${s.subtitle}_',
            ...(s.bullets ?? const <String>[]).map((b) => '- $b'),
            ...(s.metrics ?? const <SlideMetric>[])
                .map((m) => '- **${m.label}**: ${m.value} (${m.delta})'),
            if (s.speakerNotes.isNotEmpty) '> Notes: ${s.speakerNotes}',
            '',
          ]),
    ].join('\n');
  }
  final pdf = doc.pdfData;
  if (pdf == null) return '# ${doc.name}\n';
  return [
    '# ${_baseName(doc.name)}',
    '',
    ...pdf.pages.expand((p) {
      final ext = extractPdfPageTextBlocks(p);
      return [
        '## Page ${p.pageNumber}: ${_extractedHeading(ext)}',
        '',
        ..._extractedLines(ext),
        '',
      ];
    }),
  ].join('\n');
}

String buildPlainTextFromDocument(FilyDocument doc) {
  return buildMarkdownFromDocument(doc)
      .replaceAll(RegExp(r'^#{1,3}\s+', multiLine: true), '')
      .replaceAll(RegExp(r'^>\s+', multiLine: true), '')
      .replaceAll('**', '');
}

String buildSafeHtmlDocument(FilyDocument doc) {
  final title = escapeHtml(_baseName(doc.name));
  final rawSample = buildPlainTextFromDocument(doc);
  final dir = _hasArabic(rawSample) ? 'rtl' : 'ltr';
  var bodyHtml = '';

  if (doc.format == DocFormat.word && doc.wordData != null) {
    final word = doc.wordData!;
    final sections = word.sections
        .map((s) => '<section><h2>${escapeHtml(s.heading)}</h2><p>'
            '${escapeHtml(s.body).replaceAll('\n', '<br/>')}</p></section>')
        .join('\n');
    bodyHtml = '''
      <h1>${escapeHtml(word.title)}</h1>
      ${word.subtitle.isNotEmpty ? '<p class="sub">${escapeHtml(word.subtitle)}</p>' : ''}
      $sections
      ${(word.footerText ?? '').isNotEmpty ? '<footer>${escapeHtml(word.footerText!)}</footer>' : ''}
    ''';
  } else if (doc.format == DocFormat.excel && doc.excelData != null) {
    final excel = doc.excelData!;
    final ths = excel.columns.map((c) => '<th>${escapeHtml(c)}</th>').join();
    final trs = excel.rows.asMap().entries.map((entry) {
      final rIdx = entry.key;
      return '<tr>${entry.value.asMap().entries.map((c) => '<td>${escapeHtml(evaluateCell(rIdx, c.key, excel.rows))}</td>').join()}</tr>';
    }).join();
    bodyHtml =
        '<h1>$title</h1><table><thead><tr>$ths</tr></thead><tbody>$trs</tbody></table>';
  } else if (doc.format == DocFormat.ppt && doc.pptData != null) {
    final slides = doc.pptData!.slides.map((s) {
      final bullets = (s.bullets ?? const <String>[]).isNotEmpty
          ? '<ul>${s.bullets!.map((b) => '<li>${escapeHtml(b)}</li>').join()}</ul>'
          : '';
      return '''<article class="slide">
          <div class="kicker">${escapeHtml(s.kicker)}</div>
          <h2>${escapeHtml(s.title)}</h2>
          ${(s.subtitle ?? '').isNotEmpty ? '<p class="sub">${escapeHtml(s.subtitle!)}</p>' : ''}
          $bullets
          ${s.speakerNotes.isNotEmpty ? '<p class="notes">${escapeHtml(s.speakerNotes)}</p>' : ''}
        </article>''';
    }).join('\n');
    bodyHtml = '<h1>$title</h1>$slides';
  } else if (doc.pdfData != null) {
    final pages = doc.pdfData!.pages.map((p) {
      final ext = extractPdfPageTextBlocks(p);
      final lines = _extractedLines(ext)
          .map((l) => '<p>${escapeHtml(l)}</p>')
          .join();
      return '<section><h2>${escapeHtml(_extractedHeading(ext))}</h2>$lines</section>';
    }).join('\n');
    bodyHtml = '<h1>$title</h1>$pages';
  }

  return '''<!doctype html>
<html lang="${dir == 'rtl' ? 'ar' : 'en'}" dir="$dir">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>$title</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; color: #0f172a; background: #f8fafc; margin: 0; padding: 32px 16px; line-height: 1.65; }
    main { max-width: 820px; margin: 0 auto; background: #ffffff; border: 1px solid #e2e8f0; border-radius: 14px; padding: 36px; }
    h1 { margin-top: 0; font-size: 1.75rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 12px; }
    h2 { font-size: 1.15rem; color: #1d4ed8; margin-top: 24px; }
    .sub { color: #64748b; font-size: 0.92rem; }
    table { width: 100%; border-collapse: collapse; margin-top: 16px; font-size: 0.9rem; }
    th, td { border: 1px solid #cbd5e1; padding: 8px 10px; text-align: start; }
    th { background: #f1f5f9; font-weight: 700; }
    .slide { border: 1px solid #e2e8f0; border-radius: 10px; padding: 18px; margin-bottom: 16px; background: #f8fafc; }
    .kicker { font-size: 0.72rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; color: #2563eb; }
    .notes { font-size: 0.85rem; color: #475569; border-top: 1px dashed #cbd5e1; padding-top: 8px; }
    footer { margin-top: 28px; padding-top: 12px; border-top: 1px solid #e2e8f0; font-size: 0.85rem; color: #64748b; }
  </style>
</head>
<body><main>$bodyHtml</main></body>
</html>''';
}

/* --------------------------- PDF -> other docs --------------------------- */

FilyDocument convertPdfToWordDoc(FilyDocument doc) {
  final pdf = doc.pdfData;
  if (pdf == null) throw StateError('Source document is not a PDF.');
  final sections = pdf.pages.map((page) {
    final extracted = extractPdfPageTextBlocks(page);
    final pageNotes = pdf.notes
        .where((n) => n.page == page.pageNumber)
        .map((n) => '[Note · ${n.author}]: ${n.text}');
    final bodyLines = [..._extractedLines(extracted), ...pageNotes];
    return WordSection(
      id: _uniqueId('sec-conv-${page.pageNumber}'),
      heading: _extractedHeading(extracted).isNotEmpty
          ? _extractedHeading(extracted)
          : 'Page ${page.pageNumber}',
      body: bodyLines.isNotEmpty
          ? bodyLines.join('\n\n')
          : 'Page ${page.pageNumber} content',
    );
  }).toList();
  final cleanBase = _baseName(doc.name);
  return FilyDocument(
    id: _uniqueId('doc-conv-word'),
    name: '$cleanBase.docx',
    format: DocFormat.word,
    sizeLabel: '${(sections.length * 36).clamp(48, 1 << 30)} KB',
    editedLabel: 'Converted from PDF',
    metaExtra:
        '${sections.length} ${sections.length == 1 ? 'section' : 'sections'}',
    drive: DriveSource.local,
    wordData: WordData(
      title: cleanBase,
      subtitle: 'Converted from ${doc.name} · ${pdf.totalPages} pages',
      footerText: 'Converted in Fily Format Studio',
      sourceFormat: WordSourceFormat.docx,
      sections: sections,
      comments: const [],
    ),
  );
}

FilyDocument convertPdfToExcelDoc(FilyDocument doc) {
  final pdf = doc.pdfData;
  if (pdf == null) throw StateError('Source document is not a PDF.');
  final sheets = pdf.pages.map((page) {
    final extracted = extractPdfPageTextBlocks(page);
    final parsedRows = <List<String>>[];
    var maxCols = 2;
    for (final line in _extractedLines(extracted)) {
      final parts = line.contains('|')
          ? line.split('|').map((s) => s.trim()).toList()
          : line.contains('\t')
              ? line.split('\t').map((s) => s.trim()).toList()
              : line.split(RegExp(r'\s{2,}')).map((s) => s.trim()).toList();
      final nonEmpty = parts.where((p) => p.isNotEmpty).toList();
      if (nonEmpty.isNotEmpty) {
        if (nonEmpty.length > maxCols) {
          maxCols = nonEmpty.length.clamp(2, 8);
        }
        parsedRows.add(nonEmpty.take(8).toList());
      }
    }
    final paddedRows = parsedRows.isNotEmpty
        ? parsedRows.map((r) {
            final copy = [...r];
            while (copy.length < maxCols) {
              copy.add('');
            }
            return copy;
          }).toList()
        : [
            [
              for (var i = 0; i < maxCols; i++)
                i == 0 ? _extractedHeading(extracted) : '',
            ],
          ];

    final firstRowLooksLikeHeader = paddedRows.length > 1 &&
        paddedRows.first
            .every((c) => c.isNotEmpty && num.tryParse(c) == null);
    final columns = firstRowLooksLikeHeader
        ? paddedRows.first
        : [
            for (var i = 0; i < maxCols; i++) i == 0 ? 'Content' : 'Field ${i + 1}',
          ];
    final rows = firstRowLooksLikeHeader
        ? paddedRows.sublist(1)
        : paddedRows;

    return ExcelSheet(
      name: 'Page ${page.pageNumber}',
      columns: columns,
      rows: rows,
    );
  }).toList();

  final first = sheets.isNotEmpty
      ? sheets.first
      : const ExcelSheet(
          name: 'Page 1',
          columns: ['Content', 'Notes'],
          rows: [
            ['No structured rows detected', ''],
          ],
        );
  final cleanBase = _baseName(doc.name);
  return FilyDocument(
    id: _uniqueId('doc-conv-xlsx'),
    name: '$cleanBase.xlsx',
    format: DocFormat.excel,
    sizeLabel: '${(sheets.length * 28).clamp(42, 1 << 30)} KB',
    editedLabel: 'Converted from PDF',
    metaExtra: '${sheets.length} ${sheets.length == 1 ? 'sheet' : 'sheets'}',
    drive: DriveSource.local,
    excelData: ExcelData(
      activeSheet: first.name,
      columns: first.columns,
      rows: first.rows,
      sheets: sheets.isEmpty ? [first] : sheets,
    ),
  );
}

FilyDocument convertPdfToPptDoc(FilyDocument doc) {
  final pdf = doc.pdfData;
  if (pdf == null) throw StateError('Source document is not a PDF.');
  const themes = [
    SlideThemeVariant.indigo,
    SlideThemeVariant.slate,
    SlideThemeVariant.emerald,
    SlideThemeVariant.crimson,
  ];
  final slides = pdf.pages.asMap().entries.map((entry) {
    final idx = entry.key;
    final page = entry.value;
    final extracted = extractPdfPageTextBlocks(page);
    final notesText = pdf.notes
        .where((n) => n.page == page.pageNumber)
        .map((n) => '${n.author}: ${n.text}')
        .join(' | ');
    final lines = _extractedLines(extracted);
    return PresentationSlide(
      id: _uniqueId('slide-conv-$idx'),
      slideNumber: idx + 1,
      layout: idx == 0 ? SlideLayoutKind.cover : SlideLayoutKind.bullets,
      kicker: page.headerLeft.isNotEmpty
          ? page.headerLeft
          : 'PAGE ${page.pageNumber}',
      title: _extractedHeading(extracted).isNotEmpty
          ? _extractedHeading(extracted)
          : 'Page ${page.pageNumber}',
      subtitle: idx == 0 ? 'Converted from ${doc.name}' : null,
      bullets: lines.take(6).toList(),
      footerLeft: doc.name,
      footerRight: '${idx + 1} / ${pdf.pages.length}',
      speakerNotes: notesText.isNotEmpty
          ? notesText
          : 'Extracted from page ${page.pageNumber} of ${doc.name}',
      themeVariant: themes[idx % themes.length],
    );
  }).toList();
  final cleanBase = _baseName(doc.name);
  return FilyDocument(
    id: _uniqueId('doc-conv-ppt'),
    name: '$cleanBase.pptx',
    format: DocFormat.ppt,
    sizeLabel: '${(slides.length * 55).clamp(85, 1 << 30)} KB',
    editedLabel: 'Converted from PDF',
    metaExtra: '${slides.length} ${slides.length == 1 ? 'slide' : 'slides'}',
    drive: DriveSource.local,
    pptData: PptData(
      themeName: 'Converted Deck',
      aspectRatio: '16:9 HD',
      currentSlide: 1,
      slides: slides,
      inkStrokes: const {},
    ),
  );
}

/* -------------------------- Office -> Word/PPT -------------------------- */

FilyDocument convertWordToPptDoc(FilyDocument doc) {
  final word = doc.wordData;
  if (word == null) throw StateError('Source document is not a Word document.');
  const themes = [
    SlideThemeVariant.indigo,
    SlideThemeVariant.slate,
    SlideThemeVariant.emerald,
    SlideThemeVariant.crimson,
  ];
  final cover = PresentationSlide(
    id: _uniqueId('slide-w2p-cover'),
    slideNumber: 1,
    layout: SlideLayoutKind.cover,
    kicker: 'FILY PRESENTATION',
    title: word.title.isNotEmpty ? word.title : _baseName(doc.name),
    subtitle:
        word.subtitle.isNotEmpty ? word.subtitle : 'Converted from ${doc.name}',
    footerLeft: (word.footerText ?? '').isNotEmpty
        ? word.footerText!
        : doc.name,
    footerRight: 'Slide 1',
    speakerNotes: 'Opening slide converted from ${doc.name}',
    themeVariant: SlideThemeVariant.indigo,
  );
  final sectionSlides = word.sections.asMap().entries.map((entry) {
    final idx = entry.key;
    final sec = entry.value;
    final rawBullets = sec.body
        .split(RegExp(r'\n+'))
        .map((l) => l.replaceFirst(RegExp(r'^[•\-*\d.]+\s*'), '').trim())
        .where((l) => l.isNotEmpty)
        .take(6)
        .toList();
    return PresentationSlide(
      id: _uniqueId('slide-w2p-$idx'),
      slideNumber: idx + 2,
      layout: SlideLayoutKind.bullets,
      kicker: 'SECTION ${idx + 1}',
      title: sec.heading.isNotEmpty ? sec.heading : 'Section ${idx + 1}',
      bullets: rawBullets.isNotEmpty
          ? rawBullets
          : [
              sec.body.length > 180 ? sec.body.substring(0, 180) : sec.body,
            ],
      footerLeft: word.title.isNotEmpty ? word.title : doc.name,
      footerRight: 'Slide ${idx + 2}',
      speakerNotes: sec.body,
      themeVariant: themes[(idx + 1) % themes.length],
    );
  });
  final slides = [cover, ...sectionSlides];
  final cleanBase = _baseName(doc.name);
  return FilyDocument(
    id: _uniqueId('doc-conv-ppt'),
    name: '$cleanBase.pptx',
    format: DocFormat.ppt,
    sizeLabel: '${(slides.length * 48).clamp(85, 1 << 30)} KB',
    editedLabel: 'Converted from Word',
    metaExtra: '${slides.length} slides',
    drive: DriveSource.local,
    pptData: PptData(
      themeName: 'Document Deck',
      aspectRatio: '16:9 HD',
      currentSlide: 1,
      slides: slides,
      inkStrokes: const {},
    ),
  );
}

FilyDocument convertPptToWordDoc(FilyDocument doc) {
  final ppt = doc.pptData;
  if (ppt == null) throw StateError('Source document is not a presentation.');
  final sections = ppt.slides.asMap().entries.map((entry) {
    final idx = entry.key;
    final slide = entry.value;
    final parts = <String>[];
    if ((slide.subtitle ?? '').isNotEmpty) parts.add(slide.subtitle!);
    if ((slide.bullets ?? const <String>[]).isNotEmpty) {
      parts.add(slide.bullets!.map((b) => '• $b').join('\n'));
    }
    if ((slide.secondaryBullets ?? const <String>[]).isNotEmpty) {
      parts.add(slide.secondaryBullets!.map((b) => '• $b').join('\n'));
    }
    if ((slide.metrics ?? const <SlideMetric>[]).isNotEmpty) {
      parts.add(slide.metrics!
          .map((m) => '${m.label}: ${m.value} (${m.delta})')
          .join('\n'));
    }
    if (slide.speakerNotes.trim().isNotEmpty) {
      parts.add('Speaker Notes: ${slide.speakerNotes.trim()}');
    }
    return WordSection(
      id: _uniqueId('sec-p2w-$idx'),
      heading: '${slide.slideNumber}. ${slide.title}',
      body: parts.isNotEmpty ? parts.join('\n\n') : slide.kicker,
    );
  }).toList();
  final cleanBase = _baseName(doc.name);
  return FilyDocument(
    id: _uniqueId('doc-conv-word'),
    name: '$cleanBase.docx',
    format: DocFormat.word,
    sizeLabel: '${(sections.length * 28).clamp(48, 1 << 30)} KB',
    editedLabel: 'Converted from PPT',
    metaExtra: '${sections.length} sections',
    drive: DriveSource.local,
    wordData: WordData(
      title: cleanBase,
      subtitle: '${ppt.themeName} · ${ppt.slides.length} slides',
      footerText: 'Presentation script exported via Fily',
      sourceFormat: WordSourceFormat.docx,
      sections: sections,
      comments: const [],
    ),
  );
}

FilyDocument convertExcelToWordDoc(FilyDocument doc) {
  final excel = doc.excelData;
  if (excel == null) throw StateError('Source document is not a spreadsheet.');
  final sheets = normalizeExcelSheets(excel);
  final sections = sheets.asMap().entries.map((entry) {
    final idx = entry.key;
    final sheet = entry.value;
    final headerLine = sheet.columns.join(' | ');
    final divider = sheet.columns.map((_) => '---').join(' | ');
    final rowLines = sheet.rows.asMap().entries.map((r) {
      final rIdx = r.key;
      return r.value.asMap().entries
          .map((c) => evaluateCell(rIdx, c.key, sheet.rows))
          .join(' | ');
    });
    return WordSection(
      id: _uniqueId('sec-e2w-$idx'),
      heading: sheet.name,
      body: [headerLine, divider, ...rowLines].join('\n'),
    );
  }).toList();
  final cleanBase = _baseName(doc.name);
  return FilyDocument(
    id: _uniqueId('doc-conv-word'),
    name: '$cleanBase.docx',
    format: DocFormat.word,
    sizeLabel: '${(sections.length * 32).clamp(44, 1 << 30)} KB',
    editedLabel: 'Converted from Excel',
    metaExtra:
        '${sections.length} ${sections.length == 1 ? 'table' : 'tables'}',
    drive: DriveSource.local,
    wordData: WordData(
      title: cleanBase,
      subtitle: 'Spreadsheet report · ${sheets.length} sheets',
      footerText: 'Generated from Fily Spreadsheet',
      sourceFormat: WordSourceFormat.docx,
      sections: sections,
      comments: const [],
    ),
  );
}

/// Builds a PDF-shaped [FilyDocument] from Word/Excel/PPT content (web
/// `convertOfficeDocToPdfDoc`). Snapshots are rendered later by the PDF
/// export/rasterizer path.
FilyDocument convertOfficeDocToPdfDoc(FilyDocument doc) {
  if (doc.format == DocFormat.pdf && doc.pdfData != null) return doc;
  final cleanBase = _baseName(doc.name);
  final pages = <PdfPageContent>[];

  if (doc.format == DocFormat.word && doc.wordData != null) {
    final word = doc.wordData!;
    final sections = word.sections;
    final total = (sections.length / 2).ceil().clamp(1, 1 << 30);
    for (var i = 0; i < (sections.isEmpty ? 1 : sections.length); i += 2) {
      final chunk = i < sections.length
          ? sections.sublist(i, (i + 2).clamp(0, sections.length))
          : const <WordSection>[];
      final pageSections = chunk
          .map((s) => PdfPageSection(heading: s.heading, body: s.body))
          .toList();
      final pageNum = i ~/ 2 + 1;
      pages.add(PdfPageContent(
        pageNumber: pageNum,
        headerLeft: word.title.isNotEmpty ? word.title : cleanBase,
        headerRight: 'PAGE $pageNum',
        footerText: (word.footerText ?? '').isNotEmpty
            ? word.footerText!
            : '$cleanBase · PDF',
        pageWidth: 900,
        pageHeight: 1200,
        sections: pageSections,
      ));
    }
    // `total` computed for parity with web; kept in header/footer semantics.
    assert(total >= 1);
  } else if (doc.format == DocFormat.excel && doc.excelData != null) {
    final sheets = normalizeExcelSheets(doc.excelData!);
    for (var idx = 0; idx < sheets.length; idx++) {
      final sheet = sheets[idx];
      final tableText = [
        sheet.columns.join('  |  '),
        ...sheet.rows.asMap().entries.map((r) {
          final rIdx = r.key;
          return r.value.asMap().entries
              .map((c) => evaluateCell(rIdx, c.key, sheet.rows))
              .join('  |  ');
        }),
      ].join('\n');
      final sec = PdfPageSection(heading: sheet.name, body: tableText);
      pages.add(PdfPageContent(
        pageNumber: idx + 1,
        headerLeft: cleanBase,
        headerRight: sheet.name,
        footerText: '$cleanBase · ${sheet.name}',
        pageWidth: 900,
        pageHeight: 1200,
        sections: [sec],
      ));
    }
  } else if (doc.format == DocFormat.ppt && doc.pptData != null) {
    final ppt = doc.pptData!;
    for (var idx = 0; idx < ppt.slides.length; idx++) {
      final slide = ppt.slides[idx];
      final lines = <String>[];
      if ((slide.subtitle ?? '').isNotEmpty) lines.add(slide.subtitle!);
      if ((slide.bullets ?? const <String>[]).isNotEmpty) {
        lines.addAll(slide.bullets!.map((b) => '• $b'));
      }
      if ((slide.secondaryBullets ?? const <String>[]).isNotEmpty) {
        lines.addAll(slide.secondaryBullets!.map((b) => '• $b'));
      }
      if ((slide.metrics ?? const <SlideMetric>[]).isNotEmpty) {
        lines.addAll(
            slide.metrics!.map((m) => '${m.label}: ${m.value} (${m.delta})'));
      }
      final sec = PdfPageSection(
        heading: slide.title,
        body: lines.isNotEmpty ? lines.join('\n') : slide.kicker,
      );
      pages.add(PdfPageContent(
        pageNumber: idx + 1,
        headerLeft: slide.kicker,
        headerRight: 'SLIDE ${slide.slideNumber}',
        footerText: '${slide.footerLeft} · ${slide.footerRight}',
        pageWidth: 1280,
        pageHeight: 720,
        sections: [sec],
      ));
    }
  }

  return FilyDocument(
    id: _uniqueId('doc-conv-pdf'),
    name: '$cleanBase.pdf',
    format: DocFormat.pdf,
    sizeLabel: '${(pages.length * 110).clamp(90, 1 << 30)} KB',
    editedLabel: 'Converted from ${doc.format.badge}',
    metaExtra: '${pages.length} ${pages.length == 1 ? 'page' : 'pages'}',
    drive: DriveSource.local,
    pdfData: PdfData(
      totalPages: pages.length,
      currentPage: 1,
      signed: false,
      needsCounterSign: false,
      pages: pages,
      notes: const [],
      strokes: const [],
      textBoxes: const [],
      stamps: const [],
      signatures: const [],
      highlights: const {},
      hasBeenScanned: false,
    ),
  );
}

/* --------------------------- Images -> PDF --------------------------- */

Map<String, int> getPageDimensionsForImage(
  int imgWidth,
  int imgHeight,
  ImagePageSize pageSize,
) {
  final landscape = imgWidth > imgHeight;
  if (pageSize == ImagePageSize.a4) {
    return landscape
        ? const {'width': 842, 'height': 595}
        : const {'width': 595, 'height': 842};
  }
  if (pageSize == ImagePageSize.letter) {
    return landscape
        ? const {'width': 792, 'height': 612}
        : const {'width': 612, 'height': 792};
  }
  final baseW = landscape ? 840 : 640;
  final aspectH = (imgHeight / (imgWidth < 1 ? 1 : imgWidth) * baseW).round();
  return {
    'width': baseW,
    'height': aspectH.clamp(240, 1800),
  };
}

FilyDocument convertImagesToPdfDocument(
  List<ImageAssetInput> images, {
  String? outputName,
  ImagePageSize pageSize = ImagePageSize.fit,
  int? marginPx,
}) {
  if (images.isEmpty) {
    throw StateError('Select at least 1 image to convert to PDF.');
  }
  final rawName = (outputName ?? '').trim().isNotEmpty
      ? outputName!.trim()
      : '${_baseName(images.first.name)}_converted';
  final base = rawName.toLowerCase().endsWith('.pdf')
      ? rawName.substring(0, rawName.length - 4)
      : rawName;
  final finalName =
      UrlSanitizer.sanitizeFilename(base, '.pdf');
  final pages = images.asMap().entries.map((entry) {
    final idx = entry.key;
    final asset = entry.value;
    final dims = getPageDimensionsForImage(
      asset.width < 1 ? 1000 : asset.width,
      asset.height < 1 ? 1000 : asset.height,
      pageSize,
    );
    return PdfPageContent(
      pageNumber: idx + 1,
      headerLeft: asset.name,
      headerRight: 'PAGE ${idx + 1}',
      footerText: '${asset.name} · Converted via Fily',
      pageWidth: dims['width']!.toDouble(),
      pageHeight: dims['height']!.toDouble(),
      pageImageDataUrl: asset.dataUrl,
      sections: const [],
      textItems: const [],
    );
  }).toList();

  return FilyDocument(
    id: _uniqueId('doc-imgpdf'),
    name: finalName,
    format: DocFormat.pdf,
    sizeLabel: '${(pages.length * 165).clamp(95, 1 << 30)} KB',
    editedLabel: 'Converted from images',
    metaExtra: '${pages.length} ${pages.length == 1 ? 'page' : 'pages'}',
    drive: DriveSource.local,
    pdfData: PdfData(
      totalPages: pages.length,
      currentPage: 1,
      signed: false,
      needsCounterSign: false,
      pages: pages,
      notes: const [],
      strokes: const [],
      textBoxes: const [],
      stamps: const [],
      signatures: const [],
      highlights: const {},
      hasBeenScanned: false,
    ),
  );
}

/// Builds a clean PDF binary with one image per page (web
/// `buildImagesPdfBinary`).
Future<Uint8List> buildImagesPdfBinary(
  List<ImageAssetInput> images, {
  ImagePageSize pageSize = ImagePageSize.fit,
  int? marginPx,
}) async {
  if (images.isEmpty) throw StateError('No images provided.');
  final margin = marginPx ?? (pageSize == ImagePageSize.fit ? 0 : 28);
  final doc = pw.Document(
    title: '',
    author: '',
    subject: '',
    creator: 'Fily Format Converter',
    producer: '',
    keywords: '',
  );
  for (final asset in images) {
    final dims = getPageDimensionsForImage(
      asset.width < 1 ? 1000 : asset.width,
      asset.height < 1 ? 1000 : asset.height,
      pageSize,
    );
    final bytes = asset.bytes;
    if (bytes == null || bytes.isEmpty) {
      throw StateError('Unsupported or corrupted image: ${asset.name}');
    }
    final format = pw_pdf.PdfPageFormat(
      dims['width']!.toDouble(),
      dims['height']!.toDouble(),
    );
    doc.addPage(
      pw.Page(
        pageFormat: format,
        margin: pw.EdgeInsets.all(margin.toDouble()),
        build: (_) => pw.Center(
          child: pw.Image(
            pw.MemoryImage(bytes),
            fit: pw.BoxFit.contain,
          ),
        ),
      ),
    );
  }
  final bytes = await doc.save();
  return PdfBuilder.canonicalizePdfBytes(bytes);
}

Future<ConvertedResult> convertImagesToPdf(
  List<ImageAssetInput> images, {
  String? outputName,
  ImagePageSize pageSize = ImagePageSize.fit,
  int? marginPx,
}) async {
  final pdfDoc = convertImagesToPdfDocument(
    images,
    outputName: outputName,
    pageSize: pageSize,
  );
  final bytes = await buildImagesPdfBinary(
    images,
    pageSize: pageSize,
    marginPx: marginPx,
  );
  final stem = _baseName(pdfDoc.name);
  return ConvertedResult(
    workspaceDoc: pdfDoc,
    files: [
      ConvertedOutputFile(
        filename: '$stem.pdf',
        bytes: bytes,
        sha256: CryptoWorkspace.computeSha256Hex(bytes),
        format: ConvertTargetFormat.pdf,
      ),
    ],
    summary: 'Converted ${images.length} image(s) -> $stem.pdf',
  );
}

/* --------------------------- Main executor --------------------------- */

Future<ConvertedResult> executeFormatConversion(
  FilyDocument doc,
  ConvertTargetFormat target, {
  ConversionOptions options = const ConversionOptions(),
}) async {
  final stem = _baseName(doc.name);

  ConvertedOutputFile fileFromBytes(
    String filename,
    Uint8List bytes,
    ConvertTargetFormat format,
  ) {
    return ConvertedOutputFile(
      filename: filename,
      bytes: bytes,
      sha256: CryptoWorkspace.computeSha256Hex(bytes),
      format: format,
    );
  }

  ConvertedOutputFile fileFromString(
    String filename,
    String text,
    ConvertTargetFormat format,
  ) {
    return fileFromBytes(filename, Uint8List.fromList(utf8.encode(text)), format);
  }

  ConvertedResult single(
    ConvertedOutputFile file,
    String summary, {
    FilyDocument? workspaceDoc,
  }) {
    return ConvertedResult(
      workspaceDoc: workspaceDoc,
      files: [file],
      summary: summary,
    );
  }

  switch (target) {
    case ConvertTargetFormat.pdf:
      final pdfDoc =
          doc.format == DocFormat.pdf ? doc : convertOfficeDocToPdfDoc(doc);
      final bytes = await PdfBuilder.buildExportBytes(
        pdfDoc.pdfData!,
        docName: pdfDoc.name,
        options: PdfExportOptions(
          mode: PdfExportMode.safeCopy,
          stripMetadata: false,
          pageNumbers: options.pageNumbers,
          jpegQuality: options.jpegQuality,
        ),
      );
      return single(
        fileFromBytes('$stem.pdf', bytes, ConvertTargetFormat.pdf),
        'Converted ${doc.name} -> $stem.pdf',
        workspaceDoc: doc.format == DocFormat.pdf ? null : pdfDoc,
      );

    case ConvertTargetFormat.docx:
      final wordDoc = doc.format == DocFormat.word
          ? doc
          : doc.format == DocFormat.pdf
              ? convertPdfToWordDoc(doc)
              : doc.format == DocFormat.ppt
                  ? convertPptToWordDoc(doc)
                  : convertExcelToWordDoc(doc);
      final word = wordDoc.wordData!;
      final bytes = buildDocxBinary(
        DocxBuildInput(
          title: word.title,
          subtitle: word.subtitle.isEmpty ? null : word.subtitle,
          footerText: word.footerText,
          sections: word.sections,
        ),
        timestamp: _fixedTimestamp,
      );
      return single(
        fileFromBytes('$stem.docx', bytes, ConvertTargetFormat.docx),
        'Converted ${doc.name} -> $stem.docx',
        workspaceDoc: doc.format == DocFormat.word ? null : wordDoc,
      );

    case ConvertTargetFormat.pptx:
      final pptDoc = doc.format == DocFormat.ppt
          ? doc
          : doc.format == DocFormat.pdf
              ? convertPdfToPptDoc(doc)
              : doc.format == DocFormat.word
                  ? convertWordToPptDoc(doc)
                  : convertWordToPptDoc(convertExcelToWordDoc(doc));
      final bytes = buildPptxBinary(
        PptxBuildInput(title: stem, slides: pptDoc.pptData!.slides),
        timestamp: _fixedTimestamp,
      );
      return single(
        fileFromBytes('$stem.pptx', bytes, ConvertTargetFormat.pptx),
        'Converted ${doc.name} -> $stem.pptx',
        workspaceDoc: doc.format == DocFormat.ppt ? null : pptDoc,
      );

    case ConvertTargetFormat.xlsx:
      final excelDoc = doc.format == DocFormat.excel
          ? doc
          : doc.format == DocFormat.pdf
              ? convertPdfToExcelDoc(doc)
              : convertPdfToExcelDoc(convertOfficeDocToPdfDoc(doc));
      final bytes = XlsxIo.export(
        excelDoc.excelData!,
        timestamp: _fixedTimestamp,
      );
      return single(
        fileFromBytes('$stem.xlsx', bytes, ConvertTargetFormat.xlsx),
        'Converted ${doc.name} -> $stem.xlsx',
        workspaceDoc: doc.format == DocFormat.excel ? null : excelDoc,
      );

    case ConvertTargetFormat.png:
    case ConvertTargetFormat.jpeg:
    case ConvertTargetFormat.webp:
      final pdfDoc =
          doc.format == DocFormat.pdf ? doc : convertOfficeDocToPdfDoc(doc);
      final pdf = pdfDoc.pdfData!;
      final pages = options.pageNumbers != null &&
              options.pageNumbers!.isNotEmpty
          ? pdf.pages
              .where((p) => options.pageNumbers!.contains(p.pageNumber))
              .toList()
          : pdf.pages;
      final files = <ConvertedOutputFile>[];
      for (final page in pages) {
        final Uint8List bytes;
        if (target == ConvertTargetFormat.png) {
          bytes = PdfPageRasterizer.renderPagePng(pdf, page);
        } else if (target == ConvertTargetFormat.jpeg) {
          bytes = PdfPageRasterizer.renderPageJpeg(
            pdf,
            page,
            quality: options.jpegQuality,
          );
        } else {
          bytes = PdfPageRasterizer.renderPageWebp(
            pdf,
            page,
            quality: options.jpegQuality,
          );
        }
        files.add(fileFromBytes(
          '${stem}_page${page.pageNumber}.${target.extension}',
          bytes,
          target,
        ));
      }
      return ConvertedResult(
        files: files,
        summary:
            'Rendered ${files.length} ${target.name.toUpperCase()} '
            '${files.length == 1 ? 'image' : 'images'}',
      );

    case ConvertTargetFormat.csv:
      final excelDoc = doc.format == DocFormat.excel
          ? doc
          : doc.format == DocFormat.pdf
              ? convertPdfToExcelDoc(doc)
              : convertPdfToExcelDoc(convertOfficeDocToPdfDoc(doc));
      final csv = buildCsvStringFromExcel(excelDoc);
      return single(
        fileFromString('$stem.csv', csv, ConvertTargetFormat.csv),
        'Converted ${doc.name} -> $stem.csv',
      );

    case ConvertTargetFormat.md:
      return single(
        fileFromString(
          '$stem.md',
          buildMarkdownFromDocument(doc),
          ConvertTargetFormat.md,
        ),
        'Converted ${doc.name} -> $stem.md',
      );

    case ConvertTargetFormat.txt:
      return single(
        fileFromString(
          '$stem.txt',
          buildPlainTextFromDocument(doc),
          ConvertTargetFormat.txt,
        ),
        'Converted ${doc.name} -> $stem.txt',
      );

    case ConvertTargetFormat.html:
      return single(
        fileFromString(
          '$stem.html',
          buildSafeHtmlDocument(doc),
          ConvertTargetFormat.html,
        ),
        'Converted ${doc.name} -> $stem.html',
      );

    case ConvertTargetFormat.json:
      final exportedAt =
          (options.exportedAt ?? DateTime.now().toUtc()).toIso8601String();
      final Map<String, dynamic> content = doc.pdfData?.toJson() ??
          doc.wordData?.toJson() ??
          doc.excelData?.toJson() ??
          doc.pptData?.toJson() ??
          <String, dynamic>{};
      final wrapper = <String, dynamic>{
        'name': doc.name,
        'format': doc.format.name,
        'exportedAt': exportedAt,
        'content': content,
      };
      final safe = CryptoWorkspace.sanitizeJsonValue(wrapper);
      final text = const JsonEncoder.withIndent('  ').convert(safe);
      return single(
        fileFromString('$stem.json', text, ConvertTargetFormat.json),
        'Converted ${doc.name} -> $stem.json',
      );
  }
}
