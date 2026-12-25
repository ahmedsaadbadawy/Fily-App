import 'package:fily/core/doc/document_mutations.dart';
import 'package:fily/core/models/excel_models.dart';
import 'package:fily/core/models/ppt_models.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:flutter_test/flutter_test.dart';

ExcelData _baseExcel() => const ExcelData(
      activeSheet: 'Sheet1',
      columns: ['Item', 'Qty', 'Price'],
      rows: [
        ['Apple', '2', '3'],
        ['Pear', '5', '4'],
      ],
    );

PresentationSlide _slide(String id, int n, {String title = 'T'}) =>
    PresentationSlide(
      id: id,
      slideNumber: n,
      kicker: 'Q1',
      title: title,
      bullets: const ['a', 'b'],
      metrics: const [
        SlideMetric(label: 'Rev', value: '10', delta: '+1'),
      ],
      shapes: const [
        SlideOverlayElement(
          id: 's1',
          kind: SlideOverlayKind.rect,
          x: 1,
          y: 2,
          widthPct: 10,
          color: '#000000',
        ),
      ],
      footerLeft: 'F',
      footerRight: 'R',
      speakerNotes: 'notes',
      themeVariant: SlideThemeVariant.indigo,
    );

void main() {
  group('reorderArray', () {
    test('moves items and returns a copy for invalid/no-op inputs', () {
      expect(reorderArray(['a', 'b', 'c', 'd'], 0, 2), ['b', 'c', 'a', 'd']);
      expect(reorderArray(['a', 'b', 'c', 'd'], 3, 1), ['a', 'd', 'b', 'c']);
      final src = ['a', 'b'];
      final same = reorderArray(src, 1, 1);
      expect(same, ['a', 'b']);
      expect(identical(same, src), isFalse);
      expect(reorderArray(src, -1, 1), ['a', 'b']);
      expect(reorderArray(src, 0, 5), ['a', 'b']);
    });
  });

  group('Word mutations', () {
    const sections = [
      WordSection(id: 's1', heading: 'One', body: 'B1'),
      WordSection(id: 's2', heading: 'Two', body: 'B2'),
      WordSection(id: 's3', heading: 'Three', body: 'B3'),
    ];

    test('moveWordSection moves by id up/down and guards boundaries', () {
      expect(moveWordSection(sections, 's2', -1).map((s) => s.id),
          ['s2', 's1', 's3']);
      expect(moveWordSection(sections, 's2', 1).map((s) => s.id),
          ['s1', 's3', 's2']);
      expect(moveWordSection(sections, 's1', -1).map((s) => s.id),
          ['s1', 's2', 's3']);
      expect(moveWordSection(sections, 's3', 1).map((s) => s.id),
          ['s1', 's2', 's3']);
      expect(moveWordSection(sections, 'missing', 1).map((s) => s.id),
          ['s1', 's2', 's3']);
    });

    test('duplicateWordSection inserts a clone after the source', () {
      final next = duplicateWordSection(sections, 's1', 's1-copy');
      expect(next.map((s) => s.id), ['s1', 's1-copy', 's2', 's3']);
      expect(next[1].heading, 'One (Copy)');
      expect(next[1].body, 'B1');

      final custom =
          duplicateWordSection(sections, 's2', 'dup', '— Copy');
      expect(custom[2].heading, 'Two — Copy');
      expect(custom[2].body, 'B2');

      final noHeading = duplicateWordSection(
        const [WordSection(id: 'x', heading: '', body: '')],
        'x',
        'y',
        'Clone',
      );
      expect(noHeading[1].heading, 'Clone');

      // Unknown id returns a copy unchanged.
      expect(duplicateWordSection(sections, 'nope', 'z').length, 3);
    });
  });

  group('Excel mutations', () {
    test('normalizeExcelSheets builds/refreshes active sheet deeply', () {
      final fromFlat = normalizeExcelSheets(_baseExcel());
      expect(fromFlat.length, 1);
      expect(fromFlat.first.name, 'Sheet1');
      expect(fromFlat.first.columns, ['Item', 'Qty', 'Price']);
      expect(fromFlat.first.rows, _baseExcel().rows);

      // Deep copied: mutating source rows does not affect sheet.
      final excel = _baseExcel();
      final sheets = normalizeExcelSheets(excel);
      sheets.first.rows[0][0] = 'Mutated';
      expect(_baseExcel().rows[0][0], 'Apple');

      // Empty active sheet name falls back to Sheet1.
      final unnamed = normalizeExcelSheets(
        const ExcelData(activeSheet: '', columns: [], rows: []),
      );
      expect(unnamed.first.name, 'Sheet1');

      // Multi-sheet: active sheet synced from top-level columns/rows.
      final multi = _baseExcel().copyWith(
        activeSheet: 'Second',
        columns: ['A', 'B'],
        rows: [
          ['1', '2'],
        ],
        sheets: [
          const ExcelSheet(
            name: 'First',
            columns: ['X'],
            rows: [
              ['9'],
            ],
          ),
          const ExcelSheet(name: 'Second', columns: ['old'], rows: []),
        ],
      );
      final synced = normalizeExcelSheets(multi);
      expect(synced[0].columns, ['X']);
      expect(synced[0].rows, [
        ['9'],
      ]);
      expect(synced[1].columns, ['A', 'B']);
      expect(synced[1].rows, [
        ['1', '2'],
      ]);
    });

    test('syncActiveExcelSheet updates top-level and active sheet', () {
      final multi = addExcelSheet(_baseExcel());
      final next = syncActiveExcelSheet(multi, ['N1', 'N2'], [
        ['c1', 'c2'],
      ]);
      expect(next.columns, ['N1', 'N2']);
      expect(next.rows, [
        ['c1', 'c2'],
      ]);
      expect(next.sheets!.length, 2);
      expect(next.sheets!.last.columns, ['N1', 'N2']);
      expect(next.sheets!.last.rows, [
        ['c1', 'c2'],
      ]);
      expect(next.sheets!.first.columns, ['Item', 'Qty', 'Price']);
    });

    test('addExcelSheet generates names and switches active sheet', () {
      final first = addExcelSheet(_baseExcel());
      expect(first.activeSheet, 'Sheet2');
      expect(first.sheets!.length, 2);
      expect(first.columns, ['Column A', 'Column B', 'Column C']);
      expect(first.rows, [
        ['', '', ''],
        ['', '', ''],
      ]);

      // Requested free name is honored.
      final named = addExcelSheet(_baseExcel(), '  Summary ');
      expect(named.activeSheet, 'Summary');

      // Requested duplicate falls back to skipping to the next free index.
      // normalized.length = 2 => idx starts at 3, 'Sheet2' is taken => idx 4.
      final dup = addExcelSheet(
        addExcelSheet(_baseExcel()),
        'Sheet2',
      );
      expect(dup.activeSheet, 'Sheet4');
      expect(dup.sheets!.map((s) => s.name), ['Sheet1', 'Sheet2', 'Sheet4']);
    });

    test('duplicateExcelSheet clones active sheet data with unique names', () {
      final once = duplicateExcelSheet(_baseExcel());
      expect(once.activeSheet, 'Sheet1 Copy');
      expect(once.columns, ['Item', 'Qty', 'Price']);
      expect(once.rows, [
        ['Apple', '2', '3'],
        ['Pear', '5', '4'],
      ]);
      expect(once.sheets!.length, 2);

      // Clone is independent.
      once.rows[0][0] = 'Changed';
      expect(once.sheets!.first.rows[0][0], 'Apple');

      // Second duplicate gets suffix 2.
      final twice = duplicateExcelSheet(once);
      expect(twice.activeSheet, 'Sheet1 Copy Copy');
      // Duplicating the already-copied active sheet uses its own name.
      final thrice = duplicateExcelSheet(twice);
      expect(thrice.activeSheet, 'Sheet1 Copy Copy Copy');
    });

    test('renameExcelSheet renames only the active sheet', () {
      final renamed = renameExcelSheet(_baseExcel(), ' Budget ');
      expect(renamed.activeSheet, 'Budget');
      expect(renamed.sheets!.single.name, 'Budget');

      // no-ops
      expect(renameExcelSheet(_baseExcel(), '   ').activeSheet, 'Sheet1');
      expect(renameExcelSheet(_baseExcel(), 'Sheet1').activeSheet, 'Sheet1');

      final multi = addExcelSheet(_baseExcel(), 'Extra');
      final collision = renameExcelSheet(multi, 'Sheet1');
      expect(collision.activeSheet, 'Extra');
      expect(collision.sheets!.map((s) => s.name), ['Sheet1', 'Extra']);
    });

    test('deleteExcelSheet removes sheet and guards the last sheet', () {
      final multi = addExcelSheet(_baseExcel());
      expect(multi.sheets!.map((s) => s.name), ['Sheet1', 'Sheet2']);
      final deleted = deleteExcelSheet(multi, 'Sheet1');
      expect(deleted.sheets!.map((s) => s.name), ['Sheet2']);
      expect(deleted.activeSheet, 'Sheet2');
      expect(deleted.columns, ['Column A', 'Column B', 'Column C']);
      // Deleting the only sheet is a no-op.
      expect(deleteExcelSheet(deleted, 'Sheet2').sheets!.length, 1);
      // Deleting a missing name is a no-op.
      expect(deleteExcelSheet(multi, 'Nope').sheets!.length, 2);
    });

    test('row insert/delete/move keep active sheet synced', () {
      final inserted = insertExcelRowAt(_baseExcel(), 1, ['Kiwi', '7', '2']);
      expect(inserted.rows, [
        ['Apple', '2', '3'],
        ['Kiwi', '7', '2'],
        ['Pear', '5', '4'],
      ]);
      expect(inserted.sheets!.single.rows, inserted.rows);

      // clamping + default blank cells
      final insertedStart = insertExcelRowAt(_baseExcel(), -5);
      expect(insertedStart.rows.first, ['', '', '']);
      expect(insertedStart.rows.length, 3);
      final insertedEnd = insertExcelRowAt(_baseExcel(), 99, ['x']);
      expect(insertedEnd.rows.last, ['x', '', '']);
      expect(insertedEnd.rows.length, 3);

      final deleted = deleteExcelRowAt(_baseExcel(), 0);
      expect(deleted.rows, [
        ['Pear', '5', '4'],
      ]);
      // Never delete the last row / invalid index.
      expect(deleteExcelRowAt(deleted, 0).rows.length, 1);
      expect(deleteExcelRowAt(_baseExcel(), 9).rows.length, 2);

      final moved = moveExcelRow(_baseExcel(), 0, 1);
      expect(moved.rows, [
        ['Pear', '5', '4'],
        ['Apple', '2', '3'],
      ]);
      expect(moved.sheets!.single.rows, moved.rows);
      expect(moveExcelRow(_baseExcel(), 0, -1).rows, _baseExcel().rows);
    });

    test('column insert/rename/delete keep rows aligned', () {
      final inserted = insertExcelColumnAt(_baseExcel(), 1, 'Note');
      expect(inserted.columns, ['Item', 'Note', 'Qty', 'Price']);
      expect(inserted.rows, [
        ['Apple', '', '2', '3'],
        ['Pear', '', '5', '4'],
      ]);
      expect(inserted.sheets!.single.columns, inserted.columns);

      final insertedDefault = insertExcelColumnAt(_baseExcel(), 99);
      expect(insertedDefault.columns.last, 'Column 4');
      expect(insertedDefault.rows.first.last, '');

      final renamed = renameExcelColumnAt(_baseExcel(), 2, 'Unit Price');
      expect(renamed.columns, ['Item', 'Qty', 'Unit Price']);
      expect(renamed.rows, _baseExcel().rows);
      expect(renameExcelColumnAt(_baseExcel(), 9, 'x').columns,
          _baseExcel().columns);

      final deleted = deleteExcelColumnAt(_baseExcel(), 1);
      expect(deleted.columns, ['Item', 'Price']);
      expect(deleted.rows, [
        ['Apple', '3'],
        ['Pear', '4'],
      ]);
      expect(deleted.sheets!.single.rows, deleted.rows);
      // Never delete last column / invalid index.
      final oneCol = deleteExcelColumnAt(_baseExcel(), 0);
      expect(oneCol.columns, ['Qty', 'Price']);
      final last = deleteExcelColumnAt(
        const ExcelData(
          activeSheet: 'S',
          columns: ['Only'],
          rows: [
            ['v'],
          ],
        ),
        0,
      );
      expect(last.columns, ['Only']);
      expect(deleteExcelColumnAt(_baseExcel(), 9).columns,
          _baseExcel().columns);
    });

    test('switchExcelSheet activates target and syncs edits', () {
      final multi = addExcelSheet(_baseExcel());
      final back = switchExcelSheet(multi, 'Sheet1');
      expect(back.activeSheet, 'Sheet1');
      expect(back.columns, ['Item', 'Qty', 'Price']);
      expect(back.rows, _baseExcel().rows);
      // The temp sheet's data persists in sheets.
      final temp = back.sheets!.firstWhere((s) => s.name == 'Sheet2');
      expect(temp.columns, ['Column A', 'Column B', 'Column C']);
      // Missing target leaves the active sheet unchanged.
      expect(switchExcelSheet(multi, 'Nope').activeSheet, multi.activeSheet);
    });
  });

  group('PPT mutations', () {
    test('renumberSlides renumbers sequentially', () {
      final slides = renumberSlides([
        _slide('a', 9),
        _slide('b', 3),
        _slide('c', 0),
      ]);
      expect(slides.map((s) => s.slideNumber), [1, 2, 3]);
      expect(slides.map((s) => s.id), ['a', 'b', 'c']);
    });

    test('clonePresentationSlide deep-copies collections and updates ids', () {
      final src = _slide('a', 1);
      final clone = clonePresentationSlide(src, 'b', 2);
      expect(clone.id, 'b');
      expect(clone.slideNumber, 2);
      expect(clone.title, 'T');
      expect(clone.bullets, ['a', 'b']);
      expect(clone.metrics!.length, 1);
      expect(clone.shapes!.length, 1);
      // Cloned collections/items are independent copies.
      expect(clone.bullets, ['a', 'b']);
      expect(identical(clone.metrics![0], src.metrics![0]), isFalse);
      expect(clone.metrics![0].label, 'Rev');
      expect(identical(clone.shapes![0], src.shapes![0]), isFalse);
      expect(clone.shapes![0].color, '#000000');
      // Nullable collections stay null.
      final bare = PresentationSlide(
        id: 'x',
        slideNumber: 1,
        kicker: '',
        title: '',
        footerLeft: '',
        footerRight: '',
        speakerNotes: '',
        themeVariant: SlideThemeVariant.slate,
      );
      final bareClone = clonePresentationSlide(bare, 'y', 2);
      expect(bareClone.bullets, isNull);
      expect(bareClone.secondaryBullets, isNull);
      expect(bareClone.metrics, isNull);
      expect(bareClone.shapes, isNull);
    });

    test('createSlideOverlayElement defaults per kind', () {
      final rect = createSlideOverlayElement(
          SlideOverlayKind.rect, 'r1', '#2563EB');
      expect(rect.id, 'r1');
      expect(rect.kind, SlideOverlayKind.rect);
      expect(rect.x, 42);
      expect(rect.y, 40);
      expect(rect.widthPct, 20);
      expect(rect.heightPct, 14);
      expect(rect.scale, 1);
      expect(rect.rotationDeg, 0);
      expect(rect.color, '#2563EB');
      expect(rect.fillColor, '#2563EB24');

      final circle = createSlideOverlayElement(
          SlideOverlayKind.circle, 'c1', '#D13438');
      expect(circle.widthPct, 14);
      expect(circle.heightPct, 22);
      expect(circle.fillColor, '#D1343824');

      final arrow = createSlideOverlayElement(
          SlideOverlayKind.arrow, 'a1', '#0E7A3E');
      expect(arrow.widthPct, 20);
      expect(arrow.heightPct, 14);

      final badge = createSlideOverlayElement(
          SlideOverlayKind.badge, 'b1', '#0E7A3E',
          text: 'NEW');
      expect(badge.x, 68);
      expect(badge.y, 14);
      expect(badge.widthPct, 18);
      expect(badge.heightPct, 8);
      expect(badge.color, '#ffffff');
      expect(badge.fillColor, '#0E7A3E');
      expect(badge.text, 'NEW');

      final badgeDefault = createSlideOverlayElement(
          SlideOverlayKind.badge, 'b2', '#0E7A3E',
          text: '');
      expect(badgeDefault.text, 'KEY HIGHLIGHT');

      final callout = createSlideOverlayElement(
          SlideOverlayKind.callout, 'o1', '#D32F2F');
      expect(callout.x, 14);
      expect(callout.y, 66);
      expect(callout.widthPct, 32);
      expect(callout.heightPct, 14);
      expect(callout.color, '#D32F2F');
      expect(callout.fillColor, 'rgba(255,255,255,0.92)');
      expect(callout.text, 'Custom Slide Callout');

      final calloutCustom = createSlideOverlayElement(
          SlideOverlayKind.callout, 'o2', '#D32F2F',
          text: 'Watch this');
      expect(calloutCustom.text, 'Watch this');

      final image = createSlideOverlayElement(
          SlideOverlayKind.image, 'i1', '#ffffff',
          imageDataUrl: 'data:image/png;base64,AAAA');
      expect(image.x, 56);
      expect(image.y, 26);
      expect(image.widthPct, 26);
      expect(image.heightPct, 28);
      expect(image.scale, 1);
      expect(image.rotationDeg, 0);
      expect(image.color, '#ffffff');
      expect(image.imageDataUrl, 'data:image/png;base64,AAAA');
      expect(image.fillColor, isNull);
      expect(image.text, isNull);

      final imageNoUrl = createSlideOverlayElement(
          SlideOverlayKind.image, 'i2', '#ffffff');
      expect(imageNoUrl.imageDataUrl, isNull);
    });
  });
}
