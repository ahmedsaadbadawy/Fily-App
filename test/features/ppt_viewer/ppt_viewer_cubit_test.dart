import 'dart:convert';

import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:fily/core/models/fily_document.dart';
import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/models/ppt_models.dart';
import 'package:fily/core/storage/offline_vault_service.dart';
import 'package:fily/core/storage/workspace_store.dart';
import 'package:fily/features/ppt_viewer/ppt_viewer_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

PptData _initialDeck({int currentSlide = 0}) => PptData(
      themeName: 'Fily Deck',
      aspectRatio: '16:9',
      currentSlide: currentSlide,
      slides: const [
        PresentationSlide(
          id: 's1',
          slideNumber: 1,
          layout: SlideLayoutKind.cover,
          kicker: 'Q4',
          title: 'Welcome',
          bullets: ['one', 'two'],
          secondaryBullets: ['note'],
          footerLeft: 'Fily',
          footerRight: '1',
          speakerNotes: 'Opening remarks',
          themeVariant: SlideThemeVariant.indigo,
        ),
        PresentationSlide(
          id: 's2',
          slideNumber: 2,
          kicker: 'Plan',
          title: 'Roadmap',
          footerLeft: 'Fily',
          footerRight: '2',
          speakerNotes: '',
          themeVariant: SlideThemeVariant.emerald,
        ),
      ],
    );

WorkspaceStore _workspace({PptData? deck, int? currentSlide}) {
  final doc = FilyDocument(
    id: 'doc-ppt',
    name: 'Deck.pptx',
    format: DocFormat.ppt,
    sizeLabel: '1 KB',
    editedLabel: 'now',
    metaExtra: '',
    drive: DriveSource.local,
    pptData: deck ?? _initialDeck(currentSlide: currentSlide ?? 0),
  );
  return WorkspaceStore(
    WorkspaceSnapshot(
      documents: [doc.toJson()],
      signatures: const [],
      activity: const [],
      drives: const [],
    ),
  );
}

PptData _deckOf(WorkspaceStore workspace) =>
    workspace.documents.first.pptData!;

