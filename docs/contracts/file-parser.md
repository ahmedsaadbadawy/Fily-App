# Contract: fileParser.ts (web) → Flutter import pipeline

Source: `D:\Front-End\My_Projects\Fily-web\src\utils\fileParser.ts` (401 lines, read in full).
Port target: `lib/features/hub/device_file_inspector.dart` (+ reuse of `core/security/security_scanner.dart`, `core/crypto/crypto_workspace.dart`). Strings are verbatim.

## Types

```ts
IncomingFileCheck =
  | { kind: 'pdf-pending'; file; bytes: Uint8Array; scan: PdfPreScanResult; passwordPromptOnly?: boolean }
  | { kind: 'zip-archive'; file; bytes: Uint8Array; manifest: ZipArchiveManifest }
  | { kind: 'ready'; doc: FilyDocument }
```

Flutter equivalent: `IncomingFileInspection` sealed/discriminated type with the same three kinds.

## `formatFileSize(bytes)`
`< 1024` → `"{bytes} B"` · `< 1048576` → `"{round(kb)} KB"` · else → `"{(kb/1024).toFixed(1)} MB"`.

## `inspectAndParseDeviceFile(file, { autoScanBeforeOpen })` — step order

Common setup: `validateGeneralFileSize(file)` (0-byte / >50 MB throw), `ext` = last dot segment lowercased, `sizeLabel = formatFileSize(file.size)`, `safeName = sanitizeFilename(file.name)`, `id = "doc-{Date.now()}-{rand4}"`.

1. **`.zip`** → `bytes = await file.arrayBuffer()`, `manifest = await inspectZipArchive(bytes, file.name)` → `{ kind: 'zip-archive', file, bytes, manifest }`. (ZIP manifest extraction = own module; web `zipExtractor.ts`. Scope: Phase 1 ZIP tool stub per plan — decide parsing depth there.)
2. **Images** (`.png .jpg .jpeg .webp .gif .bmp .svg`) → `asset = readImageFileToAsset(file)`; `doc = convertImagesToPdfDocument([asset], { outputName: safeName w/o ext, pageSize: 'fit' })`; `doc.sizeLabel = sizeLabel`; `doc.sha256 = computeSha256Hex(bytes)` → `{ kind: 'ready', doc }`. (Images→PDF conversion = fileConverter.ts; Phase 4 per plan — Phase 1: images accepted by file list but can throw "not yet" or route to converter stub. Record decision.)
3. **`.pdf`**:
   - `bytes`; `headText = latin1-decode(first 1024 bytes)`; if NOT contains `%PDF-` → **throw** `Invalid PDF header: this file does not begin with a valid %PDF- signature.`
   - if `autoScanBeforeOpen` → `scan = await preScanPdfBytes(file, bytes)` → `{ kind: 'pdf-pending', file, bytes, scan }` (→ PdfSafetyModal).
   - else (autoScan OFF): try `parsePdfWithSafetyPipeline(file, bytes, null, { openMode: 'safe-copy', skipLinkInspection: true })` → `{ kind: 'ready', doc }`.
     - catch `PdfPasswordRequiredError` → `scan = await preScanPdfBytes(...)` → `{ kind: 'pdf-pending', ..., passwordPromptOnly: true }`.
     - other errors rethrow.
4. **`.xlsx .xls .csv`**: `XLSX.read(buffer, { type:'array', cellFormula: true })`; `sheets = SheetNames.slice(0,12).map(sheetName => …)`:
   - `range = decode_range(ws['!ref'] || 'A1')`; `colCount = max(1, min(20, e.c - s.c + 1))`; `rowCount = max(1, min(100, e.r - s.r + 1))`.
   - cell text: missing → `''`; has formula `f` → `"=" + String(f).slice(0,511)`; `v` present → `String(v)`; else `''`.
   - `columns` = first matrix row (trimmed, `Column {i+1}` for empty) if it has any non-empty, else all `Column {i+1}`.
   - `rows` = `matrix.slice(1)` if length>1 else `[columns.map(() => '')]`.
   - `firstSheet = sheets[0] ?? { name:'Sheet 1', columns:['Column A','Column B'], rows:[['','']] }`.
   - doc: `name: safeName`, `format:'excel'`, `editedLabel: 'Imported from device'`, `metaExtra: "{n} {sheet|sheets} · {rows.length} rows"`, `pinned:false, drive:'local', sha256`, `excelData: { activeSheet: firstSheet.name, columns, rows, sheets }`.
