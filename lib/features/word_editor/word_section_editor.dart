import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/doc/document_text.dart';
import '../../core/models/word_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'word_editor_cubit.dart';

/// Paper-style multi-section editor with per-section move / duplicate /
/// delete, typography preview, image attachments and inline transforms.
class WordSectionEditor extends StatelessWidget {
  const WordSectionEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WordEditorCubit, WordEditorState>(
      builder: (context, state) {
        final word = state.wordData;
        if (word == null) {
          return Center(
            child: Text(
              'No document loaded',
              style: FilyTypography.body(
                context,
                size: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
          );
        }
        final sections = word.sections;
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          itemCount: sections.length + 1,
          itemBuilder: (context, i) {
            if (i == sections.length) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: FilyColors.docWord,
                      side: BorderSide(
                        color: FilyColors.docWord.withValues(alpha: 0.5),
                      ),
                    ),
                    onPressed: () =>
                        context.read<WordEditorCubit>().addSection(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add section'),
                  ),
                ),
              );
            }
            final section = sections[i];
            return _SectionCard(
              key: ValueKey(section.id),
              index: i,
              total: sections.length,
              section: section,
              word: word,
            );
          },
        );
      },
    );
  }
}

String _fontFamilyFor(BuildContext context, WordFontFamily? family) =>
    switch (family ?? WordFontFamily.sans) {
      WordFontFamily.mono => FilyFonts.mono,
      WordFontFamily.serif => 'serif',
      WordFontFamily.sans => FilyFonts.body(context),
    };

TextAlign _textAlignFor(WordTextAlign? align) => switch (align) {
      WordTextAlign.center => TextAlign.center,
      WordTextAlign.right => TextAlign.right,
      WordTextAlign.justify => TextAlign.justify,
      _ => TextAlign.left,
    };

double _scaleFor(WordFontSize? size) => switch (size ?? WordFontSize.md) {
      WordFontSize.sm => 0.88,
      WordFontSize.md => 1.0,
      WordFontSize.lg => 1.18,
    };

class _SectionCard extends StatefulWidget {
  const _SectionCard({
    super.key,
    required this.index,
    required this.total,
    required this.section,
    required this.word,
  });

  final int index;
  final int total;
  final WordSection section;
  final WordData word;

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  late final TextEditingController _headingCtrl;
  late final TextEditingController _bodyCtrl;

  @override
  void initState() {
    super.initState();
    _headingCtrl = TextEditingController(text: widget.section.heading);
    _bodyCtrl = TextEditingController(text: widget.section.body);
  }

