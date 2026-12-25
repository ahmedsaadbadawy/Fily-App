import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/models/ppt_models.dart';
import '../../core/storage/workspace_store.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'filmstrip.dart';
import 'ppt_presenter.dart';
import 'ppt_viewer_cubit.dart';
import 'slide_canvas.dart';
import 'slide_theme.dart';

class PptViewerView extends StatelessWidget {
  final String docId;
  final String? initialIntent;

  const PptViewerView({
    super.key,
    required this.docId,
    this.initialIntent,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PptViewerCubit(
        workspace: sl<WorkspaceStore>(),
        docId: docId,
      ),
      child: _PptViewerScaffold(initialIntent: initialIntent),
    );
  }
}

class _PptViewerScaffold extends StatefulWidget {
  const _PptViewerScaffold({this.initialIntent});

  final String? initialIntent;

  @override
  State<_PptViewerScaffold> createState() => _PptViewerScaffoldState();
}

class _PptViewerScaffoldState extends State<_PptViewerScaffold> {
  @override
  void initState() {
    super.initState();
    if (widget.initialIntent == 'present') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final cubit = context.read<PptViewerCubit>();
        if (cubit.state.pptData?.slides.isNotEmpty ?? false) {
          _openPresenter(cubit);
        }
      });
    }
  }

  void _toast(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: error ? FilyColors.error : FilyColors.slate950,
        ),
      );
  }

  void _openPresenter(PptViewerCubit cubit) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => BlocProvider<PptViewerCubit>.value(
          value: cubit,
          child: const PptPresenterScreen(),
        ),
      ),
    );
  }

  Future<void> _pickOverlayImage(
    PptViewerCubit cubit,
    int slideIndex,
  ) async {
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final ext = file.name.contains('.')
          ? file.name.split('.').last.toLowerCase()
          : 'png';
      final mime = switch (ext) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'gif' => 'image/gif',
        'webp' => 'image/webp',
        'bmp' => 'image/bmp',
        _ => 'image/png',
      };
      cubit.addOverlay(
        slideIndex,
        SlideOverlayKind.image,
        imageDataUrl: 'data:$mime;base64,${base64Encode(bytes)}',
      );
      _toast('Image overlay added');
    } catch (e) {
      _toast('Could not add image: $e', error: true);
    }
  }

  Future<void> _exportPdf(PptViewerCubit cubit) async {
    try {
      var includeNotes = true;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          final scheme = Theme.of(ctx).colorScheme;
          return StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
              title: Text(
                'Export deck as PDF',
                style: FilyTypography.title(ctx, size: 16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Landscape 16:9 PDF with one page per slide. Optionally append dedicated speaker-notes pages.',
                    style: FilyTypography.body(
                      ctx,
                      size: 12.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    value: includeNotes,
                    onChanged: (v) =>
                        setLocal(() => includeNotes = v ?? false),
                    title: Text(
                      'Include speaker notes pages',
                      style: FilyTypography.body(
                        ctx,
                        size: 13,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Export PDF'),
                ),
              ],
            ),
          );
        },
      );
      if (confirmed != true || !mounted) return;
      final bytes = await cubit.exportPdf(includeNotes: includeNotes);
      if (!mounted) return;
      final name = cubit.state.docName.isNotEmpty
          ? cubit.state.docName
          : 'presentation.pdf';
      final base = name.replaceFirst(RegExp(r'\.[^.]+$'), '');
      final saved = await FilePicker.saveFile(
        fileName: '$base.pdf',
        bytes: bytes,
        mimeType: 'application/pdf',
      );
      if (!mounted) return;
      if (saved != null) _toast('Exported $base.pdf');
    } catch (e) {
      _toast('Export failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<PptViewerCubit, PptViewerState>(
      builder: (context, state) {
        final cubit = context.read<PptViewerCubit>();
        final slides = state.pptData?.slides ?? const <PresentationSlide>[];
        final index = slides.isEmpty
            ? 0
            : state.currentSlide.clamp(0, slides.length - 1).toInt();
        final slide = slides.isEmpty ? null : slides[index];
        final palette = SlideTheme.of(slide?.themeVariant);
        final inkCount = slide == null
            ? 0
            : (state.pptData?.inkStrokes[slide.slideNumber.toString()]
                        ?.length ??
                    0);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.docName.isNotEmpty ? state.docName : 'Presentation',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.headline(context, size: 16),
                ),
                Text(
                  slide == null
                      ? 'No slides'
                      : 'Slide ${index + 1} of ${slides.length} · ${_layoutLabel(slide.layout ?? SlideLayoutKind.bullets)}',
                  style: FilyTypography.body(
                    context,
                    size: 11,
                    color: scheme.onSurfaceVariant,
                    tabular: true,
                  ),
                ),
              ],
            ),
            centerTitle: false,
            actions: [
              if (slide != null)
                PopupMenuButton<SlideLayoutKind>(
                  tooltip: 'Slide layout',
                  icon: const Icon(Icons.dashboard_customize_outlined),
                  initialValue: slide.layout ?? SlideLayoutKind.bullets,
                  onSelected: (layout) => cubit.setLayout(index, layout),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: SlideLayoutKind.cover,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.crop_portrait_rounded),
                        title: Text('Cover'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideLayoutKind.bullets,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.format_list_bulleted_rounded),
                        title: Text('Bullets'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideLayoutKind.metrics,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.speed_rounded),
                        title: Text('Metrics'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideLayoutKind.split,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.view_column_rounded),
                        title: Text('Split'),
                      ),
                    ),
                  ],
                ),
              if (slide != null)
                PopupMenuButton<SlideThemeVariant>(
                  tooltip: 'Slide theme',
                  icon: Icon(Icons.palette_outlined, color: palette.accent),
                  initialValue: slide.themeVariant,
                  onSelected: (variant) =>
                      cubit.setThemeVariant(index, variant),
                  itemBuilder: (_) => [
                    for (final variant in SlideThemeVariant.values)
                      PopupMenuItem(
                        value: variant,
                        child: Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: SlideTheme.of(variant).accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(_themeLabel(variant)),
                          ],
                        ),
                      ),
                  ],
                ),
              if (slide != null)
                PopupMenuButton<SlideOverlayKind>(
                  tooltip: 'Add overlay',
                  icon: const Icon(Icons.add_box_outlined),
                  onSelected: (kind) {
                    if (kind == SlideOverlayKind.image) {
                      _pickOverlayImage(cubit, index);
                    } else {
                      cubit.addOverlay(index, kind);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: SlideOverlayKind.callout,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.chat_bubble_outline_rounded),
                        title: Text('Callout'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideOverlayKind.badge,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.label_outline_rounded),
                        title: Text('Badge'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideOverlayKind.rect,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.crop_square_rounded),
                        title: Text('Rectangle'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideOverlayKind.circle,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.circle_outlined),
                        title: Text('Circle'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideOverlayKind.arrow,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.arrow_forward_rounded),
                        title: Text('Arrow'),
                      ),
                    ),
                    PopupMenuItem(
                      value: SlideOverlayKind.image,
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.image_outlined),
                        title: Text('Image'),
                      ),
                    ),
                  ],
                ),
              if (slide != null && inkCount > 0)
                IconButton(
                  tooltip: 'Clear ink on this slide',
                  icon: Badge(
                    label: Text('$inkCount'),
                    child: const Icon(Icons.cleaning_services_outlined),
                  ),
                  onPressed: () => cubit.clearInkForSlide(index),
                ),
              IconButton(
                tooltip: 'Export PDF',
                icon: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: slides.isEmpty ? null : () => _exportPdf(cubit),
              ),
              IconButton(
                tooltip: 'Present fullscreen',
                icon: const Icon(Icons.play_circle_outline_rounded),
                onPressed: slides.isEmpty ? null : () => _openPresenter(cubit),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.check_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
          body: Row(
            children: [
              const Filmstrip(),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        color: scheme.surfaceContainer,
                        padding: const EdgeInsets.all(16),
                        child: const SlideCanvas(),
                      ),
                    ),
                    if (slide != null)
                      _SpeakerNotesPanel(
                        key: ValueKey('slide-notes-${slide.id}'),
                        slideIndex: index,
                        slide: slide,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _layoutLabel(SlideLayoutKind kind) => switch (kind) {
      SlideLayoutKind.cover => 'Cover',
      SlideLayoutKind.bullets => 'Bullets',
      SlideLayoutKind.metrics => 'Metrics',
      SlideLayoutKind.split => 'Split',
    };

String _themeLabel(SlideThemeVariant variant) => switch (variant) {
      SlideThemeVariant.indigo => 'Indigo',
      SlideThemeVariant.slate => 'Slate',
      SlideThemeVariant.crimson => 'Crimson',
      SlideThemeVariant.emerald => 'Emerald',
    };

class _SpeakerNotesPanel extends StatefulWidget {
  const _SpeakerNotesPanel({
    super.key,
    required this.slideIndex,
    required this.slide,
  });

  final int slideIndex;
  final PresentationSlide slide;

  @override
  State<_SpeakerNotesPanel> createState() => _SpeakerNotesPanelState();
}

class _SpeakerNotesPanelState extends State<_SpeakerNotesPanel> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.slide.speakerNotes);

  @override
  void didUpdateWidget(covariant _SpeakerNotesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slide.speakerNotes != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.slide.speakerNotes,
        selection:
            TextSelection.collapsed(offset: widget.slide.speakerNotes.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<PptViewerCubit>();
    final palette = SlideTheme.of(widget.slide.themeVariant);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    return Container(
      height: 112,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                size: 15,
                color: palette.accent,
              ),
              const SizedBox(width: 5),
              Text(
                'Speaker notes',
                style: FilyTypography.label(
                  context,
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                'Slide ${widget.slideIndex + 1}',
                style: FilyTypography.body(
                  context,
                  size: 10.5,
                  color: scheme.onSurfaceVariant,
                  tabular: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: TextField(
              key: const ValueKey('slide-notes-input'),
              controller: _controller,
              onChanged: (v) => cubit.setSpeakerNotes(widget.slideIndex, v),
              textAlignVertical: TextAlignVertical.top,
              maxLines: null,
              expands: true,
              style: FilyTypography.body(
                context,
                size: 12.5,
                color: scheme.onSurface,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Add presenter notes for this slide…',
                hintStyle: FilyTypography.body(
                  context,
                  size: 12.5,
                  color: scheme.onSurfaceVariant,
                ),
                filled: true,
                fillColor: scheme.surface,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: border,
                enabledBorder: border,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: FilyColors.docPpt,
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
