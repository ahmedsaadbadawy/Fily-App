# Contract: DocumentHub.tsx (web) → Flutter hub port

Source: `D:\Front-End\My_Projects\Fily-web\src\components\DocumentHub.tsx` (2487 lines, read in full).
Port target: `lib/features/hub/`. All strings below are verbatim `[EN, AR]` pairs from `t(en, ar)`.
Dynamic strings shown with `{x}` placeholders.

## 1. Props (all handlers App.tsx supplies)

```ts
user: FilyUser;  // { name, email, isGuest }
documents: FilyDocument[];
signatures: SavedSignature[];
drives: ConnectedDrive[];
theme: 'light' | 'dark';
showAppbarControllers: boolean;
autoScanBeforeOpen: boolean;
alwaysPreviewBeforeDownload: boolean;
sessionLog: SessionActivityEntry[];
getLastActivityMs: () => number;
idleTimeoutSeconds: number;
onToggleTheme(); onToggleShowAppbarControllers(); onToggleAutoScanBeforeOpen(); onToggleAlwaysPreviewBeforeDownload();
onOpenDocument(doc, intent?);
onTogglePin(docId); onRenameDocument(docId, newName); onDuplicateDocument(docId); onDeleteDocument(docId);
onCreateDocument(doc); onAddSignature(sig); onDeleteSignature(sigId);
onToggleDrive(driveId); onResetDemoWorkspace();
onImportWorkspace({ documents, signatures });
onClearSession(); onLogActivity(action, detail); onReplaySplash();
```

Imports of note: `inspectAndParseDeviceFile` (fileParser), `parsePdfWithSafetyPipeline` + `PdfPasswordRequiredError` (pdfEngine), `PdfPreScanResult` (securityScanner), `decryptWorkspacePayload`/`encryptWorkspacePayload`/`triggerSafeDownload` (cryptoWorkspace), modals: CreateDocumentModal, SignaturePadModal, PdfSafetyModal, PdfToolsModal, ExportCenterModal, ConvertCenterModal (+ type `ConvertStudioTab`: `'convert-doc' | 'images-to-pdf'`), ZipArchiveModal (+ `ZipModalPayload`). i18n helpers: `localizeDocMeta`, `localizeDriveName`, `localizeDriveStatus` (see `file-parser.md` §i18n — already in `MetaLocalizer`).

## 2. Local state (→ become `HubCubit` state / local widget state)

- `searchQuery: string`
- `formatFilter: 'all' | DocFormat` — default 'all'
- `activeTab: 'recent' | 'pinned' | 'drive'` — default 'recent' (these are the 3 document-view tabs, NOT the bottom tabs)
- `selectedDriveFilter: DriveSource | 'all'` — default 'all'
- `bottomTab: HubBottomTab` — default 'documents' (documents | quick-edit | signatures | tools)
- `sortBy: 'recent' | 'name' | 'format'` — default 'recent'
- `showSortMenu: bool`; `openMenuDocId: string | null` (per-card dropdown)
- `showCreateModal`, `showSignatureModal`, `showAccountSheet: bool`
- `renamingDoc: FilyDocument | null`; `renameDraft: string`
- `isDraggingFile: bool` (web-only drag&drop — mobile: file picker only, decision recorded in plan)
- `isImportingDeviceFiles: bool` (spinner on Open File FAB)
- `importToast: string | null` — clears after **3200 ms** (`showImportNotice`)
- `backupNotice: string | null` (inline notice under the .fily card, stays until replaced)
- `pendingPdfScan: { file, bytes, scan: PdfPreScanResult, passwordError?: string|null, isOpening: bool } | null`
- `encryptedBackupMode: null | { kind:'export' } | { kind:'import', rawText: string }`
- `backupPassphrase: string`; `backupPassphraseError: string | null`
- `showPdfTools: bool`; `exportModalDoc: FilyDocument | null`
- `convertModalState: { doc: FilyDocument|null, tab: ConvertStudioTab } | null`
- `zipModalPayload: ZipModalPayload | null`; `showEmptyZipModal: bool`

### Effects (web)
- Escape key: closes openMenuDocId + showSortMenu; separate handler: closes encryptedBackupMode → renamingDoc → showAccountSheet (in that priority order).
- Outside mousedown closes menus (skip if target inside `[data-dropdown-root]`).
- Flutter: use `WillPopScope`/back button or just close on scrim tap + X button; keep the Escape behavior where a keyboard is present.

## 3. SessionCountdownBadge (Tools tab, next to activity log title)

Every 1000 ms: `remaining = max(0, idleTimeoutSeconds - floor((now - lastActivityMs)/1000))`.
Renders: `t('Auto-clear in','مسح تلقائي خلال')` + LTR `M:SS` (`floor(remaining/60)` + padded `remaining%60`).
Flutter: `Timer.periodic(1s)` + `FilyTypography.mono` (mono, `text-[11px]`, variant color). Only meaningful in ephemeral mode; hide in offline-vault mode or adapt label (Phase: idle guard already computes countdown — reuse its clock if possible, else local timer fed by `IdlePrivacyGuard`).

## 4. Derived data

```ts
counts = { all: documents.length, pdf|word|excel|ppt: filter(d => d.format===x).length }

filteredDocuments:
  list = documents.filter(doc =>
    (formatFilter==='all' || doc.format===formatFilter)
    && (activeTab!=='pinned' || doc.pinned)
    && (activeTab!=='drive' || selectedDriveFilter==='all' || doc.drive===selectedDriveFilter)
    && (!search || metaMatch || contentMatch)
  )
  metaMatch = name || format || metaExtra contains lowercase q
  contentMatch (only if metaMatch false):
    pdfData.pages[].sections[].heading|body contains q
    wordData.sections[].heading|body contains q
    pptData.slides[].title | bullets??[] contains q
    excelData.rows[][].cells contains q
  sort: 'name' → localeCompare(name); 'format' → localeCompare(format); 'recent' → preserve array order
        (order = newest-first, since mutations prepend)

ndaDoc    = documents.find(id==='doc-nda-pdf') ?? find(format==='pdf')
expenseDoc= documents.find(id==='doc-expenses-excel') ?? find(format==='excel')
```

## 5. Handlers

