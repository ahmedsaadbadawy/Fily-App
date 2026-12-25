import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/pdf_models.dart';
import '../../core/models/ppt_models.dart';
import '../../core/theme/fily_typography.dart';
import 'ppt_viewer_cubit.dart';
import 'slide_overlays.dart';
import 'slide_theme.dart';

enum _PresenterMode { navigate, laser, ink }

/// Fullscreen presenter: swipe / tap-edge / keyboard navigation, 5 second
/// auto-play, laser pointer, ink drawing saved per slide, theme layouts and
/// toggleable speaker notes.
class PptPresenterScreen extends StatefulWidget {
  const PptPresenterScreen({super.key});

  @override
  State<PptPresenterScreen> createState() => _PptPresenterScreenState();
}

class _PptPresenterScreenState extends State<PptPresenterScreen> {
  Timer? _autoPlayTimer;
  bool _autoPlaying = false;
  bool _showNotes = true;
  _PresenterMode _mode = _PresenterMode.navigate;
  Offset? _laserPosition;
  List<Offset> _activeStroke = [];

  PptViewerCubit get _cubit => context.read<PptViewerCubit>();

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    super.dispose();
  }

  void _goTo(int index) {
    final total = _cubit.slideCount;
    if (total == 0) return;
    final clamped = index.clamp(0, total - 1).toInt();
    if (clamped != _cubit.state.currentSlide) {
      _cubit.setCurrentSlide(clamped);
    }
    if (_autoPlaying && clamped >= total - 1) {
      _autoPlayTimer?.cancel();
      _autoPlayTimer = null;
    }
    if (!mounted) return;
    setState(() {
      _activeStroke = [];
      _laserPosition = null;
      if (_autoPlayTimer == null) _autoPlaying = false;
    });
  }

  void _next() => _goTo(_cubit.state.currentSlide + 1);
  void _previous() => _goTo(_cubit.state.currentSlide - 1);

  void _toggleAutoPlay() {
    if (_autoPlaying) {
      _autoPlayTimer?.cancel();
      _autoPlayTimer = null;
      setState(() => _autoPlaying = false);
      return;
    }
    final total = _cubit.slideCount;
    if (total == 0) return;
    if (_cubit.state.currentSlide >= total - 1) {
      _cubit.setCurrentSlide(0);
      setState(() {
        _activeStroke = [];
        _laserPosition = null;
      });
    }
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final count = _cubit.slideCount;
      final current = _cubit.state.currentSlide;
      if (current >= count - 1) {
        _autoPlayTimer?.cancel();
        _autoPlayTimer = null;
        if (mounted) setState(() => _autoPlaying = false);
        return;
      }
      _goTo(current + 1);
    });
    setState(() => _autoPlaying = true);
  }

  void _toggleMode(_PresenterMode mode) {
    setState(() {
      _mode = _mode == mode ? _PresenterMode.navigate : mode;
      if (_mode != _PresenterMode.laser) _laserPosition = null;
      if (_mode != _PresenterMode.ink) _activeStroke = [];
    });
  }

  Offset _normalized(Offset local, Size box) {
    if (box.width <= 0 || box.height <= 0) return Offset.zero;
    return Offset(
      (local.dx / box.width * 100).clamp(0.0, 100.0).toDouble(),
      (local.dy / box.height * 100).clamp(0.0, 100.0).toDouble(),
    );
  }

  void _commitStroke(int slideIndex, Color color) {
    if (_activeStroke.isEmpty) return;
    final argb = color.toARGB32();
    final hex =
        '#${(argb & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    final points = _activeStroke;
    _cubit.addInkStroke(
      slideIndex,
      InkStroke(
        color: hex,
        points: [
          for (final point in points) PdfPoint(x: point.dx, y: point.dy),
        ],
      ),
    );
    setState(() => _activeStroke = []);
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      Navigator.of(context).maybePop();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.pageDown) {
      _next();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.pageUp) {
      _previous();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _goTo(0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _goTo(_cubit.slideCount - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyN) {
      setState(() => _showNotes = !_showNotes);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyP) {
      _toggleAutoPlay();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyL) {
      _toggleMode(_PresenterMode.laser);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyI) {
      _toggleMode(_PresenterMode.ink);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PptViewerCubit, PptViewerState>(
      builder: (context, state) {
        final ppt = state.pptData;
        final slides = ppt?.slides ?? const <PresentationSlide>[];
        if (ppt == null || slides.isEmpty) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.slideshow_outlined,
                    color: Colors.white70,
                    size: 42,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No slides to present',
                    style: FilyTypography.body(
                      context,
                      size: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          );
        }

        final index =
            state.currentSlide.clamp(0, slides.length - 1).toInt();
        final slide = slides[index];
        final palette = SlideTheme.of(slide.themeVariant);
        final strokes =
            ppt.inkStrokes[slide.slideNumber.toString()] ?? const <InkStroke>[];

        return Focus(
          autofocus: true,
          onKeyEvent: _onKeyEvent,
          child: Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final box = constraints.biggest;
                                    return GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTapDown: _mode == _PresenterMode.navigate
                                          ? null
                                          : (details) {
                                              if (_mode == _PresenterMode.laser) {
                                                setState(() {
                                                  _laserPosition = _normalized(
                                                    details.localPosition,
                                                    box,
                                                  );
                                                });
                                              }
                                            },
                                      onTapUp: _mode == _PresenterMode.navigate
                                          ? (details) {
                                              final fraction =
                                                  details.localPosition.dx /
                                                      box.width;
                                              if (fraction < 0.25) {
                                                _previous();
                                              } else if (fraction > 0.75) {
                                                _next();
                                              }
                                            }
                                          : null,
                                      onPanStart: (details) {
                                        switch (_mode) {
                                          case _PresenterMode.navigate:
                                            break;
                                          case _PresenterMode.laser:
                                            setState(() {
                                              _laserPosition = _normalized(
                                                details.localPosition,
                                                box,
                                              );
                                            });
                                          case _PresenterMode.ink:
                                            setState(() {
                                              _activeStroke = [
                                                _normalized(
                                                  details.localPosition,
                                                  box,
                                                ),
                                              ];
                                            });
                                        }
                                      },
                                      onPanUpdate: (details) {
                                        switch (_mode) {
                                          case _PresenterMode.navigate:
                                            break;
                                          case _PresenterMode.laser:
                                            setState(() {
                                              _laserPosition = _normalized(
                                                details.localPosition,
                                                box,
                                              );
                                            });
                                          case _PresenterMode.ink:
                                            setState(() {
                                              _activeStroke = [
                                                ..._activeStroke,
                                                _normalized(
                                                  details.localPosition,
                                                  box,
                                                ),
                                              ];
                                            });
                                        }
                                      },
                                      onPanEnd: (details) {
                                        switch (_mode) {
                                          case _PresenterMode.navigate:
                                            final vx = details
                                                .velocity.pixelsPerSecond.dx;
                                            if (vx < -250) {
                                              _next();
                                            } else if (vx > 250) {
                                              _previous();
                                            }
                                          case _PresenterMode.laser:
                                            break;
                                          case _PresenterMode.ink:
                                            _commitStroke(index, palette.accent);
                                        }
                                      },
                                      onPanCancel: () {
                                        if (_mode == _PresenterMode.ink) {
                                          setState(() => _activeStroke = []);
                                        }
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: FittedBox(
                                          fit: BoxFit.fill,
                                          child: SizedBox(
                                            width: kSlideLogicalSize.width,
                                            height: kSlideLogicalSize.height,
                                            child: Stack(
                                              children: [
                                                Positioned.fill(
                                                  child: SlideLayouts.build(
                                                    slide.layout ??
                                                        SlideLayoutKind.bullets,
                                                    slide,
                                                  ),
                                                ),
                                                for (final shape
                                                    in slide.shapes ??
                                                        const <
                                                            SlideOverlayElement>[])
                                                  SlideOverlays.build(
                                                    shape.kind,
                                                    shape,
                                                  ),
                                                Positioned.fill(
                                                  child: InkStrokes.layer(
                                                    strokes,
                                                    activeStroke: _activeStroke,
                                                    activeColor: palette.accent,
                                                  ),
                                                ),
                                                if (_mode ==
                                                        _PresenterMode.laser &&
                                                    _laserPosition != null)
                                                  _laserDot(_laserPosition!),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_showNotes &&
                            slide.speakerNotes.trim().isNotEmpty)
                          Positioned(
                            left: 20,
                            right: 20,
                            bottom: 20,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  10,
                                  14,
                                  12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.14),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SPEAKER NOTES',
                                      style: FilyTypography.label(
                                        context,
                                        size: 10,
                                        weight: FontWeight.w800,
                                        color: palette.accent,
                                      ).copyWith(letterSpacing: 1.3),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      slide.speakerNotes,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: FilyTypography.body(
                                        context,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (_mode != _PresenterMode.navigate)
                          Positioned(
                            top: 10,
                            left: 0,
                            right: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _mode == _PresenterMode.laser
                                        ? 'Laser pointer'
                                        : 'Draw ink on this slide',
                                    style: FilyTypography.label(
                                      context,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _buildControls(context, slides.length, index, palette),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _laserDot(Offset normalized) {
    final left =
        normalized.dx / 100 * kSlideLogicalSize.width - 16;
    final top =
        normalized.dy / 100 * kSlideLogicalSize.height - 16;
    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Colors.redAccent.withValues(alpha: 0.95),
                Colors.red.withValues(alpha: 0.45),
                Colors.transparent,
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(
    BuildContext context,
    int total,
    int index,
    SlidePalette palette,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF050914),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          _PresenterIconButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous slide',
            onTap: index > 0 ? _previous : null,
          ),
          _PresenterIconButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next slide',
            onTap: index < total - 1 ? _next : null,
          ),
          const SizedBox(width: 6),
          Text(
            '${index + 1} / $total',
            style: FilyTypography.mono(size: 12, color: Colors.white70),
          ),
          const Spacer(),
          _PresenterIconButton(
            icon: _showNotes
                ? Icons.sticky_note_2_rounded
                : Icons.sticky_note_2_outlined,
            tooltip: _showNotes ? 'Hide speaker notes' : 'Show speaker notes',
            active: _showNotes,
            activeColor: palette.accent,
            onTap: () => setState(() => _showNotes = !_showNotes),
          ),
          _PresenterIconButton(
            icon: Icons.highlight_alt_rounded,
            tooltip: 'Laser pointer',
            active: _mode == _PresenterMode.laser,
            activeColor: palette.accent,
            onTap: () => _toggleMode(_PresenterMode.laser),
          ),
          _PresenterIconButton(
            icon: Icons.draw_rounded,
            tooltip: 'Draw ink',
            active: _mode == _PresenterMode.ink,
            activeColor: palette.accent,
            onTap: () => _toggleMode(_PresenterMode.ink),
          ),
          _PresenterIconButton(
            icon: _autoPlaying
                ? Icons.pause_circle_filled_rounded
                : Icons.play_circle_outline_rounded,
            tooltip: _autoPlaying ? 'Pause auto-play' : 'Start 5s auto-play',
            active: _autoPlaying,
            activeColor: palette.accent,
            onTap: _toggleAutoPlay,
          ),
          const SizedBox(width: 4),
          _PresenterIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Exit presentation',
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

class _PresenterIconButton extends StatelessWidget {
  const _PresenterIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.activeColor = Colors.white,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      iconSize: 21,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: active ? activeColor : Colors.white70,
        disabledForegroundColor: Colors.white24,
        backgroundColor: active
            ? activeColor.withValues(alpha: 0.2)
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: active
                ? activeColor.withValues(alpha: 0.55)
                : Colors.transparent,
          ),
        ),
      ),
      icon: Icon(icon),
    );
  }
}
