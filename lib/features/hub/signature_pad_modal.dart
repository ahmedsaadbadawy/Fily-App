import 'dart:convert';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../core/models/workspace_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../generated/locale_keys.g.dart';

/// Port of `Fily-web/src/components/SignaturePadModal.tsx`.
///
/// Supports drawing (CustomPainter exported to PNG base64 data URL) and
/// typing (Caveat handwritten style) reusable signatures.
class SignaturePadModal extends StatefulWidget {
  const SignaturePadModal({
    super.key,
    required this.defaultName,
    this.defaultColorHex = '#0F172A',
    required this.onClose,
    required this.onSave,
  });

  final String defaultName;
  final String defaultColorHex;
  final VoidCallback onClose;
  final ValueChanged<SavedSignature> onSave;

  @override
  State<SignaturePadModal> createState() => _SignaturePadModalState();
}

enum _SigTab { draw, type }

class _SignaturePadModalState extends State<SignaturePadModal> {
  final _boundaryKey = GlobalKey();
  late final TextEditingController _nameController;
  _SigTab _tab = _SigTab.draw;
  final List<List<Offset>> _strokes = [];
  List<Offset>? _activeStroke;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.defaultName.trim().isNotEmpty
        ? widget.defaultName.trim()
        : 'Alexander Wright';
    _nameController = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _hasDrawn => _strokes.any((s) => s.length >= 2);

  bool get _canSave =>
      !_saving &&
      (_tab == _SigTab.draw
          ? _hasDrawn
          : _nameController.text.trim().isNotEmpty);

  Color get _inkColor {
    final hex = widget.defaultColorHex.replaceFirst('#', '');
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return const Color(0xFF0F172A);
    return Color(0xFF000000 | value);
  }

  /// Always formatted in en-US short month format per contract.
  static String _enUsDateLabel(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  void _clearPad() {
    setState(() {
      _strokes.clear();
      _activeStroke = null;
    });
  }

  Future<void> _handleSave() async {
    if (!_canSave) return;
    final ms = DateTime.now().millisecondsSinceEpoch;
    final dateLabel = _enUsDateLabel(DateTime.now());
    final trimmedName = _nameController.text.trim();

    if (_tab == _SigTab.type) {
      widget.onSave(
        SavedSignature(
          id: 'sig-$ms',
          name: trimmedName,
          createdAt: dateLabel,
          style: SignatureStyle.typed,
          typedText: trimmedName,
          color: widget.defaultColorHex,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      String? dataUrl;
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 2.0);
        final byteData =
            await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final b64 = base64Encode(byteData.buffer.asUint8List());
          dataUrl = 'data:image/png;base64,$b64';
        }
      }
      if (!mounted) return;
      widget.onSave(
        SavedSignature(
          id: 'sig-$ms',
          name: trimmedName.isEmpty ? 'Handwritten Signature' : trimmedName,
          createdAt: dateLabel,
          style: SignatureStyle.drawn,
          dataUrl: dataUrl,
          color: widget.defaultColorHex,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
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
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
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
                          LocaleKeys.signature_newTitle.tr(),
                          style: FilyTypography.headline(
                            context,
                            size: 18,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: LocaleKeys.common_close.tr(),
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Mode switcher
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? scheme.surfaceContainerLow
                          : scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModeTabButton(
                            active: _tab == _SigTab.draw,
                            icon: Icons.draw_rounded,
                            label: LocaleKeys.signature_modeDraw.tr(),
                            onTap: () => setState(() => _tab = _SigTab.draw),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _ModeTabButton(
                            active: _tab == _SigTab.type,
                            icon: Icons.text_fields_rounded,
                            label: LocaleKeys.signature_modeType.tr(),
                            onTap: () => setState(() => _tab = _SigTab.type),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Name field
                  Text(
                    LocaleKeys.signature_namePrompt.tr(),
                    style: FilyTypography.label(
                      context,
                      size: 12,
                      weight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: LocaleKeys.signature_namePlaceholder.tr(),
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

                  // Draw / Type body
                  if (_tab == _SigTab.draw) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          LocaleKeys.signature_signHere.tr(),
                          style: FilyTypography.body(
                            context,
                            size: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _clearPad,
                          icon: const Icon(
                            Icons.cleaning_services_outlined,
                            size: 14,
                          ),
                          label: Text(
                            LocaleKeys.signature_clear.tr(),
                            style: FilyTypography.label(
                              context,
                              size: 12,
                              weight: FontWeight.w600,
                              color: FilyColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 144,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: scheme.outline,
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: GestureDetector(
                        onPanStart: (details) {
                          setState(() {
                            final stroke = <Offset>[details.localPosition];
                            _activeStroke = stroke;
                            _strokes.add(stroke);
                          });
                        },
                        onPanUpdate: (details) {
                          final stroke = _activeStroke;
                          if (stroke == null) return;
                          setState(() {
                            stroke.add(details.localPosition);
                          });
                        },
                        onPanEnd: (_) => _activeStroke = null,
                        child: RepaintBoundary(
                          key: _boundaryKey,
                          child: Container(
                            color: Colors.white,
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _SignatureCanvasPainter(
                                strokes: _strokes,
                                color: _inkColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: scheme.outline),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _nameController.text.trim().isEmpty
                            ? LocaleKeys.signature_yourSignature.tr()
                            : _nameController.text.trim(),
                        style: FilyTypography.signature(
                          size: 32,
                          color: _inkColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // Footer
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: scheme.outline),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: widget.onClose,
                            child: Text(
                              LocaleKeys.common_cancel.tr(),
                              style: FilyTypography.label(
                                context,
                                size: 14,
                                weight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: FilyColors.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _canSave ? _handleSave : null,
                            icon: const Icon(Icons.check_rounded, size: 16),
                            label: Text(
                              LocaleKeys.signature_save.tr(),
                              style: FilyTypography.label(
                                context,
                                size: 14,
                                weight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.active,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool active;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: active
          ? (isDark ? scheme.surfaceContainerHigh : scheme.surface)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: active ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: FilyTypography.label(
                  context,
                  size: 12,
                  weight: FontWeight.w600,
                  color: active ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignatureCanvasPainter extends CustomPainter {
  _SignatureCanvasPainter({
    required this.strokes,
    required this.color,
  })  : _strokeCount = strokes.length,
        _totalPoints = strokes.fold<int>(0, (sum, s) => sum + s.length);

  final List<List<Offset>> strokes;
  final Color color;
  final int _strokeCount;
  final int _totalPoints;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignatureCanvasPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate._strokeCount != _strokeCount ||
      oldDelegate._totalPoints != _totalPoints;
}