### handleExportEncryptedWorkspace (from backup dialog, kind='export')
1. `encryptedText = await encryptWorkspacePayload({ documents, signatures }, backupPassphrase)`
2. Save file (web `triggerSafeDownload`) named `` `fily_secure_workspace_${ISO date YYYY-MM-DD}.fily` `` → Flutter: `FilePicker.platform.saveFile(dialogTitle, fileName, bytes)`. Null return = user cancel (no notice).
3. On success: close dialog, clear passphrase, `backupNotice = t('Encrypted .fily workspace downloaded (AES-256-GCM).','تم تنزيل مساحة العمل المشفرة .fily بتقنية (AES-256-GCM).')`, `onLogActivity('export', 'Exported encrypted .fily workspace')` (English detail, not localized).
4. Catch: `backupPassphraseError = err.message ?? t('Unable to encrypt workspace.','تعذر تشفير مساحة العمل.')`.

### handleImportWorkspaceFile (Tools "Open .fily" button; accept: `.fily,.json`)
Read file text:
- If text **contains `'"fily-encrypted-v1"'`** (literal, with quotes) → open backup dialog `{kind:'import', rawText}` (passphrase field starts empty, error cleared).
- Else: `JSON.parse(text)` as `{documents?, signatures?}`:
  - `Array.isArray(p.documents) && p.documents.length > 0` → `onImportWorkspace({ documents: p.documents, signatures: Array.isArray(p.signatures) ? p.signatures : <current signatures> })`; `backupNotice = t('Restored {n} documents into memory.','تمت استعادة {n} مستندات في الذاكرة.')`
  - else `backupNotice = t('Invalid workspace file: no documents found.','ملف مساحة عمل غير صالح: لم يتم العثور على مستندات.')`
- Catch (JSON parse / read): `backupNotice = t('Could not read workspace file.','تعذرت قراءة ملف مساحة عمل.')`

### handleDecryptWorkspace (backup dialog, kind='import')
1. `decrypted = await decryptWorkspacePayload({documents?, signatures?}>(rawText, backupPassphrase)`
2. If `Array.isArray(decrypted.documents)`:
   - `onImportWorkspace({ documents: decrypted.documents, signatures: Array.isArray(decrypted.signatures) ? decrypted.signatures : <current> })`
   - `backupNotice = t('Decrypted {n} documents into memory.','تم فك تشفير {n} مستندات إلى الذاكرة.')`
   - close dialog, clear passphrase.
- Else (decrypted OK but no documents array): `backupPassphraseError = t('Decrypted file did not contain workspace documents.','الملف المفكك لا يحتوي على مستندات مساحة عمل.')`
- Catch (wrong passphrase / corrupted): `backupPassphraseError = t('Incorrect passphrase or corrupted .fily file.','عبارة المرور غير صحيحة أو ملف .fily تالف.')`

### handleDeviceFiles(fileList) — import pipeline (FAB "Open File" + create-modal file input + zip "open extracted" + drop)
```
files empty → return. isImporting=true. lastReady=null, importedCount=0
for each file:
  result = await inspectAndParseDeviceFile(file, { autoScanBeforeOpen })
  - 'zip-archive': log 'open' `Inspected ZIP archive {name} ({manifest.entries.length} entries)`;
    setZipModalPayload({ name: manifest.archiveName, bytes, manifest }); showEmptyZipModal=false; stop (return).
  - 'pdf-pending':
      if !result.passwordPromptOnly: log 'scan' `Scanned {name} ({riskLevel.toUpperCase()} risk)`
      setPendingPdfScan({ file, bytes, scan, passwordError: passwordPromptOnly
        ? t('This PDF is password-protected. Enter its password to open.','ملف PDF هذا محمي بكلمة مرور. أدخل كلمة المرور لفتحه.') : null,
        isOpening:false }); stop (return).
  - 'ready': onCreateDocument(result.doc); lastReady=doc; importedCount++
After loop:
  importedCount===1 → toast: `Opened {lastReady.name} cleanly in memory` / `تم فتح {name} بأمان في الذاكرة` + onOpenDocument(lastReady)
  importedCount>1   → toast: `Imported {n} files into session memory` / `تم استيراد {n} ملفات إلى ذاكرة الجلسة`
Catch: msg = err.message ?? t('Unable to inspect selected file.','تعذر فحص الملف المحدد.');
      toast: `${t('Blocked / Failed:','تم الحظر / فشل:')} ${msg}`
finally: isImporting=false
```
File accept list (quick-open input): `.zip,.pdf,.docx,.xlsx,.xls,.csv,.txt,.md,.markdown,.json,.html,.htm,.png,.jpg,.jpeg,.webp,.gif,.bmp,.svg`

### handleConfirmPdfOpen(openMode: 'safe-copy'|'rasterized'|'as-is', password?)
1. `pendingPdfScan = { ...prev, isOpening:true, passwordError:null }`
2. `doc = await parsePdfWithSafetyPipeline(file, bytes, scan, { openMode, password })`
3. `pendingPdfScan=null; onCreateDocument(doc); onLogActivity('open', 'Opened {name} ({openMode})')` (detail uses raw openMode value, English)
   Mode labels for toast: rasterized→`'rasterized','صوري آمن'`, safe-copy→`'safe-copy','نسخة آمنة'`, as-is→`'as-is','كما هو'`
   Toast: `Opened {name} ({modeLabel})` / `تم فتح {name} ({modeLabel})`; then `onOpenDocument(doc)`.
4. Catch `PdfPasswordRequiredError` → `pendingPdfScan={...prev, isOpening:false, passwordError: err.message}` (modal stays).
   Other error → `pendingPdfScan=null`; toast `err.message ?? t('Could not open PDF safely.','تعذر فتح ملف PDF بأمان.')`.

## 6. Top bar (sticky header)

Three zones:
1. **Brand**: 9×9 rounded-xl accent bg, `FolderKanban` white icon, + "Fily" bold 18 (font-headline).
2. **Search + sort** (desktop inline; mobile: separate bar shown only when `bottomTab==='documents'`):
   - Search input: aria `t('Search documents and sheets','البحث في المستندات والجداول')`, placeholder `t('Search Word, Excel, PPT, PDF...','ابحث في Word وExcel وPPT وPDF...')`, rounded-xl, container bg, h-10, search icon start.
   - Desktop: sort button (`SlidersHorizontal`) toggling a dropdown menu:
     - Header `t('Sort documents','ترتيب المستندات')` (11px label, variant)
     - 3 radio items: `'recent'`→`t('Recently edited','المعدلة حديثا')`, `'name'`→`t('By name','حسب الاسم')`, `'format'`→`t('By format','حسب الصيغة')`; active = accent + semibold + `CheckCircle2` end icon. w-48 menu, rounded-xl, shadow.
   - Mobile: sort button instead **cycles** recent→name→format→recent (aria `t('Cycle sort order','تبديل طريقة الترتيب')`).
