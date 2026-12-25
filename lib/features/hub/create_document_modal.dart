import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/doc_format.dart';
import '../../core/models/drive_source.dart';
import '../../core/models/excel_models.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/pdf_models.dart';
import '../../core/models/ppt_models.dart';
import '../../core/models/word_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../generated/locale_keys.g.dart';

/// Port of `Fily-web/src/components/CreateDocumentModal.tsx`.
///
/// Builds exact blank or template [FilyDocument] payloads for PDF, Word,
/// Excel, and PPT, and bridges to the device file picker / converter / ZIP
/// actions.
class CreateDocumentModal extends StatefulWidget {
  const CreateDocumentModal({
    super.key,
    required this.onClose,
    required this.onCreate,
    this.onPickImportFiles,
    this.onOpenImagesToPdf,
    this.onOpenZipExtractor,
  });

  final VoidCallback onClose;
  final ValueChanged<FilyDocument> onCreate;
  final Future<void> Function()? onPickImportFiles;
  final VoidCallback? onOpenImagesToPdf;
  final VoidCallback? onOpenZipExtractor;

  @override
  State<CreateDocumentModal> createState() => _CreateDocumentModalState();
}

enum _TemplateMode { standard, template }

class _CreateDocumentModalState extends State<CreateDocumentModal> {
  DocFormat _format = DocFormat.pdf;
  _TemplateMode _templateMode = _TemplateMode.standard;
  final _titleController = TextEditingController();
  bool _isImporting = false;
  String? _importError;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  static String _extOf(DocFormat f) => switch (f) {
        DocFormat.pdf => '.pdf',
        DocFormat.word => '.docx',
        DocFormat.excel => '.xlsx',
        DocFormat.ppt => '.pptx',
      };

  static String _fallbackTitle(DocFormat f, _TemplateMode mode) {
    if (mode == _TemplateMode.template) {
      return switch (f) {
        DocFormat.pdf => 'Service_Agreement_Template',
        DocFormat.word => 'Project_Proposal_Template',
        DocFormat.excel => 'Monthly_Budget_Tracker',
        DocFormat.ppt => 'Quarterly_Pitch_Deck',
      };
    }
    return 'Untitled_${f.name.toUpperCase()}';
  }

  void _handleCreate() {
    final ms = DateTime.now().millisecondsSinceEpoch;
    final rawName = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : _fallbackTitle(_format, _templateMode);
    final ext = _extOf(_format);
    final finalName = rawName.endsWith(ext) ? rawName : '$rawName$ext';
    final isTpl = _templateMode == _TemplateMode.template;

    final metaExtra = switch (_format) {
      DocFormat.pdf => '2 pages',
      DocFormat.word => isTpl ? '3 sections' : '1 section',
      DocFormat.excel => 'Sheet 1 Active',
      DocFormat.ppt => isTpl ? '3 slides' : '2 slides',
    };

    final doc = FilyDocument(
      id: 'doc-$ms',
      name: finalName,
      format: _format,
      sizeLabel: '240 KB',
      editedLabel: 'Just now',
      metaExtra: metaExtra,
      pinned: false,
      drive: DriveSource.local,
      pdfData: _format == DocFormat.pdf
          ? _buildPdfData(finalName, isTpl)
          : null,
      wordData: _format == DocFormat.word
          ? _buildWordData(rawName, isTpl, ms)
          : null,
      excelData:
          _format == DocFormat.excel ? _buildExcelData(isTpl) : null,
      pptData: _format == DocFormat.ppt
          ? _buildPptData(rawName, isTpl, ms)
          : null,
    );
    widget.onCreate(doc);
  }

  PdfData _buildPdfData(String finalName, bool isTpl) {
    final base = finalName.toLowerCase().endsWith('.pdf')
        ? finalName.substring(0, finalName.length - 4)
        : finalName;
    final headerLeft = base.toUpperCase();
    return PdfData(
      totalPages: 2,
      currentPage: 1,
      signed: false,
      needsCounterSign: true,
      pages: [
        PdfPageContent(
          pageNumber: 1,
          headerLeft: headerLeft,
          headerRight: 'DOC-2026',
          sections: isTpl
              ? const [
                  PdfPageSection(
                    heading: '1. PARTIES & EFFECTIVE DATE',
                    body:
                        'This Service Agreement is entered into as of the effective date below between Provider and Client under mutually agreed deliverables and confidentiality protections.',
                  ),
                  PdfPageSection(
                    heading: '2. DELIVERABLES & TIMELINE',
                    body:
                        'All deliverables undergo review within 5 business days. Revisions are tracked inside Fily before final sign-off.',
                  ),
                ]
              : const [
                  PdfPageSection(
                    heading: 'SECTION 1. DOCUMENT OVERVIEW',
                    body:
                        'Click Annotate or Sign & Fill to add highlights, sticky notes, freehand ink, stamps, or verified electronic signatures to this document.',
                  ),
                ],
        ),
        PdfPageContent(
          pageNumber: 2,
          headerLeft: headerLeft,
          headerRight: 'DOC-2026',
          sections: const [
            PdfPageSection(
              heading: 'SECTION 2. APPROVAL & EXECUTION',
              body:
                  'Authorized signers may place an electronic signature block below before exporting.',
            ),
          ],
        ),
      ],
    );
  }

