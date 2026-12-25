# Contract: CreateDocumentModal.tsx (web) → Flutter port

Source: `D:\Front-End\My_Projects\Fily-web\src\components\CreateDocumentModal.tsx` (664 lines, read in full).
Port target: `lib/features/hub/create_document_modal.dart`. Strings verbatim `[EN, AR]`.

## Props
```ts
onClose: () => void;
onCreate: (doc: FilyDocument) => void;
onImportDeviceFiles?: (files: FileList) => Promise<void>;  // hub passes handleDeviceFiles
onOpenImagesToPdf?: () => void;
onOpenZipExtractor?: () => void;
```
Local state: `format: DocFormat` (default `'pdf'`), `templateMode: 'standard' | 'template'` (default `'standard'`), `title: ''`, `isImporting: bool`, `importError: string | null`. Escape → onClose (blocked while `isImporting`).

## `handleCreate` — EXACT payload (must be 1:1)
```
fallbackTitle (templateMode==='template') : pdf→'Service_Agreement_Template' · word→'Project_Proposal_Template' · excel→'Monthly_Budget_Tracker' · ppt→'Quarterly_Pitch_Deck'
else standard: 'Untitled_{FORMAT uppercase}'
rawName = title.trim() || fallbackTitle
ext = pdf '.pdf' | word '.docx' | excel '.xlsx' | ppt '.pptx'
finalName = rawName endsWith ext ? rawName : rawName + ext
id = 'doc-{Date.now()}'
newDoc = { id, name: finalName, format,
  sizeLabel: '240 KB', editedLabel: 'Just now',
  metaExtra: pdf '2 pages' | word template '3 sections' / standard '1 section' | excel 'Sheet 1 Active' | ppt template '3 slides' / standard '2 slides',
  pinned: false, drive: 'local' }
```

### PDF data (`pdfData`) — both pages share `headerLeft = finalName minus .pdf, uppercased`, `headerRight: 'DOC-2026'`
- `totalPages: 2, currentPage: 1, signed: false, needsCounterSign: true, notes:[], strokes:[], textBoxes:[], stamps:[], signatures:[], highlights:{}`
- Page 1 sections:
  - template: ① `1. PARTIES & EFFECTIVE DATE` / `This Service Agreement is entered into as of the effective date below between Provider and Client under mutually agreed deliverables and confidentiality protections.` ② `2. DELIVERABLES & TIMELINE` / `All deliverables undergo review within 5 business days. Revisions are tracked inside Fily before final sign-off.`
  - standard: ① `SECTION 1. DOCUMENT OVERVIEW` / `Click Annotate or Sign & Fill to add highlights, sticky notes, freehand ink, stamps, or verified electronic signatures to this document.`
- Page 2 (both modes): `SECTION 2. APPROVAL & EXECUTION` / `Authorized signers may place an electronic signature block below before exporting.`

### Word data (`wordData`)
- `title = rawName minus .docx`
- `subtitle`: template `Structured Proposal Template · Ready to edit` / standard `Created in Fily Word Editor · Just now`
- sections (ids `sec-{ms}-1..3` template / `sec-{ms}` standard):
  - template: ① `1. Executive Summary` / `Outline the core objective, expected outcomes, and target milestones in concise paragraphs.` ② `2. Scope & Deliverables` / `• Phase 1: Discovery & architecture planning\n• Phase 2: Execution & verification\n• Phase 3: Handover & documentation` ③ `3. Next Steps` / `Approve timeline and assign owners before exporting to PDF or DOCX.`
  - standard: ① `1. Overview` / `Start typing or editing your document sections here. Add review comments in the side panel or export directly.`
- `comments: []`

### Excel data (`excelData`)
- template: `activeSheet: 'Budget 2026'`, cols `[Category, Planned, Actual, Variance]`, rows:
  `['Infrastructure','1200','1140','=B1-C1']`, `['Design & Research','850','790','=B2-C2']`, `['Operations','600','620','=B3-C3']`, `['Marketing','950','880','=B4-C4']`, `['Totals','=SUM(B1:B4)','=SUM(C1:C4)','=SUM(D1:D4)']`
- standard: `activeSheet: 'Sheet 1'`, cols `[Item, Qty, Unit Price, Total]`, rows:
  `['Design License','4','120','=B1*C1']`, `['Cloud Storage','12','45','=B2*C2']`, `['Grand Total','','','=SUM(D1:D2)']`

### PPT data (`pptData`)
- `themeName: 'Modern Pitch', aspectRatio: '16:9 HD', currentSlide: 1, inkStrokes: {}`
- Slides (ids `slide-{ms}-{n}`):
  1. `kicker 'FILY PRESENTATION'`, `title = rawName minus .pptx`, `subtitle 'Editable slide deck created in Fily Studio'`, `footerLeft 'Created Today'`, `footerRight 'Draft'`, notes `Introduce the presentation objectives and walk through key highlights.`, theme `indigo`
  2. `kicker 'KEY METRICS'`, `title 'Quarterly Performance Summary'`, metrics: `Adoption 94% +12% MoM` / `Docs Processed 18.2K +28% QoQ` / `CSAT Score 4.9/5 Verified (accent: true)`, `footerLeft 'Fily Deck Builder'`, `footerRight 'Slide 2'`, notes `Highlight adoption and user satisfaction metrics.`, theme `slate`
  3. (template only) `kicker 'ROADMAP'`, `title 'Next Quarter Priorities'`, bullets `Expand automated format conversion workflows` / `Deliver real-time review & signature sign-off` / `Standardize bilingual RTL & LTR templates`, `footerRight 'Slide 3'`, notes `Walk stakeholders through upcoming milestones.`, theme `indigo`