  @override
  void didUpdateWidget(covariant _SectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.section.heading != _headingCtrl.text &&
        widget.section.heading != oldWidget.section.heading) {
      _setText(_headingCtrl, widget.section.heading);
    }
    if (widget.section.body != _bodyCtrl.text &&
        widget.section.body != oldWidget.section.body) {
      _setText(_bodyCtrl, widget.section.body);
    }
  }

  void _setText(TextEditingController controller, String text) {
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  void dispose() {
    _headingCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _attachImage() async {
    final cubit = context.read<WordEditorCubit>();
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
    final dataUrl = 'data:$mime;base64,${base64Encode(bytes)}';
    cubit.addImage(
      widget.section.id,
      dataUrl,
      caption: file.name,
    );
  }

  Future<void> _addComment() async {
    final cubit = context.read<WordEditorCubit>();
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add comment', style: FilyTypography.title(ctx, size: 16)),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          decoration: const InputDecoration(hintText: 'Feedback…'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Post'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text != null && text.trim().isNotEmpty) {
      cubit.addComment(text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<WordEditorCubit>();
    final section = widget.section;
    final word = widget.word;
    final scale = _scaleFor(word.fontSize);
    final family = _fontFamilyFor(context, word.fontFamily);
    final align = _textAlignFor(word.textAlign);
    final images = (word.images ?? const <WordImageAttachment>[])
        .where((img) => img.sectionId == section.id)
        .toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: FilyColors.docWordContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Section ${widget.index + 1}',
                      style: FilyTypography.label(
                        context,
                        size: 10.5,
                        weight: FontWeight.w700,
                        color: FilyColors.docWord,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${section.body.trim().isEmpty ? 0 : section.body.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length} words',
                    style: FilyTypography.body(
                      context,
                      size: 10.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  _CardAction(
                    icon: Icons.arrow_upward_rounded,
                    tooltip: 'Move section up',
                    onTap: widget.index > 0
                        ? () => cubit.moveSection(section.id, -1)
                        : null,
                  ),
                  _CardAction(
                    icon: Icons.arrow_downward_rounded,
                    tooltip: 'Move section down',
                    onTap: widget.index < widget.total - 1
                        ? () => cubit.moveSection(section.id, 1)
                        : null,
                  ),
                  _CardAction(
                    icon: Icons.copy_all_rounded,
                    tooltip: 'Duplicate section',
                    onTap: () => cubit.duplicateSection(section.id),
                  ),
                  _CardAction(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Delete section',
                    color: FilyColors.error,
                    onTap: widget.total > 1
                        ? () => cubit.deleteSection(section.id)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _headingCtrl,
                onChanged: (v) => cubit.updateSectionHeading(section.id, v),
                textAlign: align,
                style: FilyTypography.headline(
                  context,
                  size: 19 * scale,
                  weight: FontWeight.w700,
                  color: scheme.onSurface,
                ).copyWith(fontFamily: family),
                decoration: InputDecoration(
                  hintText: 'Section heading',
                  hintStyle: FilyTypography.headline(
                    context,
                    size: 19 * scale,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
                  ).copyWith(fontFamily: family),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
              Divider(height: 14, color: scheme.outlineVariant),
              TextField(
                controller: _bodyCtrl,
                onChanged: (v) => cubit.updateSectionBody(section.id, v),
                maxLines: null,
                minLines: 3,
                keyboardType: TextInputType.multiline,
                textAlign: align,
                style: FilyTypography.body(
                  context,
                  size: 14 * scale,
                  color: scheme.onSurface,
                ).copyWith(fontFamily: family, height: 1.55),
                decoration: InputDecoration(
                  hintText: 'Write your section content…',
                  hintStyle: FilyTypography.body(
                    context,
                    size: 14 * scale,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
                  ).copyWith(fontFamily: family),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              if (images.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final img in images)
                  _ImageAttachmentTile(
                    key: ValueKey(img.id),
                    image: img,
                    onCaption: (v) => cubit.updateImageCaption(img.id, v),
                    onWidth: (v) => cubit.updateImageWidth(img.id, v),
                    onRemove: () => cubit.removeImage(img.id),
                  ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  PopupMenuButton<WordTextTransform>(
                    tooltip: 'Transform section text',
                    onSelected: (mode) => cubit.applyTransform(section.id, mode),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: WordTextTransform.upper,
                        child: Text('UPPERCASE'),
                      ),
                      PopupMenuItem(
                        value: WordTextTransform.lower,
                        child: Text('lowercase'),
                      ),
                      PopupMenuItem(
                        value: WordTextTransform.trim,
                        child: Text('Trim whitespace'),
                      ),
                      PopupMenuItem(
                        value: WordTextTransform.bulletize,
                        child: Text('Bulletize lines'),
                      ),
                      PopupMenuItem(
                        value: WordTextTransform.number,
                        child: Text('Number lines'),
                      ),
                      PopupMenuItem(
                        value: WordTextTransform.normalizeArabic,
                        child: Text('Normalize Arabic'),
                      ),
                    ],
                    child: _ActionPill(
                      icon: Icons.auto_fix_high_rounded,
                      label: 'Transform',
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _attachImage,
                    child: _ActionPill(
                      icon: Icons.image_outlined,
                      label: 'Attach image',
                      color: FilyColors.docWord,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _addComment,
                    child: _ActionPill(
                      icon: Icons.add_comment_outlined,
                      label: 'Comment',
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: FilyTypography.label(
              context,
              size: 11,
              weight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 17,
      color: color ?? scheme.onSurfaceVariant,
      icon: Icon(icon),
      onPressed: onTap,
    );
  }
}

class _ImageAttachmentTile extends StatefulWidget {
  const _ImageAttachmentTile({
    super.key,
    required this.image,
    required this.onCaption,
    required this.onWidth,
    required this.onRemove,
  });

  final WordImageAttachment image;
  final ValueChanged<String> onCaption;
  final ValueChanged<double> onWidth;
  final VoidCallback onRemove;

  @override
  State<_ImageAttachmentTile> createState() => _ImageAttachmentTileState();
}

class _ImageAttachmentTileState extends State<_ImageAttachmentTile> {
  late final TextEditingController _captionCtrl;

  @override
  void initState() {
    super.initState();
    _captionCtrl = TextEditingController(text: widget.image.caption ?? '');
  }

  @override
  void didUpdateWidget(covariant _ImageAttachmentTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final caption = widget.image.caption ?? '';
    if (caption != _captionCtrl.text &&
        caption != (oldWidget.image.caption ?? '')) {
      _captionCtrl.value = TextEditingValue(
        text: caption,
        selection: TextSelection.collapsed(offset: caption.length),
      );
    }
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Uint8List? _bytes() {
    final url = widget.image.dataUrl;
    final comma = url.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(url.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = (widget.image.widthPct ?? 80).clamp(20, 100).toDouble();
    final bytes = _bytes();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => Center(
              child: SizedBox(
                width: constraints.maxWidth * pct / 100,
                child: bytes == null
                    ? Container(
                        height: 80,
                        alignment: Alignment.center,
                        color: scheme.surfaceContainer,
                        child: Text(
                          'Image unavailable',
                          style: FilyTypography.body(
                            context,
                            size: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          errorBuilder: (context, _, _) => Container(
                            height: 70,
                            alignment: Alignment.center,
                            color: scheme.surfaceContainer,
                            child: Text(
                              'Unsupported image',
                              style: FilyTypography.body(
                                context,
                                size: 11,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _captionCtrl,
                  onChanged: widget.onCaption,
                  style: FilyTypography.body(context, size: 12),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Caption',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.photo_size_select_large_rounded,
                size: 15,
                color: scheme.onSurfaceVariant,
              ),
              SizedBox(
                width: 110,
                child: Slider(
                  value: pct,
                  min: 20,
                  max: 100,
                  divisions: 16,
                  label: '${pct.round()}%',
                  onChanged: (v) => widget.onWidth(v),
                ),
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${pct.round()}%',
                  textAlign: TextAlign.end,
                  style: FilyTypography.mono(
                    size: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove image',
                visualDensity: VisualDensity.compact,
                iconSize: 17,
                color: FilyColors.error,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: widget.onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