  WordData _buildWordData(String rawName, bool isTpl, int ms) {
    final title = rawName.toLowerCase().endsWith('.docx')
        ? rawName.substring(0, rawName.length - 5)
        : rawName;
    return WordData(
      title: title,
      subtitle: isTpl
          ? 'Structured Proposal Template · Ready to edit'
          : 'Created in Fily Word Editor · Just now',
      sections: isTpl
          ? [
              WordSection(
                id: 'sec-$ms-1',
                heading: '1. Executive Summary',
                body:
                    'Outline the core objective, expected outcomes, and target milestones in concise paragraphs.',
              ),
              WordSection(
                id: 'sec-$ms-2',
                heading: '2. Scope & Deliverables',
                body:
                    '• Phase 1: Discovery & architecture planning\n• Phase 2: Execution & verification\n• Phase 3: Handover & documentation',
              ),
              WordSection(
                id: 'sec-$ms-3',
                heading: '3. Next Steps',
                body:
                    'Approve timeline and assign owners before exporting to PDF or DOCX.',
              ),
            ]
          : [
              WordSection(
                id: 'sec-$ms',
                heading: '1. Overview',
                body:
                    'Start typing or editing your document sections here. Add review comments in the side panel or export directly.',
              ),
            ],
      comments: const [],
    );
  }

  ExcelData _buildExcelData(bool isTpl) {
    if (isTpl) {
      return const ExcelData(
        activeSheet: 'Budget 2026',
        columns: ['Category', 'Planned', 'Actual', 'Variance'],
        rows: [
          ['Infrastructure', '1200', '1140', '=B1-C1'],
          ['Design & Research', '850', '790', '=B2-C2'],
          ['Operations', '600', '620', '=B3-C3'],
          ['Marketing', '950', '880', '=B4-C4'],
          ['Totals', '=SUM(B1:B4)', '=SUM(C1:C4)', '=SUM(D1:D4)'],
        ],
      );
    }
    return const ExcelData(
      activeSheet: 'Sheet 1',
      columns: ['Item', 'Qty', 'Unit Price', 'Total'],
      rows: [
        ['Design License', '4', '120', '=B1*C1'],
        ['Cloud Storage', '12', '45', '=B2*C2'],
        ['Grand Total', '', '', '=SUM(D1:D2)'],
      ],
    );
  }

  PptData _buildPptData(String rawName, bool isTpl, int ms) {
    final title = rawName.toLowerCase().endsWith('.pptx')
        ? rawName.substring(0, rawName.length - 5)
        : rawName;
    final slides = <PresentationSlide>[
      PresentationSlide(
        id: 'slide-$ms-1',
        slideNumber: 1,
        layout: SlideLayoutKind.cover,
        kicker: 'FILY PRESENTATION',
        title: title,
        subtitle: 'Editable slide deck created in Fily Studio',
        footerLeft: 'Created Today',
        footerRight: 'Draft',
        speakerNotes:
            'Introduce the presentation objectives and walk through key highlights.',
        themeVariant: SlideThemeVariant.indigo,
      ),
      PresentationSlide(
        id: 'slide-$ms-2',
        slideNumber: 2,
        layout: SlideLayoutKind.metrics,
        kicker: 'KEY METRICS',
        title: 'Quarterly Performance Summary',
        metrics: const [
          SlideMetric(label: 'Adoption', value: '94%', delta: '+12% MoM'),
          SlideMetric(
            label: 'Docs Processed',
            value: '18.2K',
            delta: '+28% QoQ',
          ),
          SlideMetric(
            label: 'CSAT Score',
            value: '4.9/5',
            delta: 'Verified',
            accent: true,
          ),
        ],
        footerLeft: 'Fily Deck Builder',
        footerRight: 'Slide 2',
        speakerNotes: 'Highlight adoption and user satisfaction metrics.',
        themeVariant: SlideThemeVariant.slate,
      ),
      if (isTpl)
        PresentationSlide(
          id: 'slide-$ms-3',
          slideNumber: 3,
          layout: SlideLayoutKind.bullets,
          kicker: 'ROADMAP',
          title: 'Next Quarter Priorities',
          bullets: const [
            'Expand automated format conversion workflows',
            'Deliver real-time review & signature sign-off',
            'Standardize bilingual RTL & LTR templates',
          ],
          footerLeft: 'Fily Deck Builder',
          footerRight: 'Slide 3',
          speakerNotes: 'Walk stakeholders through upcoming milestones.',
          themeVariant: SlideThemeVariant.indigo,
        ),
    ];
    return PptData(
      themeName: 'Modern Pitch',
      aspectRatio: '16:9 HD',
      currentSlide: 1,
      slides: slides,
      inkStrokes: const {},
    );
  }