3. **Right action cluster** (order):
   - [if `showAppbarControllers`]:
     - "Clear now" pill: emerald-50 bg / emerald-200 border (dark: emerald-950/40), `ShieldCheck` + `t('Clear now','مسح الآن')` (11px semibold). title/tooltip: `t('Memory-only session: zero files stored on disk. Click to wipe all open files now.','جلسة في الذاكرة فقط: لا يتم حفظ أي ملف على القرص. اضغط لمسح كل الملفات المفتوحة الآن.')`, aria `t('Clear session memory now','مسح ذاكرة الجلسة الآن')`. → `onClearSession()` directly (web does NOT confirm here; the Tools-tab button also calls onClearSession directly — the confirm in our app is the Phase-1 plan requirement for the account sheet / Clear flow).
     - Language pill: `Languages` icon accent + text `EN` if lang==='ar' else `AR`; h-9 px-2.5 rounded-xl border; aria/title switch labels (hardcoded, not t()ed).
     - Theme round button: `Moon` (light) / `Sun` (dark), 40px circle.
   - **Convert** button (always): `RefreshCw` accent + `t('Convert','تحويل الصيغ')` (label hidden <sm); opens convert modal with `doc: documents[0] ?? null`, `tab: documents.length>0 ? 'convert-doc' : 'images-to-pdf'`. data-testid `hub-open-converter-btn`.
   - **New Document** (desktop-only button): accent bg white text, `Plus` + `t('New Document','مستند جديد')` → `showCreateModal`.
   - **User** round icon `UserCircle2` (24) → `showAccountSheet`. aria `t('Session privacy and settings','خصوصية الجلسة والإعدادات')`.

### Format filter chips row (documents tab only, h-8 rounded-full, horizontal scroll)
- All: icon `LayoutGrid`, label `t('All','الكل')` + `({counts.all})`; active = primary bg / on-primary text.
- PDF: `FileText`, `PDF ({n})`; active = `bg-doc-pdf text-white`; inactive = doc-pdf-container bg + doc-pdf text.
- Word: `FilePenLine`, `Word ({n})`; accent = doc-word blue.
- Excel: `FileSpreadsheet`, `Excel ({n})`; accent = doc-excel emerald.
- PPT: `Presentation`, `PPT ({n})`; accent = doc-ppt rose/orange.
Flutter: `FilyColors.docFormatColors[format.name]` has (color, container) — matches.

## 7. Documents tab content (`bottomTab==='documents'`)

