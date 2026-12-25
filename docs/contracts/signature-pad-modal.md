# Contract: SignaturePadModal.tsx (web) → Flutter port

Source: `D:\Front-End\My_Projects\Fily-web\src\components\SignaturePadModal.tsx` (262 lines, read in full).
Port target: `lib/features/hub/signature_pad_modal.dart`. Strings verbatim `[EN, AR]`.

## Props
```ts
defaultName: string;               // user.name (web passes 'Guest' on web)
defaultColorHex?: string;          // default '#0F172A' (slate-900)
onClose: () => void;
onSave: (signature: SavedSignature) => void;
```

## Local state
- `tab: 'draw' | 'type'` — default 'draw'
- `typedName: string` — init `defaultName || 'Alexander Wright'` (NOTE: placeholder is also 'Alexander Wright'; the initial VALUE is the defaultName or 'Alexander Wright')
- `hasDrawn: bool` — draw-tab save gate; reset by Clear
- Canvas 2D: stroke `defaultColorHex`, **lineWidth 2.6**, lineCap/lineJoin round
- Canvas element: `width=380 height=150` (device pixels) shown at `w-full h-36` (144 css px) → coordinate scaling `canvas.width/rect.width`
- White pad, dashed 2px border (border-light-outline), rounded-xl, `touch-none cursor-crosshair`

## Behavior
- Escape → onClose.
- startDraw: setDrawing, hasDrawn=true, beginPath+moveTo. moveDraw (only while drawing): lineTo+stroke. end: stop.
- Clear: clearRect full canvas + hasDrawn=false.
- **Save** (`handleSave`):
  - `dateLabel = new Date().toLocaleDateString('en-US', {month:'short', day:'numeric', year:'numeric'})` → e.g. "Dec 17, 2026" (ALWAYS en-US, not localized)
  - draw tab: require `hasDrawn`; → `{ id: 'sig-${Date.now()}', name: typedName.trim() || 'Handwritten Signature', createdAt: dateLabel, style:'drawn', dataUrl: canvas.toDataURL('image/png'), color: defaultColorHex }`
  - type tab: require non-empty `typedName.trim()`; → `{ id:'sig-${Date.now()}', name: trimmed, createdAt: dateLabel, style:'typed', typedText: trimmed, color: defaultColorHex }`
  - `color` is ALWAYS `defaultColorHex` (no color picker in this modal).
- Save button disabled: draw tab → `!hasDrawn`; type tab → `!typedName.trim()` (disabled opacity-40).

## Layout (bottom sheet mobile / centered max-w-md desktop; p-5; gap-4)
1. **Header**: title 18 bold `t('Create e-Signature','إنشاء توقيع إلكتروني')` + 9×9 round X (aria `t('Close signature creator','إغلاق منشئ التوقيع')`).
2. **Mode switcher**: grid 2 cols, p-1, bg surface-container (dark surface-container-low), rounded-xl; each button py-2 px-3 rounded-lg 12 font-label semibold, icon 14:
   - draw: `PenTool` + `t('Draw Signature','رسم التوقيع')`; active = surface bg (dark surface-container-high) + shadow-xs
   - type: `Type` + `t('Type Signature','كتابة التوقيع')`; inactive = variant text
3. **Name field**: label 12 semibold `t('Signer Full Name','الاسم الكامل للموقّع')`; input h-10 rounded-xl container-low (dark surface) border, placeholder `t('Alexander Wright','اكتب اسمك الكامل')`.
4. **Draw tab body** (space-y-2):
   - Row: left 12 variant `t('Sign inside the pad below','وقّع داخل المربع أدناه')`; right accent link 12 semibold: `Eraser` 14 + `t('Clear','مسح')` (underline on hover).
   - Pad: rounded-xl, **2px dashed** border (light-outline / dark-outline), **white bg**, h-36 (144px), overflow hidden, full width.
   **type tab body**: p-6 rounded-xl outline border, **white bg**, centered: Caveat (var --font-signature) 30px (`text-3xl`), color `defaultColorHex`, select-none: `typedName || t('Your Signature','توقيعك')`.
5. **Footer** (gap-2, pt-2):
   - Cancel: flex-1 h-11 rounded-xl outline (light-outline) 14 font-label semibold → onClose
   - Save: flex-1 h-11 rounded-xl accent (hover blue-700) white 14 font-label semibold, `Check` 16 + `t('Save Signature','حفظ التوقيع')` → handleSave; disabled opacity-40 per gate above.

## Flutter notes
- Canvas: `CustomPaint` with `CustomPainter` OR a `CustomPaint` + `Listener`/`GestureDetector` writing to a `PaintingRecording`; export PNG via `toImageBytes`/`toByteData` on a `RenderRepaintBoundary` wrapping the paint layer. Stored as `dataUrl` — web stores a base64 data URL string; Dart should encode PNG bytes → base64 data URL (`data:image/png;base64,...`) to keep 1:1 with the model + vault JSON.
- Date label: format `en_US short month, numeric day, numeric year` manually (e.g. `intl` DateFormat('MMM d, yyyy', 'en_US') or a tiny month array) — do NOT use the app locale.
- `SavedSignature` freezed model: required `id/name/createdAt/style`; optional `dataUrl/typedText/color` (re-verify exact field names in workspace_models.dart before coding).
- Signature font: `FilyTypography.signature(size:, color:)` (Caveat 700).
- Stroke width 2.6 → `painter.strokeWidth = 2.6`, `strokeCap = StrokeCap.round`, `strokeJoin = StrokeJoin.round`, white background behind.

## New locale keys
Create e-Signature/إنشاء توقيع إلكتروني · Close signature creator/إغلاق منشئ التوقيع · Draw Signature/رسم التوقيع · Type Signature/كتابة التوقيع · Signer Full Name/الاسم الكامل للموقّع · Alexander Wright/اكتب اسمك الكامل · Sign inside the pad below/وقّع داخل المربع أدناه · Clear/مسح · Your Signature/توقيعك · Save Signature/حفظ التوقيع.
