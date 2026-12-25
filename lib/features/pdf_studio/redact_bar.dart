import 'package:flutter/material.dart';

import '../../core/security/redaction_presets.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';

/// Redaction toolbar shown inside PDF Studio when the user enables Redact mode.
/// Provides the 5 regex presets, keyword search (current page / all pages),
/// pending counter warning banner, and permanent apply action.
class RedactBar extends StatefulWidget {
  const RedactBar({
    super.key,
    required this.pendingRedactions,
    required this.redactionsApplied,
    required this.onStagePreset,
    required this.onStageKeyword,
    required this.onApplyPermanently,
    required this.onClose,
  });

  final int pendingRedactions;
  final bool redactionsApplied;
  final void Function(RedactionPreset preset, {required bool allPages})
      onStagePreset;
  final void Function(String keyword, {required bool allPages})
      onStageKeyword;
  final VoidCallback onApplyPermanently;
  final VoidCallback onClose;

  @override
  State<RedactBar> createState() => _RedactBarState();
}

class _RedactBarState extends State<RedactBar> {
  final _keywordController = TextEditingController();
  bool _allPages = true;

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.visibility_off_outlined,
                  size: 18, color: FilyColors.docPdf),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Search & Redact',
                  style: FilyTypography.label(context, size: 13),
                ),
              ),
              FilterChip(
                label: Text(_allPages ? 'All pages' : 'Current page'),
                selected: _allPages,
                onSelected: (v) => setState(() => _allPages = v),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: widget.onClose,
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final preset in RedactionPresets.all) ...[
                  ActionChip(
                    avatar: const Icon(Icons.auto_fix_high, size: 14),
                    label: Text(preset.label),
                    onPressed: () =>
                        widget.onStagePreset(preset, allPages: _allPages),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _keywordController,
                  decoration: InputDecoration(
                    hintText: 'Keyword to redact...',
                    isDense: true,
                    filled: true,
                    fillColor: scheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  final kw = _keywordController.text.trim();
                  if (kw.isEmpty) return;
                  widget.onStageKeyword(kw, allPages: _allPages);
                  _keywordController.clear();
                },
                child: const Text('Stage'),
              ),
            ],
          ),
          if (widget.pendingRedactions > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: FilyColors.docPdfContainer,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: FilyColors.docPdf.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: FilyColors.docPdf,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${widget.pendingRedactions} pending redaction(s) — apply permanently to destroy underlying data.',
                      style: FilyTypography.label(
                        context,
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: FilyColors.docPdf,
                        tabular: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: FilyColors.docPdf,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: widget.onApplyPermanently,
                    child: const Text('Apply Permanently'),
                  ),
                ],
              ),
            ),
          ] else if (widget.redactionsApplied) ...[
            const SizedBox(height: 6),
            Text(
              'Redactions permanently applied to this document.',
              style: FilyTypography.label(
                context,
                size: 11.5,
                weight: FontWeight.w600,
                color: FilyColors.success,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
