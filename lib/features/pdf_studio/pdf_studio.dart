import 'package:flutter/material.dart';

import '../../core/di/injection.dart';
import '../../core/doc/page_remap.dart';
import '../../core/localization/meta_localizer.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/pdf_models.dart';
import '../../core/models/workspace_models.dart';
import '../../core/security/redaction_presets.dart';
import '../../core/security/url_sanitizer.dart';
import '../../core/storage/workspace_store.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../core/utils/data_url_cache.dart';
import '../../core/widgets/custom_toast.dart';
import '../hub/signature_pad_modal.dart';
import 'page_manager.dart';
import 'pdf_tools_modal.dart';
import 'redact_bar.dart';

/// Phase 2 flagship PDF Studio with 3 modes: Read, Annotate & Edit, Sign & Fill.
class PdfStudioScreen extends StatefulWidget {
  const PdfStudioScreen({
    super.key,
    required this.doc,
    this.initialIntent,
  });

  final FilyDocument doc;
  final String? initialIntent;

  @override
  State<PdfStudioScreen> createState() => _PdfStudioScreenState();
}

enum _StudioMode { read, annotate, sign }

class _PdfStudioScreenState extends State<PdfStudioScreen> {
  static const int _maxHistory = 50;

  late FilyDocument _doc;
  late PdfData _pdf;
  late _StudioMode _mode;

  final List<PdfData> _undoStack = [];
  final List<PdfData> _redoStack = [];
  final List<String> _stagedKeywords = [];
  final List<RedactionPreset> _stagedPresets = [];

  double _zoom = 1.0;
  int _rotationQuarterTurns = 0;
  bool _showRedactBar = false;
  bool _inkMode = false;
  bool _eraserMode = false;
  List<Offset>? _activeStroke;

  @override
  void initState() {
    super.initState();
    _doc = widget.doc;
    _pdf = widget.doc.pdfData ??
        const PdfData(
          totalPages: 1,
          currentPage: 1,
          signed: false,
          needsCounterSign: false,
          pages: [
            PdfPageContent(
              pageNumber: 1,
              headerLeft: 'DOCUMENT',
              headerRight: 'DOC-2026',
              sections: [
                PdfPageSection(
                  heading: 'Empty PDF',
                  body: 'Use Page Manager or Annotate to add content.',
                ),
              ],
            ),
          ],
        );
    _mode = switch (widget.initialIntent) {
      'sign' => _StudioMode.sign,
      'highlight' || 'text' || 'annotate' => _StudioMode.annotate,
      _ => _StudioMode.read,
    };
  }

  AppLanguage get _lang =>
      Localizations.localeOf(context).languageCode == 'ar'
          ? AppLanguage.ar
          : AppLanguage.en;

  PdfPageContent get _currentPage {
    final idx = (_pdf.currentPage - 1).clamp(0, _pdf.pages.length - 1);
    return _pdf.pages[idx];
  }