  Future<void> _handleImport() async {
    final cb = widget.onPickImportFiles;
    if (cb == null) return;
    setState(() {
      _isImporting = true;
      _importError = null;
    });
    try {
      await cb();
      if (mounted) widget.onClose();
    } catch (e) {
      if (mounted) {
        setState(() {
          _importError = e.toString();
        });
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ext = _extOf(_format);

    return PopScope(
      canPop: !_isImporting,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (!_isImporting) widget.onClose();
          },
        },
        child: Focus(
          autofocus: true,
          child: Dialog(
            backgroundColor: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            LocaleKeys.create_modalTitle.tr(),
                            style: FilyTypography.headline(
                              context,
                              size: 18,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: LocaleKeys.common_close.tr(),
                          onPressed: _isImporting ? null : widget.onClose,
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 2x2 Format Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.1,
                      children: [
                        _FormatOptionCard(
                          format: DocFormat.pdf,
                          selected: _format == DocFormat.pdf,
                          icon: Icons.picture_as_pdf_outlined,
                          label: LocaleKeys.create_blankPdf.tr(),
                          desc: LocaleKeys.create_pdfDesc.tr(),
                          onTap: () => setState(() => _format = DocFormat.pdf),
                        ),
                        _FormatOptionCard(
                          format: DocFormat.word,
                          selected: _format == DocFormat.word,
                          icon: Icons.description_outlined,
                          label: LocaleKeys.create_blankWord.tr(),
                          desc: LocaleKeys.create_wordDesc.tr(),
                          onTap: () => setState(() => _format = DocFormat.word),
                        ),
                        _FormatOptionCard(
                          format: DocFormat.excel,
                          selected: _format == DocFormat.excel,
                          icon: Icons.table_chart_outlined,
                          label: LocaleKeys.create_blankExcel.tr(),
                          desc: LocaleKeys.create_excelDesc.tr(),
                          onTap: () =>
                              setState(() => _format = DocFormat.excel),
                        ),
                        _FormatOptionCard(
                          format: DocFormat.ppt,
                          selected: _format == DocFormat.ppt,
                          icon: Icons.slideshow_outlined,
                          label: LocaleKeys.create_blankPpt.tr(),
                          desc: LocaleKeys.create_pptDesc.tr(),
                          onTap: () => setState(() => _format = DocFormat.ppt),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Starting content toggle
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 15,
                          color: FilyColors.accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            LocaleKeys.create_startingContent.tr(),
                            style: FilyTypography.label(
                              context,
                              size: 12,
                              weight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        _TogglePill(
                          label: LocaleKeys.create_blank.tr(),
                          active: _templateMode == _TemplateMode.standard,
                          onTap: () => setState(
                            () => _templateMode = _TemplateMode.standard,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _TogglePill(
                          label: LocaleKeys.create_proTemplate.tr(),
                          active: _templateMode == _TemplateMode.template,
                          onTap: () => setState(
                            () => _templateMode = _TemplateMode.template,
                          ),
                        ),
                      ],
                    ),

                    if (_templateMode == _TemplateMode.template) ...[
                      const SizedBox(height: 10),
                      _TemplatePreviewPanel(
                        format: _format,
                        title: _titleController.text.trim(),
                      ),
                    ],

                    const SizedBox(height: 14),

                    // Name input
                    Text(
                      LocaleKeys.create_documentName.tr(),
                      style: FilyTypography.label(
                        context,
                        size: 12,
                        weight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _titleController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Service_Contract_2026$ext',
                        filled: true,
                        fillColor: scheme.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: scheme.outline),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Primary create button
                    SizedBox(
                      height: 44,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: FilyColors.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isImporting ? null : _handleCreate,
                        child: Text(
                          LocaleKeys.create_createAndOpen.tr(),
                          style: FilyTypography.label(
                            context,
                            size: 14,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // Divider + import actions
                    if (widget.onPickImportFiles != null ||
                        widget.onOpenZipExtractor != null ||
                        widget.onOpenImagesToPdf != null) ...[
                      const SizedBox(height: 14),
                      Divider(color: scheme.outlineVariant),
                      const SizedBox(height: 10),
                      if (widget.onPickImportFiles != null)
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: scheme.surfaceContainer,
                              side: BorderSide(color: scheme.outline),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _isImporting ? null : _handleImport,
                            icon: _isImporting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.upload_file_rounded,
                                    size: 18,
                                    color: FilyColors.accent,
                                  ),
                            label: Text(
                              _isImporting
                                  ? LocaleKeys.create_readingFile.tr()
                                  : LocaleKeys.create_importButton.tr(),
                              overflow: TextOverflow.ellipsis,
                              style: FilyTypography.label(
                                context,
                                size: 12,
                                weight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      if (widget.onOpenZipExtractor != null) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: scheme.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              widget.onClose();
                              widget.onOpenZipExtractor!();
                            },
                            icon: const Icon(
                              Icons.folder_zip_outlined,
                              size: 18,
                              color: FilyColors.warning,
                            ),
                            label: Text(
                              LocaleKeys.create_openZip.tr(),
                              overflow: TextOverflow.ellipsis,
                              style: FilyTypography.label(
                                context,
                                size: 12,
                                weight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (widget.onOpenImagesToPdf != null) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: scheme.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              widget.onClose();
                              widget.onOpenImagesToPdf!();
                            },
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 18,
                              color: FilyColors.accent,
                            ),
                            label: Text(
                              LocaleKeys.create_imagesToPdf.tr(),
                              overflow: TextOverflow.ellipsis,
                              style: FilyTypography.label(
                                context,
                                size: 12,
                                weight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (_importError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _importError!,
                          style: FilyTypography.label(
                            context,
                            size: 12,
                            weight: FontWeight.w500,
                            color: FilyColors.docPdf,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormatOptionCard extends StatelessWidget {
  const _FormatOptionCard({
    required this.format,
    required this.selected,
    required this.icon,
    required this.label,
    required this.desc,
    required this.onTap,
  });

  final DocFormat format;
  final bool selected;
  final IconData icon;
  final String label;
  final String desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, container) = FilyColors.docFormatColors[format.name]!;
    return Material(
      color: selected
          ? container.withValues(alpha: 0.65)
          : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : scheme.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? color : scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FilyTypography.label(
                  context,
                  size: 12,
                  color: selected ? color : scheme.onSurface,
                ),
              ),
              Text(
                desc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FilyTypography.body(
                  context,
                  size: 10.5,
                  color: (selected ? color : scheme.onSurfaceVariant)
                      .withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: active ? FilyColors.accent : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? FilyColors.accent : scheme.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: FilyTypography.label(
              context,
              size: 11,
              weight: FontWeight.w600,
              color: active ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _TemplatePreviewPanel extends StatelessWidget {
  const _TemplatePreviewPanel({
    required this.format,
    required this.title,
  });

  final DocFormat format;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final caption = switch (format) {
      DocFormat.pdf => 'Service Agreement · 2 pages',
      DocFormat.word => 'Project Proposal · 3 sections',
      DocFormat.excel => 'Budget 2026 · 5 rows · Formulas',
      DocFormat.ppt => 'Quarterly Pitch · 3 slides',
    };
    final pdfHeader =
        (title.isNotEmpty ? title : 'Service_Agreement_Template')
            .replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')
            .toUpperCase();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: 14,
                color: FilyColors.accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  LocaleKeys.create_templatePreview.tr(),
                  style: FilyTypography.label(
                    context,
                    size: 12,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                caption,
                style: FilyTypography.body(
                  context,
                  size: 10.5,
                  color: scheme.onSurfaceVariant,
                  tabular: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: switch (format) {
                DocFormat.pdf => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              pdfHeader,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          const Text(
                            'DOC-2026',
                            style: TextStyle(
                              fontSize: 9,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '1. PARTIES & EFFECTIVE DATE\n2. DELIVERABLES & TIMELINE',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Page 2 · Approval & Electronic Signature Block',
                        style: TextStyle(
                          fontSize: 9,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                DocFormat.word => const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Project Proposal Template',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: FilyColors.docWord,
                        ),
                      ),
                      Text(
                        'Structured Proposal Template · Ready to edit',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '1. Executive Summary\n2. Scope & Deliverables\n3. Next Steps',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                DocFormat.excel => const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category · Planned · Actual · Variance',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: FilyColors.docExcel,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Infrastructure   1200   1140   =B1-C1\nDesign & Research 850    790   =B2-C2\nTotals          =SUM   =SUM   =SUM',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                DocFormat.ppt => Row(
                    children: [
                      Expanded(
                        child: _MiniSlide(
                          color: const Color(0xFF1E1B4B),
                          title: 'SLIDE 1 · TITLE',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MiniSlide(
                          color: const Color(0xFF0F172A),
                          title: 'SLIDE 2 · METRICS',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MiniSlide(
                          color: const Color(0xFF312E81),
                          title: 'SLIDE 3 · ROADMAP',
                        ),
                      ),
                    ],
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSlide extends StatelessWidget {
  const _MiniSlide({required this.color, required this.title});

  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
