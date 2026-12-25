import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/doc/document_mutations.dart';
import '../../core/models/ppt_models.dart';
import '../../core/ppt/ppt_pdf.dart';
import '../../core/storage/workspace_store.dart';
import 'slide_theme.dart';

part 'ppt_viewer_state.dart';

/// Presentation editor/viewer state machine: inline text, bullets, metrics,
/// overlays, per-slide ink, layouts, themes, slide reordering and 16:9 PDF
/// export. Every mutation is persisted to the shared [WorkspaceStore].
class PptViewerCubit extends Cubit<PptViewerState> {
  PptViewerCubit({
    required this.workspace,
    required this.docId,
  }) : super(const PptViewerState()) {
    _load();
  }

  final WorkspaceStore workspace;
  final String docId;
  int _idCounter = 0;

  String _newId(String prefix) {
    _idCounter += 1;
    return '$prefix-${DateTime.now().millisecondsSinceEpoch}-$_idCounter';
  }

  void _load() {
    final document = workspace.documents
        .where((d) => d.id == docId)
        .toList();
    if (document.isEmpty) return;
    final data = document.first.pptData;
    if (data == null) return;
    final normalized = _normalized(data);
    emit(PptViewerState(
      pptData: normalized,
      docName: document.first.name,
      currentSlide: normalized.currentSlide,
    ));
  }

  int _clampIndex(PptData data, int index) {
    if (data.slides.isEmpty) return 0;
    return index.clamp(0, data.slides.length - 1).toInt();
  }

  PptData _normalized(PptData data) =>
      data.copyWith(currentSlide: _clampIndex(data, data.currentSlide));

  void _save(PptData next, {int? currentSlide}) {
    final normalized = next.copyWith(
      currentSlide: _clampIndex(next, currentSlide ?? state.currentSlide),
    );
    final docs = workspace.documents.where((d) => d.id == docId).toList();
    if (docs.isNotEmpty) {
      workspace.updateDocument(docs.first.copyWith(pptData: normalized));
    }
    emit(state.copyWith(
      pptData: normalized,
      currentSlide: normalized.currentSlide,
    ));
  }

  PresentationSlide? _slideAt(PptData? data, int index) {
    if (data == null || index < 0 || index >= data.slides.length) return null;
    return data.slides[index];
  }

  void _updateSlide(
    int slideIdx,
    PresentationSlide Function(PresentationSlide slide) change,
  ) {
    final data = state.pptData;
    if (data == null || slideIdx < 0 || slideIdx >= data.slides.length) return;
    final slides = List<PresentationSlide>.from(data.slides);
    slides[slideIdx] = change(slides[slideIdx]);
    _save(data.copyWith(slides: slides));
  }

  /* ------------------------------ Fields ----------------------------- */

  void setKicker(int slideIdx, String kicker) =>
      _updateSlide(slideIdx, (s) => s.copyWith(kicker: kicker));

  void setTitle(int slideIdx, String title) =>
      _updateSlide(slideIdx, (s) => s.copyWith(title: title));

  void setSubtitle(int slideIdx, String? subtitle) => _updateSlide(
        slideIdx,
        (s) => s.copyWith(
          subtitle: (subtitle == null || subtitle.isEmpty) ? null : subtitle,
        ),
      );

  void setBullets(int slideIdx, List<String> bullets) => _updateSlide(
        slideIdx,
        (s) => s.copyWith(bullets: List<String>.from(bullets)),
      );

  void setSecondaryBullets(int slideIdx, List<String> bullets) => _updateSlide(
        slideIdx,
        (s) => s.copyWith(secondaryBullets: List<String>.from(bullets)),
      );

