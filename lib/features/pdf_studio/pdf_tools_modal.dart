import 'package:flutter/material.dart';

import '../../core/models/fily_document.dart';
import '../../core/pdf/pdf_builder.dart';
import '../../core/pdf/pdf_diff.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';

/// Modal offering Merge (≥2 PDFs), Split/Extract (page range), and Compare
/// (page-by-page text diff).
class PdfToolsModal extends StatefulWidget {
  const PdfToolsModal({
    super.key,
    required this.allPdfs,
    required this.onCreateDoc,
    required this.onLogActivity,
  });

  final List<FilyDocument> allPdfs;
  final ValueChanged<FilyDocument> onCreateDoc;
  final void Function(String detail) onLogActivity;

  @override
  State<PdfToolsModal> createState() => _PdfToolsModalState();
}

enum _ToolTab { merge, split, compare }

class _PdfToolsModalState extends State<PdfToolsModal> {
  _ToolTab _tab = _ToolTab.merge;
  final Set<String> _selectedMergeIds = {};
  String? _splitDocId;
  int _splitStart = 1;
  int _splitEnd = 1;
  String? _compareLeftId;
  String? _compareRightId;
  List<PdfPageDiff>? _diffResults;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.allPdfs.isNotEmpty) {
      _splitDocId = widget.allPdfs.first.id;
      _splitEnd = widget.allPdfs.first.pdfData?.totalPages ?? 1;
      _compareLeftId = widget.allPdfs.first.id;
      _compareRightId = widget.allPdfs.length > 1
          ? widget.allPdfs[1].id
          : widget.allPdfs.first.id;
    }
    if (widget.allPdfs.length >= 2) {
      _selectedMergeIds
        ..add(widget.allPdfs[0].id)
        ..add(widget.allPdfs[1].id);
    }
  }

  void _runMerge() {
    final chosen = widget.allPdfs
        .where((d) => _selectedMergeIds.contains(d.id))
        .toList();
    if (chosen.length < 2) {
      setState(() => _error = 'Select at least 2 PDF documents to merge.');
      return;
    }
    final merged = PdfBuilder.mergeDocuments(chosen);
    widget.onLogActivity(
      'Merged ${chosen.length} PDFs into ${merged.name}',
    );
    Navigator.of(context).pop();
    widget.onCreateDoc(merged);
  }

  void _runSplit() {
    final source =
        widget.allPdfs.where((d) => d.id == _splitDocId).firstOrNull;
    if (source == null) return;
    try {
      final split = PdfBuilder.extractPageRange(
        source,
        startPage: _splitStart,
        endPage: _splitEnd,
      );
      widget.onLogActivity(
        'Extracted pages $_splitStart-$_splitEnd from ${source.name}',
      );
      Navigator.of(context).pop();
      widget.onCreateDoc(split);
    } catch (e) {
      setState(() => _error = '$e');
    }
  }

  void _runCompare() {
    final left =
        widget.allPdfs.where((d) => d.id == _compareLeftId).firstOrNull;
    final right =
        widget.allPdfs.where((d) => d.id == _compareRightId).firstOrNull;
    if (left?.pdfData == null || right?.pdfData == null) return;
    setState(() {
      _error = null;
      _diffResults = PdfDiff.compare(left!.pdfData!, right!.pdfData!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final splitDoc =
        widget.allPdfs.where((d) => d.id == _splitDocId).firstOrNull;
    final maxPages = splitDoc?.pdfData?.totalPages ?? 1;

    return Dialog(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.layers_outlined, color: FilyColors.docPdf),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'PDF Tools',
                      style: FilyTypography.headline(context, size: 18),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedButton<_ToolTab>(
                segments: const [
                  ButtonSegment(value: _ToolTab.merge, label: Text('Merge')),
                  ButtonSegment(value: _ToolTab.split, label: Text('Split')),
                  ButtonSegment(
                    value: _ToolTab.compare,
                    label: Text('Compare'),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() {
                  _tab = s.first;
                  _error = null;
                }),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: switch (_tab) {
                  _ToolTab.merge => ListView(
                      children: [
                        for (final doc in widget.allPdfs)
                          CheckboxListTile(
                            value: _selectedMergeIds.contains(doc.id),
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _selectedMergeIds.add(doc.id);
                                } else {
                                  _selectedMergeIds.remove(doc.id);
                                }
                              });
                            },
                            title: Text(doc.name, maxLines: 1),
                            subtitle: Text(
                              '${doc.pdfData?.totalPages ?? 1} page(s)',
                            ),
                          ),
                      ],
                    ),
                  _ToolTab.split => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _splitDocId,
                          decoration:
                              const InputDecoration(labelText: 'Source PDF'),
                          items: [
                            for (final d in widget.allPdfs)
                              DropdownMenuItem(
                                value: d.id,
                                child: Text(d.name, overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (v) {
                            if (v == null) return;
                            final doc = widget.allPdfs
                                .firstWhere((d) => d.id == v);
                            final total = doc.pdfData?.totalPages ?? 1;
                            setState(() {
                              _splitDocId = v;
                              _splitStart = 1;
                              _splitEnd = total;
                            });
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text('Start page: $_splitStart'),
                            ),
                            Expanded(
                              child: Slider(
                                value: _splitStart.toDouble(),
                                min: 1,
                                max: maxPages.toDouble(),
                                divisions: maxPages > 1 ? maxPages - 1 : 1,
                                onChanged: (v) => setState(() {
                                  _splitStart = v.round();
                                  if (_splitEnd < _splitStart) {
                                    _splitEnd = _splitStart;
                                  }
                                }),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text('End page: $_splitEnd'),
                            ),
                            Expanded(
                              child: Slider(
                                value: _splitEnd.toDouble(),
                                min: _splitStart.toDouble(),
                                max: maxPages.toDouble(),
                                divisions: (maxPages - _splitStart) > 0
                                    ? (maxPages - _splitStart)
                                    : 1,
                                onChanged: (v) =>
                                    setState(() => _splitEnd = v.round()),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  _ToolTab.compare => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _compareLeftId,
                          decoration:
                              const InputDecoration(labelText: 'Left PDF'),
                          items: [
                            for (final d in widget.allPdfs)
                              DropdownMenuItem(
                                value: d.id,
                                child: Text(d.name, overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (v) => setState(() => _compareLeftId = v),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _compareRightId,
                          decoration:
                              const InputDecoration(labelText: 'Right PDF'),
                          items: [
                            for (final d in widget.allPdfs)
                              DropdownMenuItem(
                                value: d.id,
                                child: Text(d.name, overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (v) => setState(() => _compareRightId = v),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: _diffResults == null
                              ? Center(
                                  child: Text(
                                    'Tap Compare to inspect page-by-page changes.',
                                    style: FilyTypography.body(
                                      context,
                                      size: 12.5,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _diffResults!.length,
                                  itemBuilder: (_, i) {
                                    final pageDiff = _diffResults![i];
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: scheme.outlineVariant,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Page ${pageDiff.pageNumber} (+${pageDiff.addedCount} / -${pageDiff.removedCount})',
                                            style: FilyTypography.label(
                                              context,
                                              size: 12,
                                              tabular: true,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          for (final line in pageDiff.lines)
                                            Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              color: switch (line.kind) {
                                                PdfDiffKind.added =>
                                                  const Color(0xFFD1FAE5),
                                                PdfDiffKind.removed =>
                                                  const Color(0xFFFEE2E2),
                                                PdfDiffKind.unchanged =>
                                                  Colors.transparent,
                                              },
                                              child: Text(
                                                '${switch (line.kind) {
                                                  PdfDiffKind.added => '+',
                                                  PdfDiffKind.removed => '-',
                                                  PdfDiffKind.unchanged => ' ',
                                                }} ${line.text}',
                                                style: FilyTypography.mono(
                                                  size: 11,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: FilyTypography.label(
                    context,
                    size: 12,
                    color: FilyColors.docPdf,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: FilyColors.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: switch (_tab) {
                  _ToolTab.merge => _runMerge,
                  _ToolTab.split => _runSplit,
                  _ToolTab.compare => _runCompare,
                },
                child: Text(switch (_tab) {
                  _ToolTab.merge => 'Merge Selected PDFs',
                  _ToolTab.split => 'Extract Page Range',
                  _ToolTab.compare => 'Compare Pages',
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