### 7a. "Quick Review & Edit" section
- Header: `t('Quick Review & Edit','المراجعة والتحرير السريع')` h1 (18 semibold) + "View all" link `t('View all','عرض الكل')` accent + `ChevronRight` (rotated 180 in RTL) → `setBottomTab('quick-edit')`.
- Grid 2 cols (lg:4), gap-3. Card template: p-3.5 rounded-xl, gradient border card, `flex-col justify-between`, 8×8 rounded-lg format-color icon box + format tag (PDF/XLSX/DOCX/PPTX, 11px bold, format color), title (14 semibold), doc name (12 variant, truncate), footer row (top border): action label (12 semibold format color) + chevron that nudges on hover.
- Cards (conditional on doc existence):
  1. **Sign PDF** — if `ndaDoc`: red gradient, `PenTool`, tag `PDF`, title `t('Sign Document','توقيع مستند')`, footer `t('Add e-sign','إضافة توقيع')` → `onOpenDocument(ndaDoc, 'sign')`.
  2. **Edit Excel** — if `expenseDoc`: emerald gradient, `CalendarClock`, tag `XLSX`, title `t('Edit Cells','تعديل الخلايا')`, footer `t('Quick formula','صيغة سريعة')` → `onOpenDocument(expenseDoc, 'formulas')`.
  3. **Review Word** — if any word doc (hidden lg:flex on web = desktop-wide only; mobile: show, it's 2-col grid): blue gradient, `FilePenLine`, tag `DOCX`, title `t('Review Spec','مراجعة المستند')`, footer `t('Open editor','فتح المحرر')` → `onOpenDocument(wordDoc, 'edit')`.
  4. **Present PPT** — if any ppt doc: rose gradient, `Presentation`, tag `PPTX`, title `t('Present Deck','تشغيل العرض')`, footer `t('Launch slides','عرض الشرائح')` → `onOpenDocument(pptDoc, 'present')`.

### 7b. Document views tablist + drive filter
- Tablist (border-b, gap-6):
  - `recent`: `Clock` + `t('Recent Files','الملفات الأخيرة')`
  - `pinned`: `Bookmark` + `t('Pinned','المثبتة')` + ` ({documents.filter(d=>d.pinned).length})`
  - `drive`: `Cloud` + `t('Drive','التخزين')`
  - Active: accent text + 2px accent bottom border; inactive variant text + transparent border.
- When `activeTab==='drive'`: filter chips row (rounded-lg px-3 py-1.5, 12 semibold): `all`→`t('All Sources','كل المصادر')`, `google_drive`→`t('Google Drive','جوجل درايف')`, `onedrive`→`t('OneDrive','ون درايف')`, `local`→`t('Device Storage','تخزين الجهاز')`. Active = accent bg white text.
- Tabs are `role=tab` with aria-selected.

### 7c. File cards grid
Empty state (no filtered docs): dashed border rounded-2xl p-8 center: h `t('No matching documents','لا توجد مستندات مطابقة')`, p `t('Try clearing your search filter or create a new document.','جرّب مسح عامل البحث أو إنشاء مستند جديد.')`, accent button `t('Reset Filters','إعادة تعيين التصفية')` → clears searchQuery, formatFilter='all', activeTab='recent'.

Card (p-3.5 rounded-xl surface-container-low bg, border outline-variant → hover outline, flex-col gap-3; stagger fade+rise 20 ms, delay min(idx*30 ms, 240 ms)):
1. **Row 1**:
   - 11×11 rounded-lg format-icon tile (format bg/text color) — tappable → `onOpenDocument(doc)`.
   - Middle (tappable → open): name (14 semibold truncate, font-title) + inline format badge uppercase 10px bold format-color (`PDF`/`WORD`/`EXCEL`/`PPT`); below: `{sizeLabel} · {localizeDocMeta(editedLabel)} · {localizeDocMeta(metaExtra)}` (12 variant, tabular-nums, truncate).
   - Dropdown trigger: 9×9 round `MoreVertical`; aria `t('More actions for','المزيد من الإجراءات لـ') {name}`; menu w-44 rounded-xl shadow, opens below, or **above** when `filteredDocuments.length > 2 && idx >= length-2`.
   - Menu items (12, icon 14, rounded hover bg):
     - `Pin`: `t('Unpin file','إلغاء التثبيت')` / `t('Pin file','تثبيت الملف')` (by `doc.pinned`) → onTogglePin
     - `Pencil`: `t('Rename','إعادة التسمية')` → opens rename modal w/ draft=doc.name
     - `Copy`: `t('Duplicate','تكرار')` → onDuplicateDocument
     - `RefreshCw` (accent): `t('Convert Format','تحويل الصيغة')` → convert modal {doc, tab:'convert-doc'}
     - `Download`: `t('Export Center','مركز التصدير')` → exportModalDoc=doc
     - `Trash2` (red, red hover): `t('Delete','حذف')` → onDeleteDocument
2. **Row 2** (pt-2.5 border-t, horizontal scroll, h-8 px-2.5 rounded-lg 12 medium chips, container bg):
   - pdf: `PenTool` `t('Sign','توقيع')` → open(intent 'sign'); `Highlighter` `t('Highlight','تمييز')` → intent 'highlight'; `Type` `t('Edit Text','تعديل النص')` → intent 'text'; if `doc.pdfData?.signed` → badge `CheckCircle2` + `t('Signed','موقّع')` (success/emerald, ms-auto).
   - word: `FilePenLine` `t('Edit Document','تحرير المستند')` → 'edit'; `MessageSquare` `t('Add Comment','إضافة تعليق')` → 'comment'; `Download` `t('Export','تصدير')` → export modal.
   - excel: `Calculator` `t('Formulas','الصيغ')` → 'formulas'; `PlusCircle` `t('Add Row','إضافة صف')` → 'add-row'; `BarChart3` `t('Chart','رسم بياني')` → 'chart'.
   - ppt: `PlayCircle` `t('Present','عرض')` → 'present'; `StickyNote` `t('Speaker Notes','ملاحظات المتحدث')` → 'notes'.
   (hover tints: pdf→red-50/red, word→blue-50/blue, excel→emerald-50/emerald, ppt→orange-50/orange — approximate with format color)

### 7d. Connected Drives section (documents tab, below grid)
- Header: `t('Connected Drives','مصادر التخزين')` (18 semibold) + link `t('Browse drives','تصفح المصادر')` accent + chevron → `activeTab='drive'`, `selectedDriveFilter='all'`.
- Grid 3 cols gap-3; per drive button: p-3.5 rounded-xl container-low border center col gap-1.5; 9×9 circle icon — google_drive: blue-100/blue-600 `Cloud`; onedrive: sky-100/sky-600 `Cloud`; local: indigo-100/indigo-600 `HardDrive`; name = `localizeDriveName(lang, drive.id, drive.name)` (12 semibold); status = `localizeDriveStatus(lang, drive.connected, drive.statusText)` (11 variant). Tap → `activeTab='drive'`, `selectedDriveFilter=drive.id`.

## 8. Quick Edit tab (`bottomTab==='quick-edit'`)

- Header: h1 `t('Quick Edit Queue','قائمة التحرير السريع')` (20 bold) + sub `t('Jump directly into pending signatures, cell formulas, or slide reviews.','انتقل مباشرة إلى التوقيعات المعلقة أو صيغ الجداول أو مراجعة الشرائح.')` (14 variant); right: accent h-9 button `Plus` + `t('New File','ملف جديد')` → create modal.
- List: all `documents` (NOT filtered), grid md:2: row p-4 rounded-xl container-low border, items-center justify-between gap-3:
  - name (14 semibold truncate, font-title) + `{FORMAT_UPPERCASE} · {localizeDocMeta(editedLabel)}` (12 variant)
  - button h-9 px-3.5 rounded-lg border `t('Open Editor','فتح المحرر')` (12 semibold; hover border-accent + accent text) → `onOpenDocument(doc)`.

## 9. Signatures tab (`bottomTab==='signatures'`)

- Header: h1 `t('e-Signatures','التوقيعات الإلكترونية')` + sub `t('Draw or type reusable electronic signatures for PDF contracts.','ارسم أو اكتب توقيعات إلكترونية قابلة لإعادة الاستخدام لعقود PDF.')`; right button (10 h, doc-pdf red bg, white): `PenTool` + `t('New Signature','توقيع جديد')` → `showSignatureModal`.
- Gallery grid md:2 gap-4; per signature card p-4 rounded-xl surface-container-low border, items-center justify-between gap-4:
  - drawn+dataUrl: `<img>` h-12 object-contain on white rounded px-2 border slate-100 (alt `t('Signature of {name}','توقيع {name}')`)
  - else: Caveat (var --font-signature) 24px, text `sig.typedText || sig.name`, slate-900 / slate-100 dark.
  - Below: `{sig.name} · {t('Saved','محفوظ')} {sig.createdAt}` (12 variant)
  - Delete: 9×9 round `Trash2` (variant → hover red) aria `t('Delete signature {name}','حذف التوقيع {name}')` → `onDeleteSignature(sig.id)`.
- **PDF Contracts** section: h2 `t('PDF Contracts','عقود PDF')` (16 semibold); grid md:2 gap-3 of pdf docs:
  - card p-4 rounded-xl container-low border: name (14 semibold truncate) + status line: `pdfData?.signed ? t('Signed & verified','موقّع وموثق') : t('Awaiting signature','بانتظار التوقيع')` (12 variant)
  - button doc-pdf bg white: `signed ? t('Review','مراجعة') : t('Sign Now','وقّع الآن')` → `onOpenDocument(pdf, 'sign')`.

## 10. Tools tab (`bottomTab==='tools'`)

- Header: h1 `t('Security, Tools & Memory Workspace','الأمان والأدوات ومساحة الذاكرة')` + sub `t('Zero-storage mode: all documents live strictly in memory until tab close or clear.','وضع عدم التخزين: جميع المستندات تبقى في الذاكرة فقط حتى إغلاق التبويب أو المسح.')`; right red button `Trash2` + `t('Clear All Memory Now','مسح الذاكرة الآن')` → onClearSession.
- **Tools grid** (1 col; sm:2; lg:4; gap 3.5): each card p-4 rounded-xl container-low border, text-start, icon 20 top, title 14 semibold, desc 12 variant:
  1. `Sparkles` accent, `t('Create or Import File','إنشاء أو استيراد ملف')`, `t('Start new documents or open device PDFs with automatic safety scanning.','أنشئ مستندات جديدة أو افتح ملفات PDF من جهازك مع فحص أمان تلقائي.')` → create modal.
  2. `FileArchive` amber, `t('Open & Extract ZIP Archives','فتح واستخراج ملفات ZIP')`, `t('Inspect .zip contents, preview files, save extracted items, or open directly in Fily.','افحص محتوى أرشيف .zip وعاين الملفات واستخرجها أو افتحها مباشرة داخل Fily.')` → zip modal (empty). data-testid `tools-open-zip-btn`.
  3. `RefreshCw` accent, `t('Format Converter & Image to PDF','محول الصيغ والصور إلى PDF')`, `t('Convert Images → PDF, PDF → Word/Excel/PPT/Images, and Office → PDF/HTML.','حوّل الصور ← PDF، وPDF ← Word/Excel/PPT/صور، وملفات المكتب ← PDF/HTML.')` → convert {doc: documents[0]??null, tab:'convert-doc'}. data-testid `tools-open-converter-btn`.
  4. `Layers` doc-pdf, `t('Merge, Split & Compare PDFs','دمج وتقسيم ومقارنة PDF')`, `t('Combine PDFs, extract selected pages, or diff two PDFs side-by-side.','ادمج ملفات PDF أو استخرج صفحات محددة أو قارن بين ملفين جنبا إلى جنب.')` → PdfTools modal; **disabled when 0 pdf docs** (opacity-50).
  5. Theme card: `Moon` accent (light) / `Sun` amber (dark); title `theme==='light' ? t('Theme: Light Mode','المظهر: الوضع الفاتح') : t('Theme: Dark Mode','المظهر: الوضع الداكن')`; desc `t('Switch appearance across every document editor.','بدّل المظهر عبر جميع محررات المستندات.')` → onToggleTheme.
  6. Language card: `Languages` accent; title `t('Language: English (LTR)','اللغة: العربية (RTL)')` (NOTE: EN key shows "English (LTR)", AR shows "العربية (RTL)" — this component renders the OTHER language's name in AR, i.e. the label is written from the current language's perspective: when lang=ar title is the AR text 'اللغة: العربية (RTL)'? No — re-read: `t('Language: English (LTR)', 'اللغة: العربية (RTL)')`. The two args are the en and ar strings. So in EN UI: "Language: English (LTR)"; in AR UI: "اللغة: العربية (RTL)". The text describes the CURRENT language, not the target. Keep verbatim.); desc `t('Switch to full Arabic interface and right-to-left layout.','التبديل إلى الواجهة الإنجليزية والاتجاه من اليسار لليمين.')` → toggleLang.
  7. Sample card: `RotateCcw` doc-excel; `t('Load Sample Workspace','تحميل مساحة العمل التجريبية')`; `t('Load built-in contracts, forecast workbook, and pitch deck into memory.','حمّل العقود التجريبية ودفتر التوقعات والعرض التقديمي في الذاكرة.')` → onResetDemoWorkspace.
- **.fily card** (p-4 rounded-xl container-low border):
  - Title: `Lock` accent + `t('Passphrase-Encrypted Workspace File (.fily)','ملف مساحة العمل المشفّر بعبارة مرور (.fily)')` (14 semibold)
  - Desc: `t('Nothing is saved in browser storage. Download an AES-256 encrypted snapshot to keep your session privately.','لا يُحفظ أي شيء في المتصفح. نزّل نسخة مشفّرة بـ AES-256 للاحتفاظ بجلستك بأمان.')`
  - Buttons: accent h-9 `Download` + `t('Encrypt & Save .fily','تشفير وحفظ .fily')` (clears passphrase+error, opens dialog kind='export'); outline h-9 `Upload` + `t('Open .fily','فتح .fily')` (file input accept `.fily,.json`).
  - `backupNotice` inline below (12 semibold accent, role=status aria-live polite).
  - Mobile note: "browser storage" wording is kept verbatim per 1:1 parity (plan says keep web strings).
- **Activity log card**: title `Activity` accent + `t('Session Activity Log (Memory-Only)','سجل نشاط الجلسة (في الذاكرة فقط)')` + `SessionCountdownBadge` at end. List max-h-44 scroll, divide rows: each entry `py-1.5 flex justify-between gap-2 text-xs`: detail (truncate) + timestamp (dir=ltr, mono 11, variant, tabular-nums).
- **Workspace Sources card**: title `t('Workspace Sources','مصادر مساحة العمل')`; divide rows per drive `py-2.5`: name `localizeDriveName` (14 label semibold) + status `localizeDriveStatus` (12 variant); end pill button (px-3 py-1.5 rounded-lg 12 semibold): connected → emerald-100/success text `t('Session Ready','الجلسة جاهزة')`; else container bg variant text `t('Paused','متوقف')`. → onToggleDrive(drv.id).

## 11. Floating elements + bottom nav

- **Open File FAB** (bottom-start, above nav, z-30; web `bottom-[76px] start-4`): h-12 px-4 rounded-2xl slate-900 (dark slate-800) white 12 semibold; spinner (when importing) or `FolderOpen` blue-300 + `t('Open File','فتح ملف')`; aria `t('Open file from device','فتح ملف من الجهاز')`; disabled while importing (opacity-60). data-testid `open-file-fab`. → quick-open picker (multi, accept list §5).
- **New Document FAB** (mobile-only, bottom-end): 12×12 rounded-2xl accent white `Plus` 24; aria `t('Create or import document','إنشاء أو استيراد مستند')`; data-testid `new-doc-mobile-fab`. Flutter: show when desktop button is not (mobile always).
- **Bottom nav** (sticky bottom, border-t, blurred surface): 4 destinations, label 11 + icon 20, active=accent semibold, inactive=variant:
  - `documents`: `Folder` + `t('Documents','المستندات')`
  - `quick-edit`: `SquarePen` + `t('Quick Edit','تحرير سريع')`
  - `signatures`: `PenTool` + `t('Signatures','التوقيعات')`
  - `tools`: `LayoutGrid` + `t('Tools','الأدوات')`
  (aria-label `t('Bottom Navigation','التنقل السفلي')`. Flutter: `NavigationBar` already in stub — keep.)
- **Drag overlay** (web-only, skip on mobile): full-screen accent/15 blur; centered card dashed accent border: `Upload` icon in accent 14×14; h `t('Drop files to open locally','أفلت الملفات لفتحها محليا')`; p `t('Supports ZIP (.zip), PDF, Word (.docx), Excel (.xlsx, .csv), HTML, Markdown, and Images (auto-converted to PDF).','يدعم ملفات ZIP (.zip) وPDF وWord (.docx) وExcel (.xlsx, .csv) وHTML وMarkdown والصور (تحوّل تلقائيا إلى PDF).')`.
- **Import toast** (bottom-center above nav, z-50): slate-900 (dark slate-800) white 12 semibold rounded-xl px-4 py-2.5 whitespace-nowrap, role=status. Auto-dismiss 3200 ms. Flutter: reuse `showToast(text)` from `core/widgets/custom_toast.dart`.

## 12. Modals mounted at hub root

| State | Modal | Notes |
|---|---|---|
| `showCreateModal` | CreateDocumentModal | onClose; onCreate(doc) → `onCreateDocument(doc)` + close + `onOpenDocument(doc)`; onImportDeviceFiles(files) → handleDeviceFiles; onOpenImagesToPdf → convert modal {null,'images-to-pdf'}; onOpenZipExtractor → zip modal empty |
| `convertModalState` | ConvertCenterModal | allPdfs docs, initialDoc, initialTab, onCreateDocument, onOpenDocument, onImportDeviceFiles, onLogActivity |
| `zipModalPayload \|\| showEmptyZipModal` | ZipArchiveModal | initialArchive; onClose clears both; onImportExtractedFiles(files) → handleDeviceFiles; onLogActivity |
| `pendingPdfScan` | PdfSafetyModal | scan, passwordError, isOpening, onChooseMode=handleConfirmPdfOpen, onCancel → null |
| `showPdfTools` | PdfToolsModal | allPdfs = pdf docs; onCreateMergedOrSplit(doc) → create + open; onLogActivity |
| `exportModalDoc` | ExportCenterModal | document, alwaysPreviewBeforeDownload, onLoggedExport(detail) → log('export', detail) |
| `encryptedBackupMode` | inline dialog (below) | |
| `showSignatureModal` | SignaturePadModal | defaultName=user.name; onSave(sig) → onAddSignature + close |
| `renamingDoc` | inline rename dialog (below) | |
| `showAccountSheet` | inline account sheet (below) | |

### 12a. Encrypted backup dialog (inline modal, max-w-sm, centered; ESC closes)
- Header: `Lock` accent + title `export ? t('Encrypt Workspace (.fily)','تشفير مساحة العمل (.fily)') : t('Decrypt Workspace (.fily)','فك تشفير مساحة العمل (.fily)')` (16 bold); X round close (aria `t('Close backup dialog','إغلاق نافذة النسخ الاحتياطي')`).
- Body text: export → `t('Choose a passphrase (min 6 characters) to encrypt all session files with AES-256-GCM.','اختر عبارة مرور (6 أحرف على الأقل) لتشفير جميع ملفات الجلسة بـ AES-256-GCM.')`; import → `t('Enter the passphrase used when this .fily snapshot was encrypted.','أدخل عبارة المرور المستخدمة عند تشفير ملف .fily هذا.')` (12 variant).
- Password input: h-11 rounded-xl container-low bg border, placeholder `t('Enter passphrase...','أدخل عبارة المرور...')`, autofocus.
- Error (if any): 12 `font-label` doc-pdf red.
- Footer end-aligned: outline `t('Cancel','إلغاء')`; accent submit: export → `t('Encrypt & Save','تشفير وحفظ')` / import → `t('Unlock','فتح القفل')`.
- Form submit → handleExportEncryptedWorkspace / handleDecryptWorkspace.
- NOTE (mobile adaptation): export should pre-check passphrase length (min 6, `minPassphraseLength`) and show the error inline — web relies on crypto lib throwing.

### 12b. Rename modal (inline, max-w-sm, ESC/close, 160 ms fade-scale)
- Title `t('Rename Document','إعادة تسمية المستند')` (16 bold) + X round (aria `t('Close rename modal','إغلاق نافذة إعادة التسمية')`).
- Text input h-11 rounded-xl container-low, placeholder `t('Enter file name','أدخل اسم الملف')`, autofocus, value=renameDraft.
- Footer: outline `t('Cancel','إلغاء')`; accent submit `t('Save Name','حفظ الاسم')` — **only submits if `renameDraft.trim()` non-empty** (else no-op, modal stays). On success: `onRenameDocument(renamingDoc.id, renameDraft.trim())` + close.

### 12c. Account sheet (bottom sheet on mobile / centered sm:max-w-sm; max-h-85vh scroll; rounded-t-3xl mobile)
- **Header**: 11×11 round accent avatar with `user.name.slice(0,2).toUpperCase()` white bold 16; name (16 bold truncate) + `user.isGuest ? t('Guest session','جلسة ضيف') : user.email` (12 variant truncate).
- Divider + actions (each h-11 px-3 rounded-xl container-low, row justify-between, 14 label medium):
  1. Theme: `Moon`/`Sun` + `t('Theme','المظهر')`; end value accent semibold `light ? t('Light','فاتح') : t('Dark','داكن')` → onToggleTheme.
  2. Language: `Languages` + `t('Language','اللغة')`; end accent value `lang==='ar' ? 'العربية (AR)' : 'English (EN)'` (hardcoded) → toggleLang.
  3. Switch `t('Show controllers on appbar','إظهار أزرار التحكم في الشريط العلوي')` ⟷ showAppbarControllers (min-h-44, switch pill w-10 h-6, accent when on) → onToggleShowAppbarControllers.
  4. Switch `t('Automatically scan files before open','فحص الملفات تلقائيا قبل الفتح')` ⟷ autoScanBeforeOpen → onToggleAutoScanBeforeOpen. (Phase 1 plan: toggle in Tools; the web also has it in the account sheet — wire both.)
  5. Switch `t('Always preview file before download','معاينة الملف دائما قبل التحميل')` ⟷ alwaysPreviewBeforeDownload → onToggleAlwaysPreviewBeforeDownload. (data-testid `always-preview-switch`)
  6. Clear session button: h-11 rounded-xl emerald-50 / emerald border (dark emerald-950/30), success text, (hover red on web): `ShieldCheck` + `t('Clear session memory','مسح ذاكرة الجلسة')`; end bold 12 `t('Clear now','مسح الآن')`. → `onClearSession()` + close sheet. (Phase 1 plan: add confirm dialog before wipe.)
  7. Welcome: `t('Welcome Screen','شاشة الترحيب')` + end accent `t('Replay','إعادة عرض')` → close + onReplaySplash.
- Footer: full-width h-10 outline button `t('Close','إغلاق')`.

## 13. Verbatim EN/AR pair quick-index (for locale JSON)

New Document/مستند جديد · Convert/تحويل الصيغ · Search documents and sheets/البحث في المستندات والجداول · Search Word, Excel, PPT, PDF.../ابحث في Word وExcel وPPT وPDF... · Sort and filter options/خيارات الفرز والتصفية · Sort documents/ترتيب المستندات · Recently edited/المعدلة حديثا · By name/حسب الاسم · By format/حسب الصيغة · Cycle sort order/تبديل طريقة الترتيب · Clear now/مسح الآن · Clear session memory now/مسح ذاكرة الجلسة الآن · Memory-only session: zero files stored on disk. Click to wipe all open files now./جلسة في الذاكرة فقط: لا يتم حفظ أي ملف على القرص. اضغط لمسح كل الملفات المفتوحة الآن. · Switch to dark mode/التبديل للوضع الداكن · Switch to light mode/التبديل للوضع الفاتح · Session privacy and settings/خصوصية الجلسة والإعدادات · All/الكل · Quick Review & Edit/المراجعة والتحرير السريع · View all/عرض الكل · Sign Document/توقيع مستند · Add e-sign/إضافة توقيع · Edit Cells/تعديل الخلايا · Quick formula/صيغة سريعة · Review Spec/مراجعة المستند · Open editor/فتح المحرر · Present Deck/تشغيل العرض · Launch slides/عرض الشرائح · Document views/طرق عرض المستندات · Recent Files/الملفات الأخيرة · Pinned/المثبتة · Drive/التخزين · All Sources/كل المصادر · Google Drive/جوجل درايف · OneDrive/ون درايف · Device Storage/تخزين الجهاز · No matching documents/لا توجد مستندات مطابقة · Try clearing your search filter or create a new document./جرّب مسح عامل البحث أو إنشاء مستند جديد. · Reset Filters/إعادة تعيين التصفية · More actions for/المزيد من الإجراءات لـ · Pin file/تثبيت الملف · Unpin file/إلغاء التثبيت · Rename/إعادة تسمية · Duplicate/تكرار · Convert Format/تحويل الصيغة · Export Center/مركز التصدير · Delete/حذف · Sign/توقيع · Highlight/تمييز · Edit Text/تعديل النص · Signed/موقّع · Edit Document/تحرير المستند · Add Comment/إضافة تعليق · Export/تصدير · Formulas/الصيغ · Add Row/إضافة صف · Chart/رسم بياني · Present/عرض · Speaker Notes/ملاحظات المتحدث · Connected Drives/مصادر التخزين · Browse drives/تصفح المصادر · Quick Edit Queue/قائمة التحرير السريع · Jump directly into pending signatures, cell formulas, or slide reviews./انتقل مباشرة إلى التوقيعات المعلقة أو صيغ الجداول أو مراجعة الشرائح. · New File/ملف جديد · Open Editor/فتح المحرر · e-Signatures/التوقيعات الإلكترونية · Draw or type reusable electronic signatures for PDF contracts./ارسم أو اكتب توقيعات إلكترونية قابلة لإعادة الاستخدام لعقود PDF. · New Signature/توقيع جديد · Signature of {name}/توقيع {name} · Saved/محفوظ · Delete signature {name}/حذف التوقيع {name} · PDF Contracts/عقود PDF · Signed & verified/موقّع وموثق · Awaiting signature/بانتظار التوقيع · Review/مراجعة · Sign Now/وقّع الآن · Security, Tools & Memory Workspace/الأمان والأدوات ومساحة الذاكرة · Zero-storage mode: all documents live strictly in memory until tab close or clear./وضع عدم التخزين: جميع المستندات تبقى في الذاكرة فقط حتى إغلاق التبويب أو المسح. · Clear All Memory Now/مسح الذاكرة الآن · Create or Import File/إنشاء أو استيراد ملف · Start new documents or open device PDFs with automatic safety scanning./أنشئ مستندات جديدة أو افتح ملفات PDF من جهازك مع فحص أمان تلقائي. · Open & Extract ZIP Archives/فتح واستخراج ملفات ZIP · Inspect .zip contents, preview files, save extracted items, or open directly in Fily./افحص محتوى أرشيف .zip وعاين الملفات واستخرجها أو افتحها مباشرة داخل Fily. · Format Converter & Image to PDF/محول الصيغ والصور إلى PDF · Convert Images → PDF, PDF → Word/Excel/PPT/Images, and Office → PDF/HTML./حوّل الصور ← PDF، وPDF ← Word/Excel/PPT/صور، وملفات المكتب ← PDF/HTML. · Merge, Split & Compare PDFs/دمج وتقسيم ومقارنة PDF · Combine PDFs, extract selected pages, or diff two PDFs side-by-side./ادمج ملفات PDF أو استخرج صفحات محددة أو قارن بين ملفين جنبا إلى جنب. · Theme: Light Mode/المظهر: الوضع الفاتح · Theme: Dark Mode/المظهر: الوضع الداكن · Switch appearance across every document editor./بدّل المظهر عبر جميع محررات المستندات. · Language: English (LTR)/اللغة: العربية (RTL) · Switch to full Arabic interface and right-to-left layout./التبديل إلى الواجهة الإنجليزية والاتجاه من اليسار لليمين. · Load Sample Workspace/تحميل مساحة العمل التجريبية · Load built-in contracts, forecast workbook, and pitch deck into memory./حمّل العقود التجريبية ودفتر التوقعات والعرض التقديمي في الذاكرة. · Passphrase-Encrypted Workspace File (.fily)/ملف مساحة العمل المشفّر بعبارة مرور (.fily) · Nothing is saved in browser storage. Download an AES-256 encrypted snapshot to keep your session privately./لا يُحفظ أي شيء في المتصفح. نزّل نسخة مشفّرة بـ AES-256 للاحتفاظ بجلستك بأمان. · Encrypt & Save .fily/تشفير وحفظ .fily · Open .fily/فتح .fily · Session Activity Log (Memory-Only)/سجل نشاط الجلسة (في الذاكرة فقط) · Auto-clear in/مسح تلقائي خلال · Workspace Sources/مصادر مساحة العمل · Session Ready/الجلسة جاهزة · Paused/متوقف · Open File/فتح ملف · Open file from device/فتح ملف من الجهاز · Create or import document/إنشاء أو استيراد مستند · Bottom Navigation/التنقل السفلي · Documents/المستندات · Quick Edit/تحرير سريع · Signatures/التوقيعات · Tools/الأدوات · Drop files to open locally/أفلت الملفات لفتحها محليا · Supports ZIP (.zip), PDF, Word (.docx), Excel (.xlsx, .csv), HTML, Markdown, and Images (auto-converted to PDF)./يدعم ملفات ZIP (.zip) وPDF وWord (.docx) وExcel (.xlsx, .csv) وHTML وMarkdown والصور (تحوّل تلقائيا إلى PDF). · Encrypt Workspace (.fily)/تشفير مساحة العمل (.fily) · Decrypt Workspace (.fily)/فك تشفير مساحة العمل (.fily) · Close backup dialog/إغلاق نافذة النسخ الاحتياطي · Choose a passphrase (min 6 characters) to encrypt all session files with AES-256-GCM./اختر عبارة مرور (6 أحرف على الأقل) لتشفير جميع ملفات الجلسة بـ AES-256-GCM. · Enter the passphrase used when this .fily snapshot was encrypted./أدخل عبارة المرور المستخدمة عند تشفير ملف .fily هذا. · Enter passphrase.../أدخل عبارة المرور... · Cancel/إلغاء · Encrypt & Save/تشفير وحفظ · Unlock/فتح القفل · Rename Document/إعادة تسمية المستند · Close rename modal/إغلاق نافذة إعادة التسمية · Enter file name/أدخل اسم الملف · Save Name/حفظ الاسم · Guest session/جلسة ضيف · Theme/المظهر · Light/فاتح · Dark/داكن · Language/اللغة · Show controllers on appbar/إظهار أزرار التحكم في الشريط العلوي · Automatically scan files before open/فحص الملفات تلقائيا قبل الفتح · Always preview file before download/معاينة الملف دائما قبل التحميل · Clear session memory/مسح ذاكرة الجلسة · Welcome Screen/شاشة الترحيب · Replay/إعادة عرض · Close/إغلاق

Dynamic: `Restored {n} documents into memory.`/`تمت استعادة {n} مستندات في الذاكرة.` · `Decrypted {n} documents into memory.`/`تم فك تشفير {n} مستندات إلى الذاكرة.` · `Opened {name} cleanly in memory`/`تم فتح {name} بأمان في الذاكرة` · `Imported {n} files into session memory`/`تم استيراد {n} ملفات إلى ذاكرة الجلسة` · `Opened {name} ({modeLabel})`/`تم فتح {name} ({modeLabel})`
Toasts/notices: `Encrypted .fily workspace downloaded (AES-256-GCM).`/`تم تنزيل مساحة العمل المشفرة .fily بتقنية (AES-256-GCM).` · `Invalid workspace file: no documents found.`/`ملف مساحة عمل غير صالح: لم يتم العثور على مستندات.` · `Could not read workspace file.`/`تعذرت قراءة ملف مساحة عمل.` · `Decrypted file did not contain workspace documents.`/`الملف المفكك لا يحتوي على مستندات مساحة عمل.` · `Incorrect passphrase or corrupted .fily file.`/`عبارة المرور غير صحيحة أو ملف .fily تالف.` · `Unable to encrypt workspace.`/`تعذر تشفير مساحة العمل.` · `Unable to inspect selected file.`/`تعذر فحص الملف المحدد.` · `Blocked / Failed:`/`تم الحظر / فشل:` · `This PDF is password-protected. Enter its password to open.`/`ملف PDF هذا محمي بكلمة مرور. أدخل كلمة المرور لفتحه.` · `Could not open PDF safely.`/`تعذر فتح ملف PDF بأمان.` · mode labels `rasterized`/`صوري آمن` · `safe-copy`/`نسخة آمنة` · `as-is`/`كما هو`

Activity-log detail strings (English, not t()-ed, kept verbatim): `Exported encrypted .fily workspace`; `Opened {name} ({openMode})`; `Scanned {name} ({RISK} risk)`; `Inspected ZIP archive {name} ({n} entries)`.

## 14. Mobile adaptation notes (decisions)

- Drag & drop overlay: skip (file-picker only — plan §Phase 1 decision recorded).
- Desktop-only bits become always-available on mobile: "New Document" top-bar button → the plus FAB; desktop inline search → documents-tab search row (with cycling sort button); the sort dropdown menu is fine as a small menu anchored to the sort button (or a PopupMenuButton).
- "Open as-is" etc. all preserved; `onOpenDocument` intents in Phase 1 land in the hub PDF/doc stub screen (editors are Phase 2+).
- `backupNotice`/`importToast` → `showToast` + inline text on the .fily card.
- Account sheet → Material `showModalBottomSheet` (maxHeight 85%).
