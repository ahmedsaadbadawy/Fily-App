import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/localization/meta_localizer.dart';
import '../../core/models/doc_format.dart';
import '../../core/models/fily_document.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../generated/locale_keys.g.dart';

/// Phase 1 per-format placeholder opened when tapping any document card or
/// quick-action chip. Full editors land in Phases 2–4.
class DocumentStubScreen extends StatelessWidget {
  const DocumentStubScreen({
    super.key,
    required this.doc,
    this.intent,
  });

  final FilyDocument doc;
  final String? intent;

  IconData get _icon => switch (doc.format) {
        DocFormat.pdf => Icons.picture_as_pdf_outlined,
        DocFormat.word => Icons.description_outlined,
        DocFormat.excel => Icons.table_chart_outlined,
        DocFormat.ppt => Icons.slideshow_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'ar'
        ? AppLanguage.ar
        : AppLanguage.en;
    final (color, container) = FilyColors.docFormatColors[doc.format.name]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          doc.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: container,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(_icon, color: color, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${doc.format.name.toUpperCase()} · ${LocaleKeys.stub_badge.tr()}',
                                style: FilyTypography.label(
                                  context,
                                  size: 10.5,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              doc.name,
                              style: FilyTypography.title(
                                context,
                                size: 16,
                                color: scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    LocaleKeys.stub_body.tr(),
                    style: FilyTypography.body(
                      context,
                      size: 13.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: scheme.outlineVariant),
                  const SizedBox(height: 12),
                  _MetaLine(
                    label: LocaleKeys.common_size.tr(),
                    value: doc.sizeLabel,
                  ),
                  _MetaLine(
                    label: LocaleKeys.stub_edited.tr(),
                    value: MetaLocalizer.localizeDocMeta(lang, doc.editedLabel),
                  ),
                  _MetaLine(
                    label: LocaleKeys.stub_source.tr(),
                    value: MetaLocalizer.localizeDriveName(
                      lang,
                      doc.drive,
                      doc.drive.name,
                    ),
                  ),
                  if (intent != null)
                    _MetaLine(
                      label: LocaleKeys.stub_intent.tr(),
                      value: intent!,
                    ),
                  if (doc.sha256 != null && doc.sha256!.isNotEmpty)
                    _MetaLine(
                      label: LocaleKeys.stub_sha256.tr(),
                      value: doc.sha256!.length > 24
                          ? '${doc.sha256!.substring(0, 24)}…'
                          : doc.sha256!,
                      mono: true,
                    ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 46,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: FilyColors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: Text(LocaleKeys.stub_backToHub.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: FilyTypography.label(
                context,
                size: 12,
                weight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: mono
                  ? FilyTypography.mono(size: 11.5, color: scheme.onSurface)
                  : FilyTypography.body(
                      context,
                      size: 12.5,
                      color: scheme.onSurface,
                      tabular: true,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
