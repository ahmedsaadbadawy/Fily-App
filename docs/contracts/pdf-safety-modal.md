# Contract: PdfSafetyModal.tsx (web) → Flutter port

Source: `D:\Front-End\My_Projects\Fily-web\src\components\PdfSafetyModal.tsx` (216 lines, read in full).
Port target: `lib/features/hub/pdf_safety_modal.dart`. Strings are verbatim `[EN, AR]`.

## Props
```ts
scan: PdfPreScanResult; // { fileName, sha256, estimatedPages, riskLevel: 'low'|'medium'|'high',
                        //   findings: string[], hasDigitalSignature, isEncrypted }
passwordError?: string | null;
isOpening: boolean;
onChooseMode: (mode: 'safe-copy'|'rasterized'|'as-is', password?: string) => void;
onCancel: () => void;
```
Local state: `password: string`. Escape (and X) → onCancel, but Escape is blocked while `isOpening`.

## Layout (bottom sheet on mobile / centered max-w-lg desktop; max-h 90vh; p-5; gap-4)

### Header row
- Left column (min-w-0):
  - Chip row: risk badge pill (px-2.5 py-0.5 rounded-full, 11px font-label bold, icon 14):
    - low → `t('Low Risk','مخاطر منخفضة')`, emerald-100/success (dark emerald-900/30), icon `ShieldCheck`
    - medium → `t('Medium Risk','مخاطر متوسطة')`, amber-100/amber-800 (dark amber-900/30, amber-300), icon `AlertTriangle`
    - high → `t('High Risk','مخاطر عالية')`, doc-pdf-container/red (dark red-300), icon `ShieldAlert`
  - If `scan.hasDigitalSignature`: accent chip 11px semibold: `FileCheck2` + `t('Signed PDF','ملف PDF موقّع')`.
  - Title (16 bold, font-headline, truncate): `t('PDF Safety Scan:','فحص أمان PDF:') + ' ' + scan.fileName`
  - Mono line (11px, dir=ltr, variant, truncate): `SHA-256: {sha256.slice(0,24)}… · ~{estimatedPages} {t('pages','صفحات')}`
  (Note: the ellipsis between the hash and `·` is `…`; space after `SHA-256:`.)
- Right: 8×8 round X close (aria `t('Cancel opening PDF','إلغاء فتح PDF')`) → onCancel.

### Inspection Report block
p-3.5 rounded-xl surface-container-low (dark: dark-surface) border outline-variant; title 12 semibold `t('Inspection Report','تقرير الفحص الأمني')`; then ul space-y-1.5, 12px variant text; each finding row: 6px accent dot (mt-1.5) + finding text.
Findings come from `scan.findings` (scanner already produces the empty-case string "No embedded scripts, auto-actions, or risky payloads detected." — see security scanner contract).

### Password block — shown when `scan.isEncrypted || passwordError`
- Label 12 semibold: `Lock` (doc-pdf red) + `t('PDF Password Required','كلمة مرور ملف PDF مطلوبة')`
- Password input h-10 rounded-xl container-low (dark surface) border, placeholder `t('Enter PDF password...','أدخل كلمة مرور PDF...')`, text-sm.
- If passwordError: 12px doc-pdf red `font-label`.

### Actions (space-y-2, top padding 1) — ALL disabled while `isOpening` (opacity-60)
1. **Open Safe Copy** (primary, w-full h-11 rounded-xl accent bg white, 12 font-label semibold, justify-between):
   - start: spinner (when opening) / `ShieldCheck` + label `t('Open Safe Copy','فتح نسخة آمنة')` + (space) `t('(Recommended)','(موصى به)')` **only when `scan.riskLevel !== 'low'`**
   - end caption (10px, opacity-85): `t('Disarms scripts & metadata','تعطيل السكربتات والبيانات الوصفية')`
   - → `onChooseMode('safe-copy', password || undefined)`
2. **Open Rasterized (Maximum Safety)** (w-full h-10 rounded-xl outline + container-low bg, 12 semibold, justify-between):
   - `t('Open Rasterized (Maximum Safety)','فتح كصور فقط (أقصى أمان)')` + end caption 10px variant `t('Image-only pages','صفحات مصوّرة بالكامل')`
   - → `onChooseMode('rasterized', password || undefined)`
3. Row (gap-2, pt-1):
   - **Open as-is**: flex-1 h-9 rounded-xl outline only, 12 font-label medium variant (hover on-surface): `t('Open as-is','فتح كما هو')` → `onChooseMode('as-is', password || undefined)`
   - **Cancel**: flex-1 h-9 rounded-xl outline, 12 font-label medium doc-pdf red: `t('Cancel','إلغاء')` → `onCancel()`

## Flutter notes
- `PdfOpenMode` enum already exists: `asIs`/`safeCopy`/`rasterized` with @JsonValue 'as-is'/'safe-copy'/'rasterized'.
- `PdfPreScanResult` (security_scanner.dart) has the same fields (re-verify names before coding).
- `password || undefined` → pass `null` when empty.
- Bottom sheet on mobile, dialog on desktop/web — use a single centered card (mobile-first) or `showModalBottomSheet`-equivalent; simplest 1:1: centered dialog with rounded-2xl card, full width.
- Spinner: `CircularProgressIndicator` strokeWidth ~2 (web `Loader2 w-4 animate-spin`).

## New locale keys
Low Risk/مخاطر منخفضة · Medium Risk/مخاطر متوسطة · High Risk/مخاطر عالية · Signed PDF/ملف PDF موقّع · PDF Safety Scan:/فحص أمان PDF: · pages/صفحات · Cancel opening PDF/إلغاء فتح PDF · Inspection Report/تقرير الفحص الأمني · PDF Password Required/كلمة مرور ملف PDF مطلوبة · Enter PDF password.../أدخل كلمة مرور PDF... · Open Safe Copy/فتح نسخة آمنة · (Recommended)/(موصى به) · Disarms scripts & metadata/تعطيل السكربتات والبيانات الوصفية · Open Rasterized (Maximum Safety)/فتح كصور فقط (أقصى أمان) · Image-only pages/صفحات مصوّرة بالكامل · Open as-is/فتح كما هو (plus `Cancel`/إلغاء likely already present).