  void _commitPdf(PdfData next, {bool pushUndo = true, String? editedLabel}) {
    if (pushUndo) {
      _undoStack.add(_pdf);
      if (_undoStack.length > _maxHistory) {
        _undoStack.removeAt(0);
      }
      _redoStack.clear();
    }
    setState(() {
      _pdf = next;
      _doc = _doc.copyWith(
        pdfData: next,
        metaExtra: '${next.totalPages} ${next.totalPages == 1 ? 'page' : 'pages'}',
        editedLabel: editedLabel ?? 'Edited just now',
      );
    });
    sl<WorkspaceStore>().updateDocument(_doc);
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_pdf);
    final prev = _undoStack.removeLast();
    _commitPdf(prev, pushUndo: false);
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_pdf);
    final next = _redoStack.removeLast();
    _commitPdf(next, pushUndo: false);
  }

  void _goToPage(int pageNumber) {
    final clamped = pageNumber.clamp(1, _pdf.totalPages);
    _commitPdf(_pdf.copyWith(currentPage: clamped), pushUndo: false);
  }

  void _stagePreset(RedactionPreset preset, {required bool allPages}) {
    var count = 0;
    final pages = allPages ? _pdf.pages : [_currentPage];
    for (final page in pages) {
      for (final section in page.sections) {
        count += preset.regex.allMatches(section.heading).length;
        count += preset.regex.allMatches(section.body).length;
      }
    }
    if (count == 0) {
      showToast(
        text: 'No ${preset.label} matches found.',
        state: ToastStates.warning,
      );
      return;
    }
    _stagedPresets.add(preset);
    _commitPdf(
      _pdf.copyWith(pendingRedactions: (_pdf.pendingRedactions ?? 0) + count),
    );
    showToast(
      text: 'Staged $count redaction(s) for ${preset.label}.',
      state: ToastStates.warning,
    );
  }

  void _stageKeyword(String keyword, {required bool allPages}) {
    final reg = RegExp(RegExp.escape(keyword), caseSensitive: false);
    var count = 0;
    final pages = allPages ? _pdf.pages : [_currentPage];
    for (final page in pages) {
      for (final section in page.sections) {
        count += reg.allMatches(section.heading).length;
        count += reg.allMatches(section.body).length;
      }
    }
    if (count == 0) {
      showToast(
        text: 'No matches found for "$keyword".',
        state: ToastStates.warning,
      );
      return;
    }
    _stagedKeywords.add(keyword);
    _commitPdf(
      _pdf.copyWith(pendingRedactions: (_pdf.pendingRedactions ?? 0) + count),
    );
    showToast(
      text: 'Staged $count redaction(s) for "$keyword".',
      state: ToastStates.warning,
    );
  }

  void _applyRedactionsPermanently() {
    final nextPages = _pdf.pages.map((page) {
      final nextSections = page.sections.map((section) {
        var heading = section.heading;
        var body = section.body;
        for (final preset in _stagedPresets) {
          heading = preset.applyTo(heading, '████');
          body = preset.applyTo(body, '████');
        }
        for (final kw in _stagedKeywords) {
          final reg = RegExp(RegExp.escape(kw), caseSensitive: false);
          heading = heading.replaceAll(reg, '████');
          body = body.replaceAll(reg, '████');
        }
        return section.copyWith(heading: heading, body: body);
      }).toList();
      return page.copyWith(
        sections: nextSections,
        redactionBoxes: const [],
      );
    }).toList();

    _stagedPresets.clear();
    _stagedKeywords.clear();
    _undoStack.clear();
    _redoStack.clear();

    _commitPdf(
      _pdf.copyWith(
        pages: nextPages,
        pendingRedactions: 0,
        redactionsApplied: true,
      ),
      pushUndo: false,
      editedLabel: 'Redacted permanently',
    );
    sl<WorkspaceStore>().log(
      action: SessionAction.redact,
      detail: 'Permanently redacted ${_doc.name}',
    );
    showToast(
      text: 'Redactions applied permanently.',
      state: ToastStates.success,
    );
  }

  void _toggleHighlight(int sectionIdx, NoteColor color) {
    final key = '${_currentPage.pageNumber}-$sectionIdx';
    final next = Map<String, List<String>>.from(_pdf.highlights);
    final existing = List<String>.from(next[key] ?? const []);
    if (existing.contains(color.name)) {
      existing.remove(color.name);
    } else {
      existing.add(color.name);
    }
    if (existing.isEmpty) {
      next.remove(key);
    } else {
      next[key] = existing;
    }
    _commitPdf(_pdf.copyWith(highlights: next));
  }

  Future<void> _addTextBox() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Text Box'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter annotation text'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty) return;
    final box = PdfTextBox(
      id: 'tb-${DateTime.now().millisecondsSinceEpoch}',
      page: _currentPage.pageNumber,
      x: 12,
      y: 12,
      text: text,
      color: '#1E293B',
    );
    _commitPdf(_pdf.copyWith(textBoxes: [..._pdf.textBoxes, box]));
  }

  Future<void> _addStamp() async {
    const stamps = ['APPROVED', 'REVIEWED', 'CONFIDENTIAL', 'FINAL'];
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Add Stamp'),
        children: [
          for (final label in stamps)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(label),
              child: Text(
                MetaLocalizer.localizeStampLabel(_lang, label),
                style: FilyTypography.label(context, size: 14),
              ),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    final stamp = PdfStamp(
      id: 'st-${DateTime.now().millisecondsSinceEpoch}',
      page: _currentPage.pageNumber,
      x: 60,
      y: 14,
      label: chosen,
      color: chosen == 'CONFIDENTIAL' ? '#DC2626' : '#15803D',
    );
    _commitPdf(_pdf.copyWith(stamps: [..._pdf.stamps, stamp]));
  }

  Future<void> _addNote() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Sticky Note'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Write a review note...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty) return;
    final note = PdfAnnotationNote(
      id: 'note-${DateTime.now().millisecondsSinceEpoch}',
      page: _currentPage.pageNumber,
      author: 'Guest',
      timestamp: 'Just now',
      text: text,
      color: NoteColor.amber,
    );
    _commitPdf(_pdf.copyWith(notes: [..._pdf.notes, note]));
  }

  void _placeSignature(SavedSignature sig) {
    final placement = PdfSignaturePlacement(
      id: 'sigp-${DateTime.now().millisecondsSinceEpoch}',
      signerName: sig.name,
      role: _pdf.signatures.isEmpty ? 'Primary Signer' : 'Counter-Signer',
      signedAt: sig.createdAt,
      imageDataUrl: sig.dataUrl,
      color: sig.color ?? '#0F172A',
      valid: true,
      page: _currentPage.pageNumber,
      x: 50,
      y: 80,
    );
    _commitPdf(
      _pdf.copyWith(
        signed: true,
        needsCounterSign: false,
        signatures: [..._pdf.signatures, placement],
      ),
    );
    showToast(text: 'Signed as ${sig.name}', state: ToastStates.success);
  }

  void _openPageManager() {
    showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, _) => PageManagerDialog(
          pdfData: _pdf,
          onAddBlank: () {
            _commitPdf(PageRemap.addBlankPage(_pdf));
            Navigator.of(ctx).pop();
          },
          onDuplicate: (p) {
            _commitPdf(PageRemap.duplicatePage(_pdf, p));
            Navigator.of(ctx).pop();
          },
          onMoveUp: (p) {
            _commitPdf(PageRemap.movePageUp(_pdf, p));
            Navigator.of(ctx).pop();
          },
          onMoveDown: (p) {
            _commitPdf(PageRemap.movePageDown(_pdf, p));
            Navigator.of(ctx).pop();
          },
          onDelete: (p) {
            _commitPdf(PageRemap.deletePage(_pdf, p));
            Navigator.of(ctx).pop();
          },
          onJumpToPage: (p) {
            _goToPage(p);
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }

  void _openPdfTools() {
    final allPdfs = sl<WorkspaceStore>()
        .documents
        .where((d) => d.pdfData != null)
        .toList();
    showDialog<void>(
      context: context,
      builder: (_) => PdfToolsModal(
        allPdfs: allPdfs,
        onCreateDoc: (created) {
          sl<WorkspaceStore>().createDocument(created);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => PdfStudioScreen(doc: created),
            ),
          );
        },
        onLogActivity: (detail) => sl<WorkspaceStore>().log(
          action: SessionAction.create,
          detail: detail,
        ),
      ),
    );
  }

  void _showSecurityReport() {
    final report = _pdf.securityReport;
    final urls = _currentPage.externalUrls ?? report?.externalUrls ?? const [];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Security Report',
              style: FilyTypography.headline(context, size: 17),
            ),
            const SizedBox(height: 8),
            Text(
              'Risk: ${report?.riskLevel.name.toUpperCase() ?? 'LOW'} · Mode: ${report?.openMode.name ?? 'safeCopy'}',
              style: FilyTypography.body(context, size: 13),
            ),
            if (urls.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Links on this document',
                style: FilyTypography.label(context, size: 12),
              ),
              for (final url in urls)
                ListTile(
                  dense: true,
                  leading: Icon(
                    UrlSanitizer.isSafeExternalUrl(url)
                        ? Icons.link_rounded
                        : Icons.block_rounded,
                    color: UrlSanitizer.isSafeExternalUrl(url)
                        ? FilyColors.accent
                        : FilyColors.docPdf,
                  ),
                  title: Text(url, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    UrlSanitizer.isSafeExternalUrl(url)
                        ? 'Safe HTTPS link'
                        : 'Blocked unsafe URL',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final page = _currentPage;
    final pageNotes =
        _pdf.notes.where((n) => n.page == page.pageNumber).toList();
    final pageStamps =
        _pdf.stamps.where((s) => s.page == page.pageNumber).toList();
    final pageTextBoxes =
        _pdf.textBoxes.where((t) => t.page == page.pageNumber).toList();
    final pageSigs =
        _pdf.signatures.where((s) => s.page == page.pageNumber).toList();
    final pageStrokes =
        _pdf.strokes.where((s) => s.page == page.pageNumber).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _doc.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: _undoStack.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo_rounded, size: 20),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: _redoStack.isEmpty ? null : _redo,
            icon: const Icon(Icons.redo_rounded, size: 20),
          ),
          IconButton(
            tooltip: 'Search & Redact',
            onPressed: () => setState(() => _showRedactBar = !_showRedactBar),
            icon: Icon(
              Icons.visibility_off_outlined,
              size: 20,
              color: (_pdf.pendingRedactions ?? 0) > 0
                  ? FilyColors.docPdf
                  : null,
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'pages':
                  _openPageManager();
                case 'tools':
                  _openPdfTools();
                case 'security':
                  _showSecurityReport();
                case 'rotate':
                  setState(
                    () => _rotationQuarterTurns = (_rotationQuarterTurns + 1) % 4,
                  );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pages', child: Text('Page Manager')),
              PopupMenuItem(value: 'tools', child: Text('Merge / Split / Diff')),
              PopupMenuItem(value: 'security', child: Text('Security Report')),
              PopupMenuItem(value: 'rotate', child: Text('Rotate 90°')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Mode bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SegmentedButton<_StudioMode>(
              segments: const [
                ButtonSegment(
                  value: _StudioMode.read,
                  icon: Icon(Icons.chrome_reader_mode_outlined, size: 16),
                  label: Text('Read'),
                ),
                ButtonSegment(
                  value: _StudioMode.annotate,
                  icon: Icon(Icons.edit_note_rounded, size: 16),
                  label: Text('Annotate'),
                ),
                ButtonSegment(
                  value: _StudioMode.sign,
                  icon: Icon(Icons.draw_rounded, size: 16),
                  label: Text('Sign & Fill'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() {
                _mode = s.first;
                _inkMode = false;
                _eraserMode = false;
              }),
            ),
          ),

          if (_showRedactBar)
            RedactBar(
              pendingRedactions: _pdf.pendingRedactions ?? 0,
              redactionsApplied: _pdf.redactionsApplied ?? false,
              onStagePreset: _stagePreset,
              onStageKeyword: _stageKeyword,
              onApplyPermanently: _applyRedactionsPermanently,
              onClose: () => setState(() => _showRedactBar = false),
            ),

          // Context toolbar for Annotate / Sign
          if (_mode == _StudioMode.annotate)
            _AnnotateToolbar(
              inkMode: _inkMode,
              eraserMode: _eraserMode,
              onAddTextBox: _addTextBox,
              onAddStamp: _addStamp,
              onAddNote: _addNote,
              onToggleInk: () => setState(() {
                _inkMode = !_inkMode;
                if (_inkMode) _eraserMode = false;
              }),
              onToggleEraser: () => setState(() {
                _eraserMode = !_eraserMode;
                if (_eraserMode) _inkMode = false;
              }),
            ),
          if (_mode == _StudioMode.sign)
            _SignToolbar(
              onPlaceSignature: _placeSignature,
              onCreateNew: () {
                showDialog<void>(
                  context: context,
                  builder: (ctx) => SignaturePadModal(
                    defaultName: 'Guest',
                    onClose: () => Navigator.of(ctx).pop(),
                    onSave: (sig) {
                      sl<WorkspaceStore>().addSignature(sig);
                      Navigator.of(ctx).pop();
                      _placeSignature(sig);
                    },
                  ),
                );
              },
            ),

          // Page canvas (pinch-to-zoom + momentum pan via InteractiveViewer)
          Expanded(
            child: InteractiveViewer(
              panEnabled: !_inkMode,
              scaleEnabled: !_inkMode,
              minScale: 0.75,
              maxScale: 3.0,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Transform.rotate(
                    angle: _rotationQuarterTurns * 1.5707963,
                    child: Transform.scale(
                      scale: _zoom,
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: GestureDetector(
                          onHorizontalDragEnd: !_inkMode
                              ? (details) {
                                  final v = details.primaryVelocity ?? 0;
                                  if (v < -350 &&
                                      _pdf.currentPage < _pdf.totalPages) {
                                    _goToPage(_pdf.currentPage + 1);
                                  } else if (v > 350 && _pdf.currentPage > 1) {
                                    _goToPage(_pdf.currentPage - 1);
                                  }
                                }
                              : null,
                          onPanStart: _inkMode
                            ? (d) {
                                setState(() {
                                  _activeStroke = [d.localPosition];
                                });
                              }
                            : null,
                        onPanUpdate: _inkMode
                            ? (d) {
                                if (_activeStroke == null) return;
                                setState(() {
                                  _activeStroke!.add(d.localPosition);
                                });
                              }
                            : null,
                        onPanEnd: _inkMode
                            ? (_) {
                                final pts = _activeStroke;
                                _activeStroke = null;
                                if (pts == null || pts.length < 2) return;
                                final stroke = PdfStroke(
                                  id: 'ink-${DateTime.now().millisecondsSinceEpoch}',
                                  page: page.pageNumber,
                                  color: '#2563EB',
                                  strokeWidth: 2.5,
                                  points: [
                                    for (final p in pts)
                                      PdfPoint(x: p.dx, y: p.dy),
                                  ],
                                );
                                _commitPdf(
                                  _pdf.copyWith(
                                    strokes: [..._pdf.strokes, stroke],
                                  ),
                                );
                              }
                            : null,
                        onTapDown: _eraserMode
                            ? (_) {
                                if (pageStrokes.isEmpty) return;
                                final last = pageStrokes.last;
                                _commitPdf(
                                  _pdf.copyWith(
                                    strokes: _pdf.strokes
                                        .where((s) => s.id != last.id)
                                        .toList(),
                                  ),
                                );
                              }
                            : null,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: scheme.outlineVariant),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        page.headerLeft,
                                        style: FilyTypography.label(
                                          context,
                                          size: 11,
                                          color: const Color(0xFF475569),
                                        ),
                                      ),
                                      Text(
                                        page.headerRight,
                                        style: FilyTypography.mono(
                                          size: 10.5,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  for (var i = 0;
                                      i < page.sections.length;
                                      i++) ...[
                                    _SectionBlock(
                                      section: page.sections[i],
                                      highlightColors: _pdf.highlights[
                                              '${page.pageNumber}-$i'] ??
                                          const [],
                                      canHighlight:
                                          _mode == _StudioMode.annotate,
                                      onToggleHighlight: (c) =>
                                          _toggleHighlight(i, c),
                                    ),
                                    const SizedBox(height: 14),
                                  ],
                                  if (pageTextBoxes.isNotEmpty) ...[
                                    const Divider(),
                                    for (final tb in pageTextBoxes)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 6),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEFF6FF),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: FilyColors.accent,
                                            ),
                                          ),
                                          child: Text(
                                            tb.text,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                  if (pageStamps.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        for (final st in pageStamps)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: st.label == 'CONFIDENTIAL'
                                                    ? FilyColors.docPdf
                                                    : FilyColors.success,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Text(
                                              MetaLocalizer.localizeStampLabel(
                                                _lang,
                                                st.label,
                                              ),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: st.label == 'CONFIDENTIAL'
                                                    ? FilyColors.docPdf
                                                    : FilyColors.success,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                  if (pageNotes.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    for (final note in pageNotes)
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 6),
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF3C7),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '📝 ${note.text}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF78350F),
                                          ),
                                        ),
                                      ),
                                  ],
                                  if (pageSigs.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    const Divider(),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 8,
                                      children: [
                                        for (final sig in pageSigs)
                                          _PlacedSignatureChip(sig: sig),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        page.footerText ?? 'Fily Offline Studio',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                      Text(
                                        'Page ${page.pageNumber} / ${_pdf.totalPages}',
                                        style: FilyTypography.mono(
                                          size: 10.5,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: RepaintBoundary(
                                    child: CustomPaint(
                                      painter: _InkOverlayPainter(
                                        strokes: pageStrokes,
                                        activePoints: _activeStroke,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ),
            ),
          ),

          // Bottom page & zoom bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: _pdf.currentPage > 1
                      ? () => _goToPage(_pdf.currentPage - 1)
                      : null,
                ),
                Text(
                  '${_pdf.currentPage} / ${_pdf.totalPages}',
                  style: FilyTypography.label(
                    context,
                    size: 12.5,
                    tabular: true,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: _pdf.currentPage < _pdf.totalPages
                      ? () => _goToPage(_pdf.currentPage + 1)
                      : null,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.zoom_out_rounded, size: 20),
                  onPressed: _zoom > 0.75
                      ? () => setState(() => _zoom = (_zoom - 0.15).clamp(0.75, 2.0))
                      : null,
                ),
                Text(
                  '${(_zoom * 100).round()}%',
                  style: FilyTypography.mono(size: 11.5),
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_in_rounded, size: 20),
                  onPressed: _zoom < 2.0
                      ? () => setState(() => _zoom = (_zoom + 0.15).clamp(0.75, 2.0))
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnotateToolbar extends StatelessWidget {
  const _AnnotateToolbar({
    required this.inkMode,
    required this.eraserMode,
    required this.onAddTextBox,
    required this.onAddStamp,
    required this.onAddNote,
    required this.onToggleInk,
    required this.onToggleEraser,
  });

  final bool inkMode;
  final bool eraserMode;
  final VoidCallback onAddTextBox;
  final VoidCallback onAddStamp;
  final VoidCallback onAddNote;
  final VoidCallback onToggleInk;
  final VoidCallback onToggleEraser;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          ActionChip(
            avatar: const Icon(Icons.text_fields_rounded, size: 16),
            label: const Text('Text Box'),
            onPressed: onAddTextBox,
          ),
          const SizedBox(width: 6),
          ActionChip(
            avatar: const Icon(Icons.approval_outlined, size: 16),
            label: const Text('Stamp'),
            onPressed: onAddStamp,
          ),
          const SizedBox(width: 6),
          ActionChip(
            avatar: const Icon(Icons.sticky_note_2_outlined, size: 16),
            label: const Text('Note'),
            onPressed: onAddNote,
          ),
          const SizedBox(width: 6),
          FilterChip(
            avatar: const Icon(Icons.gesture_rounded, size: 16),
            label: const Text('Ink'),
            selected: inkMode,
            onSelected: (_) => onToggleInk(),
          ),
          const SizedBox(width: 6),
          FilterChip(
            avatar: const Icon(Icons.cleaning_services_outlined, size: 16),
            label: const Text('Eraser'),
            selected: eraserMode,
            onSelected: (_) => onToggleEraser(),
          ),
        ],
      ),
    );
  }
}

class _SignToolbar extends StatelessWidget {
  const _SignToolbar({
    required this.onPlaceSignature,
    required this.onCreateNew,
  });

  final ValueChanged<SavedSignature> onPlaceSignature;
  final VoidCallback onCreateNew;

  @override
  Widget build(BuildContext context) {
    final signatures = sl<WorkspaceStore>().signatures;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          ActionChip(
            avatar: const Icon(Icons.add_rounded, size: 16),
            label: const Text('New Signature'),
            onPressed: onCreateNew,
          ),
          const SizedBox(width: 8),
          for (final sig in signatures) ...[
            ActionChip(
              avatar: const Icon(Icons.draw_rounded, size: 15),
              label: Text(sig.name),
              onPressed: () => onPlaceSignature(sig),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({
    required this.section,
    required this.highlightColors,
    required this.canHighlight,
    required this.onToggleHighlight,
  });

  final PdfPageSection section;
  final List<String> highlightColors;
  final bool canHighlight;
  final ValueChanged<NoteColor> onToggleHighlight;

  Color? get _bg {
    if (highlightColors.contains('amber')) return const Color(0xFFFEF3C7);
    if (highlightColors.contains('emerald')) return const Color(0xFFD1FAE5);
    if (highlightColors.contains('blue')) return const Color(0xFFDBEAFE);
    if (highlightColors.contains('red')) return const Color(0xFFFEE2E2);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.heading,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            section.body,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: Color(0xFF334155),
            ),
          ),
          if (canHighlight) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                for (final color in NoteColor.values)
                  GestureDetector(
                    onTap: () => onToggleHighlight(color),
                    child: Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: switch (color) {
                          NoteColor.amber => const Color(0xFFF59E0B),
                          NoteColor.emerald => const Color(0xFF10B981),
                          NoteColor.blue => const Color(0xFF3B82F6),
                          NoteColor.red => const Color(0xFFEF4444),
                        },
                        border: Border.all(
                          color: highlightColors.contains(color.name)
                              ? Colors.black
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PlacedSignatureChip extends StatelessWidget {
  const _PlacedSignatureChip({required this.sig});

  final PdfSignaturePlacement sig;

  @override
  Widget build(BuildContext context) {
    final bytes = DataUrlCache.decode(sig.imageDataUrl);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bytes != null)
            SizedBox(
              height: 36,
              child: Image.memory(bytes, gaplessPlayback: true),
            )
          else
            Text(
              sig.signerName,
              style: FilyTypography.signature(
                size: 24,
                color: const Color(0xFF0F172A),
              ),
            ),
          Text(
            '${sig.role} · ${sig.signedAt}',
            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _InkOverlayPainter extends CustomPainter {
  _InkOverlayPainter({
    required this.strokes,
    required this.activePoints,
  })  : _strokeCount = strokes.length,
        _totalStrokePoints =
            strokes.fold<int>(0, (sum, s) => sum + s.points.length),
        _activeCount = activePoints?.length ?? 0;

  final List<PdfStroke> strokes;
  final List<Offset>? activePoints;
  final int _strokeCount;
  final int _totalStrokePoints;
  final int _activeCount;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.points.length < 2) continue;
      final path = Path()
        ..moveTo(stroke.points.first.x, stroke.points.first.y);
      for (var i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].x, stroke.points[i].y);
      }
      canvas.drawPath(path, paint);
    }

    final active = activePoints;
    if (active != null && active.length >= 2) {
      final path = Path()..moveTo(active.first.dx, active.first.dy);
      for (var i = 1; i < active.length; i++) {
        path.lineTo(active[i].dx, active[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _InkOverlayPainter oldDelegate) =>
      oldDelegate._strokeCount != _strokeCount ||
      oldDelegate._totalStrokePoints != _totalStrokePoints ||
      oldDelegate._activeCount != _activeCount;
}
