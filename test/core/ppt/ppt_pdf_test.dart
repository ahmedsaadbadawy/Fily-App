import 'dart:convert';

import 'package:fily/core/models/ppt_models.dart';
import 'package:fily/core/ppt/ppt_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

PptData _deck({required bool withNotes}) => PptData(
      themeName: 'Fily Deck',
      aspectRatio: '16:9',
      currentSlide: 0,
      slides: [
        const PresentationSlide(
          id: 's1',
          slideNumber: 1,
          kicker: 'Q4 Review',
          title: 'Revenue Growth',
          subtitle: 'Annual highlights',
          bullets: ['Expanded to 3 markets', 'Retention up 12%'],
          secondaryBullets: ['Net revenue retention'],
          metrics: [
            SlideMetric(
              label: 'ARR',
              value: '\$4.2M',
              delta: '+32% YoY',
              accent: true,
            ),
          ],
          shapes: [
            SlideOverlayElement(
              id: 'o1',
              kind: SlideOverlayKind.callout,
              x: 10,
              y: 70,
              widthPct: 30,
              color: '#ffffff',
              text: 'Key highlight',
            ),
          ],
          footerLeft: 'Fily Inc.',
          footerRight: 'Confidential',
          speakerNotes: 'Walk through the growth drivers slowly.',
          themeVariant: SlideThemeVariant.indigo,
        ),
        const PresentationSlide(
          id: 's2',
          slideNumber: 2,
          kicker: 'الخطة',
          title: 'الربع القادم',
          bullets: ['توسيع الفريق'],
          footerLeft: 'Fily',
          footerRight: '',
          speakerNotes: '',
          themeVariant: SlideThemeVariant.emerald,
        ),
        const PresentationSlide(
          id: 's3',
          slideNumber: 3,
          kicker: 'Risks',
          title: 'Risk Register',
          footerLeft: 'Fily',
          footerRight: 'Internal',
          speakerNotes: 'Mention mitigation owners.',
          themeVariant: SlideThemeVariant.crimson,
        ),
      ],
    );

void main() {
  test('builds a landscape 16:9 PDF deck with one page per slide', () async {
    final data = _deck(withNotes: false);
    final bytes = await PptDeckPdf.build(data, includeNotes: false);
    expect(bytes.length, greaterThan(1000));
    expect(utf8.decode(bytes.sublist(0, 5)), '%PDF-');
    final text = latin1.decode(bytes, allowInvalid: true);
    // Three slide pages, no notes pages.
    expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, 3);
    expect(PptDeckPdf.slideFormat.width / PptDeckPdf.slideFormat.height,
        closeTo(16 / 9, 0.001));
  });

  test('notes toggle appends speaker-notes pages', () async {
    final data = _deck(withNotes: true);
    final withNotes = await PptDeckPdf.build(data, includeNotes: true);
    final text = latin1.decode(withNotes, allowInvalid: true);
    // 3 slide pages + 2 notes pages (slide 2 has no notes).
    expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, 5);
    final without = await PptDeckPdf.build(data, includeNotes: false);
    expect(withNotes.length, greaterThan(without.length));
  });

  test('empty deck still produces a valid PDF document', () async {
    const empty = PptData(
      themeName: 'Empty',
      aspectRatio: '16:9',
      currentSlide: 0,
      slides: [],
    );
    final bytes = await PptDeckPdf.build(empty);
    expect(utf8.decode(bytes.sublist(0, 5)), '%PDF-');
  });
}
