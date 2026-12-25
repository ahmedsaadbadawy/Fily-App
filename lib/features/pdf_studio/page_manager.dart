import 'package:flutter/material.dart';

import '../../core/models/pdf_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';

/// Page Manager dialog for adding, duplicating, reordering, and deleting pages.
/// Every mutation delegates to `PageRemap` in the caller so overlays stay
/// atomically remapped.
class PageManagerDialog extends StatelessWidget {
  const PageManagerDialog({
    super.key,
    required this.pdfData,
    required this.onAddBlank,
    required this.onDuplicate,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
    required this.onJumpToPage,
  });

  final PdfData pdfData;
  final VoidCallback onAddBlank;
  final ValueChanged<int> onDuplicate;
  final ValueChanged<int> onMoveUp;
  final ValueChanged<int> onMoveDown;
  final ValueChanged<int> onDelete;
  final ValueChanged<int> onJumpToPage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canDelete = pdfData.pages.length > 1;

    return Dialog(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 560),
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
                      'Page Manager (${pdfData.totalPages})',
                      style: FilyTypography.headline(context, size: 17),
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: FilyColors.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: onAddBlank,
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Add Page'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: pdfData.pages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final page = pdfData.pages[i];
                    final isCurrent = page.pageNumber == pdfData.currentPage;
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? FilyColors.accentSubtle
                            : scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCurrent
                              ? FilyColors.accent
                              : scheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => onJumpToPage(page.pageNumber),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? FilyColors.accent
                                    : scheme.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${page.pageNumber}',
                                style: FilyTypography.label(
                                  context,
                                  size: 13,
                                  color: isCurrent
                                      ? Colors.white
                                      : scheme.onSurface,
                                  tabular: true,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () => onJumpToPage(page.pageNumber),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    page.headerLeft,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        FilyTypography.title(context, size: 13),
                                  ),
                                  Text(
                                    '${page.sections.length} section(s)',
                                    style: FilyTypography.body(
                                      context,
                                      size: 11.5,
                                      color: scheme.onSurfaceVariant,
                                      tabular: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Move up',
                            iconSize: 18,
                            onPressed: i == 0
                                ? null
                                : () => onMoveUp(page.pageNumber),
                            icon: const Icon(Icons.arrow_upward_rounded),
                          ),
                          IconButton(
                            tooltip: 'Move down',
                            iconSize: 18,
                            onPressed: i == pdfData.pages.length - 1
                                ? null
                                : () => onMoveDown(page.pageNumber),
                            icon: const Icon(Icons.arrow_downward_rounded),
                          ),
                          IconButton(
                            tooltip: 'Duplicate',
                            iconSize: 18,
                            onPressed: () => onDuplicate(page.pageNumber),
                            icon: const Icon(Icons.copy_rounded),
                          ),
                          IconButton(
                            tooltip: 'Delete page',
                            iconSize: 18,
                            onPressed: canDelete
                                ? () => onDelete(page.pageNumber)
                                : null,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: canDelete
                                  ? FilyColors.docPdf
                                  : scheme.outline,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