  void updateBullet(
    int slideIdx,
    int bulletIdx,
    String value, {
    bool secondary = false,
  }) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return;
    final items = List<String>.from(
      secondary ? (slide.secondaryBullets ?? const []) : (slide.bullets ?? const []),
    );
    if (bulletIdx < 0 || bulletIdx >= items.length) return;
    items[bulletIdx] = value;
    if (secondary) {
      setSecondaryBullets(slideIdx, items);
    } else {
      setBullets(slideIdx, items);
    }
  }

  void addBullet(
    int slideIdx, {
    bool secondary = false,
    String text = '',
  }) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return;
    final items = List<String>.from(
      secondary ? (slide.secondaryBullets ?? const []) : (slide.bullets ?? const []),
    )..add(text);
    if (secondary) {
      setSecondaryBullets(slideIdx, items);
    } else {
      setBullets(slideIdx, items);
    }
  }

  void removeBullet(
    int slideIdx,
    int bulletIdx, {
    bool secondary = false,
  }) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return;
    final items = List<String>.from(
      secondary ? (slide.secondaryBullets ?? const []) : (slide.bullets ?? const []),
    );
    if (bulletIdx < 0 || bulletIdx >= items.length) return;
    items.removeAt(bulletIdx);
    if (secondary) {
      setSecondaryBullets(slideIdx, items);
    } else {
      setBullets(slideIdx, items);
    }
  }

  void setFooterLeft(int slideIdx, String value) =>
      _updateSlide(slideIdx, (s) => s.copyWith(footerLeft: value));

  void setFooterRight(int slideIdx, String value) =>
      _updateSlide(slideIdx, (s) => s.copyWith(footerRight: value));

  void setSpeakerNotes(int slideIdx, String notes) =>
      _updateSlide(slideIdx, (s) => s.copyWith(speakerNotes: notes));

  void setLayout(int slideIdx, SlideLayoutKind layout) =>
      _updateSlide(slideIdx, (s) => s.copyWith(layout: layout));

  void setThemeVariant(int slideIdx, SlideThemeVariant variant) =>
      _updateSlide(slideIdx, (s) => s.copyWith(themeVariant: variant));

  void setTitleScale(int slideIdx, double scale) => _updateSlide(
        slideIdx,
        (s) => s.copyWith(titleScale: scale.clamp(0.75, 1.5).toDouble()),
      );

  void setBodyScale(int slideIdx, double scale) => _updateSlide(
        slideIdx,
        (s) => s.copyWith(bodyScale: scale.clamp(0.75, 1.5).toDouble()),
      );

  /* ------------------------------ Metrics ---------------------------- */

  void addMetric(
    int slideIdx, {
    String label = 'New Metric',
    String value = '0',
    String delta = '',
    bool accent = false,
    double scale = 1,
  }) {
    _updateSlide(slideIdx, (s) {
      final metrics = List<SlideMetric>.from(s.metrics ?? const [])
        ..add(SlideMetric(
          label: label,
          value: value,
          delta: delta,
          accent: accent,
          scale: scale,
        ));
      return s.copyWith(metrics: metrics);
    });
  }

  void updateMetric(
    int slideIdx,
    int metricIdx, {
    String? label,
    String? value,
    String? delta,
    bool? accent,
    double? scale,
  }) {
    final slide = _slideAt(state.pptData, slideIdx);
    final metrics = List<SlideMetric>.from(slide?.metrics ?? const []);
    if (metricIdx < 0 || metricIdx >= metrics.length) return;
    final current = metrics[metricIdx];
    metrics[metricIdx] = current.copyWith(
      label: label ?? current.label,
      value: value ?? current.value,
      delta: delta ?? current.delta,
      accent: accent ?? current.accent,
      scale: (scale ?? current.scale ?? 1).clamp(0.75, 1.5).toDouble(),
    );
    _updateSlide(slideIdx, (s) => s.copyWith(metrics: metrics));
  }

  void removeMetric(int slideIdx, int metricIdx) {
    final slide = _slideAt(state.pptData, slideIdx);
    final metrics = List<SlideMetric>.from(slide?.metrics ?? const []);
    if (metricIdx < 0 || metricIdx >= metrics.length) return;
    metrics.removeAt(metricIdx);
    _updateSlide(slideIdx, (s) => s.copyWith(metrics: metrics));
  }

  /* ------------------------------ Overlays --------------------------- */

  void addOverlay(
    int slideIdx,
    SlideOverlayKind kind, {
    String? text,
    String? imageDataUrl,
  }) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return;
    final overlay = createSlideOverlayElement(
      kind,
      _newId('shape'),
      SlideTheme.hexOf(slide.themeVariant),
      text: text,
      imageDataUrl: imageDataUrl,
    );
    _updateSlide(slideIdx, (s) {
      final shapes = List<SlideOverlayElement>.from(s.shapes ?? const [])
        ..add(overlay);
      return s.copyWith(shapes: shapes);
    });
  }

  void updateOverlay(int slideIdx, SlideOverlayElement updated) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return;
    final shapes = [
      for (final shape in slide.shapes ?? const <SlideOverlayElement>[])
        shape.id == updated.id ? updated : shape,
    ];
    _updateSlide(slideIdx, (s) => s.copyWith(shapes: shapes));
  }

  void moveOverlay(
    int slideIdx,
    String overlayId, {
    double? x,
    double? y,
    double? widthPct,
    double? heightPct,
  }) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return;
    final existing = (slide.shapes ?? const <SlideOverlayElement>[])
        .where((shape) => shape.id == overlayId)
        .toList();
    if (existing.isEmpty) return;
    final shape = existing.first;
    final nextWidth = (widthPct ?? shape.widthPct).clamp(5.0, 100.0).toDouble();
    final nextHeight =
        (heightPct ?? shape.heightPct ?? 14).clamp(5.0, 100.0).toDouble();
    final nextX = (x ?? shape.x).clamp(0.0, 100.0 - nextWidth).toDouble();
    final nextY = (y ?? shape.y).clamp(0.0, 100.0 - nextHeight).toDouble();
    updateOverlay(
      slideIdx,
      shape.copyWith(
        x: nextX,
        y: nextY,
        widthPct: nextWidth,
        heightPct: nextHeight,
      ),
    );
  }

  void removeOverlay(int slideIdx, String overlayId) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return;
    final shapes = (slide.shapes ?? const <SlideOverlayElement>[])
        .where((shape) => shape.id != overlayId)
        .toList();
    _updateSlide(slideIdx, (s) => s.copyWith(shapes: shapes));
  }

  /* -------------------------------- Ink ------------------------------ */

  /// Ink strokes for [slide], keyed by the 1-based slide number like the web
  /// canvas (`inkStrokes[activeSlide.slideNumber]`).
  List<InkStroke> inkFor(PresentationSlide slide) {
    final data = state.pptData;
    if (data == null) return const [];
    return data.inkStrokes[slide.slideNumber.toString()] ?? const [];
  }

  List<InkStroke> inkForSlide(int slideIdx) {
    final slide = _slideAt(state.pptData, slideIdx);
    if (slide == null) return const [];
    return inkFor(slide);
  }

  void addInkStroke(int slideIdx, InkStroke stroke) {
    final data = state.pptData;
    final slide = _slideAt(data, slideIdx);
    if (data == null || slide == null) return;
    final ink = Map<String, List<InkStroke>>.from(data.inkStrokes);
    final key = slide.slideNumber.toString();
    ink[key] = [...(ink[key] ?? const <InkStroke>[]), stroke];
    _save(data.copyWith(inkStrokes: ink));
  }

  void clearInkForSlide(int slideIdx) {
    final data = state.pptData;
    final slide = _slideAt(data, slideIdx);
    if (data == null || slide == null) return;
    final key = slide.slideNumber.toString();
    if ((data.inkStrokes[key] ?? const <InkStroke>[]).isEmpty) return;
    final ink = Map<String, List<InkStroke>>.from(data.inkStrokes);
    ink[key] = const <InkStroke>[];
    _save(data.copyWith(inkStrokes: ink));
  }

  /* ------------------------------ Slides ----------------------------- */

  int get slideCount => state.pptData?.slides.length ?? 0;

  PresentationSlide? get activeSlide =>
      _slideAt(state.pptData, state.currentSlide);

  PresentationSlide _defaultSlide({
    required int number,
    required SlideLayoutKind layout,
    required SlideThemeVariant theme,
    required String footerLeft,
  }) {
    return PresentationSlide(
      id: _newId('slide'),
      slideNumber: number,
      layout: layout,
      kicker: 'FILY DECK · NEW SLIDE',
      title: 'Slide $number Key Takeaways',
      subtitle: layout == SlideLayoutKind.cover
          ? 'Click here to customize your slide subtitle.'
          : null,
      bullets: layout == SlideLayoutKind.bullets ||
              layout == SlideLayoutKind.split
          ? const [
              'Click any text on this slide to edit inline.',
              'Add metric cards, bullets, or change layout templates.',
            ]
          : null,
      secondaryBullets: layout == SlideLayoutKind.split
          ? const [
              'Comparison column point A',
              'Comparison column point B',
            ]
          : null,
      metrics: layout == SlideLayoutKind.metrics
          ? const [
              SlideMetric(
                label: 'Target KPI',
                value: '98.5%',
                delta: '+12% QoQ',
                accent: true,
              ),
              SlideMetric(
                label: 'Quarterly Goal',
                value: '\$420K',
                delta: 'On track',
              ),
              SlideMetric(
                label: 'Adoption',
                value: '4.8x',
                delta: '+1.2x MoM',
              ),
            ]
          : null,
      footerLeft: footerLeft,
      footerRight: 'Slide $number',
      speakerNotes: 'Add presenter notes for this slide.',
      themeVariant: theme,
    );
  }

  void addSlide({SlideLayoutKind layout = SlideLayoutKind.bullets}) {
    final data = state.pptData;
    if (data == null) return;
    final number = data.slides.length + 1;
    final theme = data.slides.isNotEmpty
        ? data.slides.last.themeVariant
        : SlideThemeVariant.slate;
    final nextSlide = _defaultSlide(
      number: number,
      layout: layout,
      theme: theme,
      footerLeft: state.docName,
    );
    final slides = renumberSlides([...data.slides, nextSlide]);
    _save(
      data.copyWith(slides: slides, currentSlide: data.slides.length),
      currentSlide: data.slides.length,
    );
  }

  void duplicateSlide(int index) {
    final data = state.pptData;
    if (data == null || index < 0 || index >= data.slides.length) return;
    final source = data.slides[index];
    final clone = clonePresentationSlide(
      source,
      _newId('slide'),
      source.slideNumber + 1,
    ).copyWith(title: '${source.title} (Copy)');
    final slides = List<PresentationSlide>.from(data.slides)
      ..insert(index + 1, clone);
    _save(
      data.copyWith(slides: renumberSlides(slides)),
      currentSlide: index + 1,
    );
  }

  void moveSlide(int index, int delta) {
    final data = state.pptData;
    if (data == null) return;
    final target = index + delta;
    if (index < 0 ||
        index >= data.slides.length ||
        target < 0 ||
        target >= data.slides.length ||
        delta == 0) {
      return;
    }
    final slides = renumberSlides(reorderArray(data.slides, index, target));
    _save(data.copyWith(slides: slides), currentSlide: target);
  }

  void deleteSlide(int index) {
    final data = state.pptData;
    if (data == null ||
        data.slides.length <= 1 ||
        index < 0 ||
        index >= data.slides.length) {
      return;
    }
    final remaining = [
      for (var i = 0; i < data.slides.length; i++)
        if (i != index) data.slides[i],
    ];
    final nextIndex = index >= remaining.length ? remaining.length - 1 : index;
    _save(
      data.copyWith(slides: renumberSlides(remaining)),
      currentSlide: nextIndex,
    );
  }

  void setCurrentSlide(int idx) {
    final data = state.pptData;
    if (data == null) return;
    final clamped = _clampIndex(data, idx);
    if (clamped == state.currentSlide && clamped == data.currentSlide) return;
    _save(data.copyWith(currentSlide: clamped), currentSlide: clamped);
  }

  void moveCurrentSlide(int delta) => setCurrentSlide(state.currentSlide + delta);

  /* ---------------------------- Export PDF --------------------------- */

  /// Builds the landscape 16:9 deck PDF; [includeNotes] appends dedicated
  /// speaker-note pages after slides that have notes.
  Future<Uint8List> exportPdf({bool includeNotes = true}) async {
    final data = state.pptData;
    if (data == null) return Uint8List(0);
    return PptDeckPdf.build(
      data,
      includeNotes: includeNotes,
      title: state.docName.isEmpty ? data.themeName : state.docName,
    );
  }
}
