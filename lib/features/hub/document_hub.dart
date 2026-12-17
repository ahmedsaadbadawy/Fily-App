import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/di/injection.dart';
import '../../core/models/doc_format.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/workspace_models.dart';
import '../../core/storage/settings_store.dart';
import '../../core/storage/workspace_store.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../generated/locale_keys.g.dart';

/// 4-tab shell (plan `document_hub.dart`): documents / quick edit /
/// signatures / tools. Phase 0 stubs — real feature UI arrives in Phase 1.
class DocumentHubView extends StatefulWidget {
  const DocumentHubView({super.key});

  @override
  State<DocumentHubView> createState() => _DocumentHubViewState();
}

class _DocumentHubViewState extends State<DocumentHubView> {
  int _index = 0;

  static const _icons = [
    Icons.folder_open_rounded,
    Icons.edit_note_rounded,
    Icons.draw_rounded,
    Icons.build_rounded,
  ];
  static const _labels = [
    LocaleKeys.hub_documents,
    LocaleKeys.hub_quickEdit,
    LocaleKeys.hub_signatures,
    LocaleKeys.hub_tools,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.hub_title.tr()),
        actions: [
          const _LocaleToggle(),
          IconButton(
            icon: const Icon(Icons.dark_mode_outlined),
            tooltip: LocaleKeys.settings_theme.tr(),
            onPressed: () => sl<SettingsStore>().update(
              (s) => s.theme = s.theme == 'dark' ? 'light' : 'dark',
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          _DocumentsTab(),
          _QuickEditTab(),
          _SignaturesTab(),
          _ToolsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (var i = 0; i < 4; i++)
            NavigationDestination(
              icon: Icon(_icons[i]),
              label: _labels[i].tr(),
            ),
        ],
      ),
    );
  }
}

/// EN/AR pill (top-right) — mirrors the web header language toggle.
class _LocaleToggle extends StatelessWidget {
  const _LocaleToggle();

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.w),
      child: TextButton(
        onPressed: () {
          final next =
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'en'
                  : 'ar';
          sl<SettingsStore>().update((s) => s.lang = next);
          EasyLocalization.of(context)!.setLocale(Locale(next));
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.translate_rounded, size: 14, color: FilyColors.accent),
            SizedBox(width: 4.w),
            Text(arabic ? 'EN' : 'AR',
                style: FilyTypography.label(context, size: 12.sp)),
          ],
        ),
      ),
    );
  }
}

// --- Tab bodies ---------------------------------------------------------------

/// Seeded from the workspace store (INITIAL_DOCUMENTS on first launch).
class _DocumentsTab extends StatelessWidget {
  const _DocumentsTab();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sl<WorkspaceStore>(),
      builder: (context, _) {
        final docs = sl<WorkspaceStore>().documents;
        if (docs.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    LocaleKeys.hub_empty.tr(),
                    style: FilyTypography.title(context, size: 16.sp),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    LocaleKeys.hub_emptyHint.tr(),
                    style: FilyTypography.body(
                      context,
                      size: 13.sp,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          padding: EdgeInsets.all(12.w),
          itemCount: docs.length,
          separatorBuilder: (_, _) => SizedBox(height: 8.h),
          itemBuilder: (context, i) => _DocumentRow(doc: docs[i]),
        );
      },
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({required this.doc});

  final FilyDocument doc;

  IconData get _icon {
    if (doc.format == DocFormat.excel) return Icons.table_chart_outlined;
    if (doc.format == DocFormat.ppt) return Icons.slideshow_outlined;
    if (doc.format == DocFormat.word) return Icons.description_outlined;
    return Icons.picture_as_pdf_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final (color, container) = FilyColors.docFormatColors[doc.format.name]!;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(color: color.withValues(alpha: .15)),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(10.w),
            ),
            child: Icon(_icon, color: color, size: 20.w),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.title(context, size: 14.sp),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${doc.sizeLabel} · ${doc.metaExtra}',
                  style: FilyTypography.body(
                    context,
                    size: 12.sp,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (doc.pinned)
            Icon(Icons.bookmark_rounded, size: 16, color: FilyColors.accent),
        ],
      ),
    );
  }
}

class _QuickEditTab extends StatelessWidget {
  const _QuickEditTab();

  @override
  Widget build(BuildContext context) {
    const rows = [
      (Icons.fingerprint_outlined, LocaleKeys.quickEdit_signNda),
      (Icons.calculate_outlined, LocaleKeys.quickEdit_fixForecast),
      (Icons.edit_document, LocaleKeys.quickEdit_editProposal),
      (Icons.swap_horiz_outlined, LocaleKeys.quickEdit_convert),
      (Icons.archive_outlined, LocaleKeys.quickEdit_inspectZip),
    ];
    return ListView.separated(
      padding: EdgeInsets.all(12.w),
      itemCount: rows.length,
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemBuilder: (context, i) => _StubListTile(
        icon: rows[i].$1,
        label: rows[i].$2.tr(),
      ),
    );
  }
}

class _SignaturesTab extends StatelessWidget {
  const _SignaturesTab();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sl<WorkspaceStore>(),
      builder: (context, _) {
        final signatures = sl<WorkspaceStore>().signatures;
        final scheme = Theme.of(context).colorScheme;
        if (signatures.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Text(
                LocaleKeys.signature_empty.tr(),
                style: FilyTypography.body(
                  context,
                  size: 13.sp,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }
        return ListView.separated(
          padding: EdgeInsets.all(12.w),
          itemCount: signatures.length,
          separatorBuilder: (_, _) => SizedBox(height: 8.h),
          itemBuilder: (context, i) {
            final s = signatures[i];
            return ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.w),
              ),
              tileColor: scheme.surfaceContainerLow,
              leading: const Icon(Icons.draw_outlined),
              title: Text(
                  s.name, style: FilyTypography.title(context, size: 14.sp)),
              subtitle: Text(
                s.style == SignatureStyle.typed
                    ? LocaleKeys.signature_modeType.tr()
                    : LocaleKeys.signature_modeDraw.tr(),
                style: FilyTypography.body(
                  context,
                  size: 12.sp,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ToolsTab extends StatelessWidget {
  const _ToolsTab();

  @override
  Widget build(BuildContext context) {
    const rows = <(IconData, String)>[
      (Icons.picture_as_pdf, LocaleKeys.tools_pdfTools),
      (Icons.swap_horiz, LocaleKeys.tools_convert),
      (Icons.folder_zip, LocaleKeys.tools_zip),
      (Icons.file_download_outlined, LocaleKeys.tools_exportBackup),
      (Icons.file_upload_outlined, LocaleKeys.tools_importBackup),
      (Icons.history, LocaleKeys.tools_activity),
      (Icons.delete_sweep_outlined, LocaleKeys.tools_clearMemory),
    ];
    return ListView.separated(
      padding: EdgeInsets.all(12.w),
      itemCount: rows.length,
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemBuilder: (context, i) => _StubListTile(
        icon: rows[i].$1,
        label: rows[i].$2.tr(),
      ),
    );
  }
}

class _StubListTile extends StatelessWidget {
  const _StubListTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.w)),
      tileColor: scheme.surfaceContainerLow,
      leading: Icon(icon),
      title: Text(label, style: FilyTypography.title(context, size: 14.sp)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {}, // Phase 1: deep-link into the real feature.
    );
  }
}