5. **`.docx`**: `mammoth.convertToHtml({ arrayBuffer })` → DOMParser HTML; iterate `body` children: `h1|h2|h3` → flush current section + new heading; other trimmed text → append to body. Initial heading = safeName minus `.docx`. Final flush always (body falls back to `'Document imported cleanly.'`). Section ids `sec-{ms}-{idx}`. doc: `format:'word'`, `editedLabel:'Imported from device'`, `metaExtra: "{n} {section|sections}"`, `wordData: { title: safeName minus .docx, subtitle: "Imported from device · {sizeLabel}", sourceFormat:'docx', sections, comments:[] }`.
6. **`.html .htm`**: read text, sha256 of text; DOMParser; **remove `script,style,noscript,iframe` nodes**; `docTitle = <title> || safeName minus ext`; iterate `body.querySelectorAll('h1,h2,h3,p,li,blockquote,pre')`; heading logic as docx; `li` gets `• ` prefix; final fallback chain `joined || bodyText || 'Imported HTML content.'`; ids `sec-html-{ms}-{idx}`. doc: `name: "{safeName minus ext}.docx"`, `format:'word'`, `editedLabel: 'Converted from HTML'`, `wordData: { title: docTitle, subtitle: "HTML converted safely · {sizeLabel}", sourceFormat:'docx', … }`.
7. **`.txt .md .markdown .json`** (fallthrough): `text = file.text()`; sha256 of text; if json → `JSON.stringify(sanitizeJsonValue(JSON.parse(text)), null, 2)` (on parse error keep raw text). `parsedText = parsePlainOrMarkdownDocument(safeName, safeBodyText, ext)`; doc: `name: safeName`, `format:'word'`, `editedLabel:'Imported from device'`, `metaExtra: "{n} {section|sections}"`, `wordData: { title: parsedText.title, subtitle: "{SOURCE_FORMAT uppercase} · {sizeLabel}", sourceFormat: parsedText.sourceFormat, sections, comments:[] }`.

## `parseDeviceFile(file, {autoScanBeforeOpen})`
`inspect → ready ? doc : (zip ? throw 'ZIP archives must be opened with the ZIP Archive Extractor.' : parsePdfWithSafetyPipeline(file, bytes, scan, { openMode: scan.riskLevel==='low' ? 'as-is' : 'safe-copy' }))`.

## `exportExcelWorkbook` (lines 353–401)
XLSX write-out with formula cells (`=…` → formula + computed value via `getNumericCellValue`), numeric coercion, `sanitizeFilename(name, '.xlsx')`. **Out of Phase 1 scope** (export center = later phase).

## Phase 1 Flutter scope — DECIDED (2026-12-17), per plan §1.1 package gates
- **PDF = full path.** Header check + `SecurityScanner.preScanPdf` via `compute()` + safety modal + `autoScanBeforeOpen` honored (auto-off → direct "ready"; password-guard fallback → `passwordPromptOnly`). On open-mode choice the doc gets a **minimal `pdfData` shell**: `totalPages: scan.estimatedPages, currentPage: 1, signed: false, needsCounterSign: false, pages: [Page 1 with one section 'SECTION 1. IMPORTED PDF SHELL' / 'Document imported into Fily. Full page rendering arrives with the Fily PDF engine (Phase 2).']`; real content parsing (`pdfEngine.ts` port) = Phase 2.
- **`.txt/.md/.markdown/.json` = full pure-Dart import** (cheap, no packages): port `parsePlainOrMarkdownDocument` → `lib/core/doc/text_document_parser.dart`; JSON is sanitized via `CryptoWorkspace.sanitizeJsonValue` + pretty-printed before parsing (parse error → keep raw text).
- **`.xlsx/.xls/.csv`, `.docx`, `.html/.htm`, images, `.zip` = polite deferral.** The picker accepts them (accept list unchanged for 1:1), but the pipeline returns a notice and does NOT create a doc: the `archive`/`excel`/`csv`/`image`/`pdf` packages land in Phases 2–4 per §1.1, and ZIP tools ship with `archive`. Notice strings (verdict `DeferredNotice`): `'{name}: {ext} import arrives with a later phase (see Fily plan §1.1). Only PDF, .txt, .md and .json can be imported right now.'` / `'{name}: استيراد {ext} سيصل في مرحلة لاحقة (راجع خطة Fily §1.1). يمكن استيراد PDF و.txt و.md و.json فقط الآن.'`
- Port target file: `lib/features/hub/device_file_inspector.dart` — `IncomingFileInspection` sealed class (3 kinds: `pdfPending` / `zipArchive` (accepted but deferred notice in Phase 1) / `ready` / `deferred`).