- Then `onCreate(newDoc)`.

## `handleFileImport`
If `onImportDeviceFiles` given: `onClose()` → `await onImportDeviceFiles(files)` (hub pipeline). Else: single `parseDeviceFile(files[0])` → `onCreate(doc)`; error → `importError = err.message ?? 'Unable to parse this format.'` (web: `'Unable to parse this file format.'`).

## Format option cards (2×2 grid, p-3 rounded-xl border)
| id | label | desc | icon | active tint |
|---|---|---|---|---|
| pdf | `PDF Document`/`مستند PDF` | `Annotate & e-sign`/`تعديل وتوقيع إلكتروني` | FileText | border+bg doc-pdf |
| word | `Word Doc`/`مستند Word` | `Rich text & comments`/`نصوص وتعليقات` | FilePenLine | doc-word |
| excel | `Excel Sheet`/`جدول Excel` | `Tables & formulas`/`جداول وصيغ آمنة` | FileSpreadsheet | doc-excel |
| ppt | `Presentation`/`عرض تقديمي` | `16:9 slide deck`/`شرائح 16:9 تفاعلية` | Presentation | doc-ppt |

Selected card: format border + format-container 50% bg + format text; unselected: outline-variant border + container-low bg. Icon 20 mb-1.5; label 12 font-label bold; desc 11 opacity-80.

## Template mode toggle row
Left: `Sparkles` 14 accent + `Starting Content`/`محتوى البداية` (12 semibold). Right: two buttons (data-testid `template-mode-{standard|template}`, aria-pressed): `Blank`/`أساسي` and `Pro Template`/`قالب جاهز`; active = accent bg white, inactive container-low + border variant.

## Template preview panel (only when `templateMode==='template'`; data-testid `template-preview-panel`)
rounded-xl border container-low p-3.5 space-y-2.5:
- Header: `Eye` 14 accent + `Template Preview`/`معاينة القالب الجاهز` (12 bold) + right 11 tabular variant:
  - pdf: `Service Agreement · 2 pages`/`اتفاقية خدمات · صفحتان`
  - word: `Project Proposal · 3 sections`/`مقترح مشروع · 3 أقسام`
  - excel: `Budget 2026 · 5 rows · Formulas`/`ميزانية 2026 · 5 صفوف · معادلات`
  - ppt: `Quarterly Pitch · 3 slides`/`عرض ربع سنوي · 3 شرائح`
- Body per format (dir=ltr, white card, 10–11px): static mock — pdf: header row `{title||'Service_Agreement_Template' minus .pdf, uppercase}` + `DOC-2026`, the 2 sample headings + 2-line bodies, dashed footer `Page 2 · Approval & Electronic Signature Block`; word: title (doc-word color) + `Structured Proposal Template · Ready to edit` + 4 sample lines; excel: 4-col table (emerald header `Category/Planned/Actual/Variance`) + 4 mock rows + `Totals (=SUM)` row; ppt: 3 mini slides (indigo-950/slate-900/indigo-900) with `SLIDE 1 · TITLE`/`SLIDE 2 · METRICS`/`SLIDE 3 · ROADMAP` + `94% · 18.2K · 4.9/5` / `Workflows · Sign-off · RTL/LTR`.

## Name field
Label `Document Name`/`اسم المستند` (12 semibold); input h-11 rounded-xl container-low border, placeholder `{t('e.g.','مثال:')} Service_Contract_2026{ext}`.

## Create button
w-full h-11 rounded-xl accent: `Create & Open`/`إنشاء وفتح`.

## Footer (border-t, space-y-2)
- Hidden file input: accept `.zip,.pdf,.docx,.xlsx,.xls,.csv,.txt,.md,.markdown,.json,.html,.htm,.png,.jpg,.jpeg,.webp,.gif,.bmp,.svg`, multiple.
- Dashed import button (h-11 rounded-xl dashed outline border, container bg): `Upload` accent + `Open file, image, or .zip (.pdf, .docx, .xlsx, .zip)`/`فتح ملف أو صورة أو أرشيف (.pdf, .docx, .xlsx, .zip)`; importing → spinner + `Reading file from device...`/`جارٍ قراءة الملف من الجهاز...`.
- If `onOpenZipExtractor` (data-testid `create-open-zip-btn`): h-10 `FileArchive` amber + `Open & Extract .zip Archive`/`فتح واستخراج أرشيف .zip`.
- If `onOpenImagesToPdf`: h-10 `ImagePlus` accent + `Convert Multiple Images → Combined PDF`/`تحويل عدة صور ← ملف PDF واحد`.
- `importError` shown 12 doc-pdf font-label.

## Dialog chrome
Mobile: bottom sheet (round-t-3xl); desktop: centered max-w-lg (round-2xl); max-h 92vh scroll; p-5; surface bg, outline-variant border; title 18 bold `New or Import Device File`/`إنشاء مستند أو استيراد من الجهاز`; X round 9×9 (aria `Close modal`/`إغلاق النافذة`).

## Flutter notes
- `FilyDocument` + all nested models exist (Phase 0). Build payloads straight from the literals above.
- Import button → `file_picker.pickFiles(withData: true)` → map to hub pipeline (`handleDeviceFiles` equivalent).
- `onOpenImagesToPdf`/`onOpenZipExtractor` → Phase 1: wire to converter/zip stubs per plan (deep-link stubs), or omit props if plan defers.