void main() {
  group('PptViewerCubit', () {
    test('loads deck and clamps persisted currentSlide', () {
      final cubit = PptViewerCubit(
        workspace: _workspace(currentSlide: 99),
        docId: 'doc-ppt',
      );
      addTearDown(cubit.close);

      expect(cubit.state.docName, 'Deck.pptx');
      expect(cubit.state.pptData!.slides, hasLength(2));
      expect(cubit.state.currentSlide, 1);
    });

    test('missing document yields empty state', () {
      final cubit = PptViewerCubit(
        workspace: _workspace(),
        docId: 'missing',
      );
      addTearDown(cubit.close);

      expect(cubit.state.pptData, isNull);
      expect(cubit.slideCount, 0);
    });

    test('inline fields persist to workspace and skip empty subtitle', () {
      final workspace = _workspace();
      final cubit = PptViewerCubit(workspace: workspace, docId: 'doc-ppt');
      addTearDown(cubit.close);

      cubit.setKicker(0, 'Updated kicker');
      cubit.setTitle(0, 'New title');
      cubit.setSubtitle(0, 'A subtitle');
      cubit.setSubtitle(0, '');
      cubit.setFooterLeft(0, 'Left');
      cubit.setFooterRight(0, 'Right');
      cubit.setSpeakerNotes(0, 'New notes');
      cubit.setLayout(0, SlideLayoutKind.split);
      cubit.setThemeVariant(0, SlideThemeVariant.crimson);
      cubit.setTitleScale(0, 9);
      cubit.setBodyScale(0, 0.1);

      final slide = _deckOf(workspace).slides.first;
      expect(slide.kicker, 'Updated kicker');
      expect(slide.title, 'New title');
      expect(slide.subtitle, isNull);
      expect(slide.footerLeft, 'Left');
      expect(slide.footerRight, 'Right');
      expect(slide.speakerNotes, 'New notes');
      expect(slide.layout, SlideLayoutKind.split);
      expect(slide.themeVariant, SlideThemeVariant.crimson);
      expect(slide.titleScale, 1.5);
      expect(slide.bodyScale, 0.75);
      expect(cubit.state.pptData!.slides.first.title, 'New title');
    });

    test('bullet editors add, update and remove points', () {
      final workspace = _workspace();
      final cubit = PptViewerCubit(workspace: workspace, docId: 'doc-ppt');
      addTearDown(cubit.close);

      cubit.updateBullet(0, 1, 'TWO');
      cubit.addBullet(0);
      cubit.addBullet(0, secondary: true, text: 'extra');
      cubit.removeBullet(0, 0);
      cubit.removeBullet(0, 0, secondary: true);

      final slide = _deckOf(workspace).slides.first;
      expect(slide.bullets, ['TWO', '']);
      expect(slide.secondaryBullets, ['extra']);
    });

    test('metric cards add, update and remove', () {
      final workspace = _workspace();
      final cubit = PptViewerCubit(workspace: workspace, docId: 'doc-ppt');
      addTearDown(cubit.close);

      cubit.addMetric(1, label: 'ARR', value: r'$1M', delta: '+5%');
      cubit.addMetric(1, label: 'Second', value: '2');
      cubit.updateMetric(1, 0, value: r'$2M', accent: true, scale: 5);
      cubit.removeMetric(1, 1);

      final metrics = _deckOf(workspace).slides[1].metrics!;
      expect(metrics, hasLength(1));
      expect(metrics.first.label, 'ARR');
      expect(metrics.first.value, r'$2M');
      expect(metrics.first.accent, isTrue);
      expect(metrics.first.scale, 1.5);
    });

    test('overlays use web defaults, clamp movement and delete', () {
      final workspace = _workspace();
      final cubit = PptViewerCubit(workspace: workspace, docId: 'doc-ppt');
      addTearDown(cubit.close);

      cubit.addOverlay(0, SlideOverlayKind.callout);
      cubit.addOverlay(0, SlideOverlayKind.image,
          imageDataUrl: 'data:image/png;base64,AAAA');
      var shapes = _deckOf(workspace).slides.first.shapes!;
      expect(shapes, hasLength(2));
      final callout = shapes.first;
      expect(callout.text, 'Custom Slide Callout');
      expect(callout.x, 14);
      expect(callout.y, 66);
      expect(callout.widthPct, 32);
      expect(callout.heightPct, 14);
      expect(callout.color, '#818CF8');

      cubit.moveOverlay(0, callout.id, x: 95, y: -10);
      shapes = _deckOf(workspace).slides.first.shapes!;
      expect(shapes.first.x, 68);
      expect(shapes.first.y, 0);

      cubit.removeOverlay(0, shapes.last.id);
      expect(_deckOf(workspace).slides.first.shapes, hasLength(1));
    });

    test('ink strokes are keyed by 1-based slide number and cleared per slide',
        () {
      final workspace = _workspace();
      final cubit = PptViewerCubit(workspace: workspace, docId: 'doc-ppt');
      addTearDown(cubit.close);

      const stroke = InkStroke(
        color: '#38BDF8',
        points: [PdfPoint(x: 10, y: 20), PdfPoint(x: 30, y: 40)],
      );
      cubit.addInkStroke(1, stroke);
      expect(_deckOf(workspace).inkStrokes.keys, ['2']);
      expect(cubit.inkForSlide(1), hasLength(1));
      expect(cubit.inkForSlide(0), isEmpty);

      cubit.clearInkForSlide(1);
      expect(cubit.inkForSlide(1), isEmpty);
      expect(_deckOf(workspace).inkStrokes.keys, ['2']);
    });

    test('addSlide uses web defaults and renumbers after duplicate/move/delete',
        () {
      final workspace = _workspace();
      final cubit = PptViewerCubit(workspace: workspace, docId: 'doc-ppt');
      addTearDown(cubit.close);

      cubit.addSlide(layout: SlideLayoutKind.metrics);
      expect(_deckOf(workspace).slides, hasLength(3));
      expect(cubit.state.currentSlide, 2);
      final added = _deckOf(workspace).slides[2];
      expect(added.slideNumber, 3);
      expect(added.title, 'Slide 3 Key Takeaways');
      expect(added.themeVariant, SlideThemeVariant.emerald);
      expect(added.footerLeft, 'Deck.pptx');
      expect(added.footerRight, 'Slide 3');
      expect(added.metrics, isNotEmpty);

      cubit.duplicateSlide(0);
      var slides = _deckOf(workspace).slides;
      expect(slides, hasLength(4));
      expect(slides[1].title, 'Welcome (Copy)');
      expect(slides.map((s) => s.slideNumber), [1, 2, 3, 4]);
      expect(cubit.state.currentSlide, 1);

      cubit.moveSlide(0, 1);
      slides = _deckOf(workspace).slides;
      expect(slides.map((s) => s.title).toList(), [
        'Welcome (Copy)',
        'Welcome',
        'Roadmap',
        'Slide 3 Key Takeaways',
      ]);
      expect(slides.map((s) => s.slideNumber), [1, 2, 3, 4]);
      expect(cubit.state.currentSlide, 1);

      cubit.moveSlide(0, -1);
      cubit.deleteSlide(3);
      expect(_deckOf(workspace).slides, hasLength(3));

      cubit.deleteSlide(0);
      cubit.deleteSlide(0);
      expect(_deckOf(workspace).slides, hasLength(1));
      cubit.deleteSlide(0);
      expect(_deckOf(workspace).slides, hasLength(1));
    });

    test('exportPdf respects speaker-notes toggle', () async {
      final cubit = PptViewerCubit(
        workspace: _workspace(),
        docId: 'doc-ppt',
      );
      addTearDown(cubit.close);

      final withNotes = await cubit.exportPdf();
      final withoutNotes = await cubit.exportPdf(includeNotes: false);
      expect(utf8.decode(withNotes.sublist(0, 5)), '%PDF-');
      // 2 slides + 1 notes page (second slide has no notes) vs 2 slides.
      expect(
        RegExp(r'/Type\s*/Page\b')
            .allMatches(latin1.decode(withNotes, allowInvalid: true))
            .length,
        3,
      );
      expect(
        RegExp(r'/Type\s*/Page\b')
            .allMatches(latin1.decode(withoutNotes, allowInvalid: true))
            .length,
        2,
      );
    });

    test('moveCurrentSlide navigates within bounds', () {
      final cubit = PptViewerCubit(
        workspace: _workspace(currentSlide: 0),
        docId: 'doc-ppt',
      );
      addTearDown(cubit.close);

      cubit.moveCurrentSlide(1);
      expect(cubit.state.currentSlide, 1);
      cubit.moveCurrentSlide(5);
      expect(cubit.state.currentSlide, 1);
      cubit.setCurrentSlide(-3);
      expect(cubit.state.currentSlide, 0);
    });
  });
}
