# Fily Mobile/Desktop — Complete Execution Plan (Offline-First Flutter Port)

> **Reference document.** This is the single source of truth for turning `Fily-web`
> (`d:\Front-End\My_Projects\Fily-web\src`) into an offline-first Flutter app at
> `D:\flutter_projects\fily`. Every phase lists exact files, verified packages,
> test cases, and exit criteria. Re-read this before starting each phase.

---

## 0. Verified Current State (as of 2026-12-16)

| Item | Verified value |
| :--- | :--- |
| Flutter | 3.47.6 (stable) |
| Dart SDK | 3.13.5 |
| Repo | `D:\flutter_projects\fily` — clean git tree, starter scaffold only |
| Web reference | `d:\Front-End\My_Projects\Fily-web\src` (30 files, fully inspected) |

### Existing scaffold (keep & adapt, do NOT rewrite blindly)
- **State management:** `flutter_bloc` (8.1.6) + `equatable` — per-feature Cubits (`lib/features/<name>/presentation/cubit/…`)
- **DI:** `get_it` (8.0.3) in `lib/core/di/injection.dart` (`final sl = GetIt.instance`)
- **Localization:** `easy_localization` (3.0.7) with `CodegenLoader` (`lib/generated/codegen_loader.g.dart`, `locale_keys.g.dart`), JSON at `assets/translations/{en,ar}.json`. **Defaults are AR-first** (`startLocale/­fallbackLocale: ar`) — Fily-web is also AR-first (`getDefaultWorkspaceSettings().lang = 'ar'`), so keep this.
- **Sizing:** `flutter_screenutil` 5.9.3, design size `428×993` (keep for hub/mobile views; PPT/Excel canvases use fixed logical sizes).
- **Storage primitives:** `hive` 2.2.3 + `hive_flutter` 1.1.0 (init in `main.dart` via `CacheHelper.initCache()`) — used for lightweight **settings** storage.
- **Networking:** `dio`, `connectivity_plus`, `fluttertoast` — present in scaffold but **Fily is 100% offline**: no features may call the network. Keep `dio`/`connectivity_plus` dependencies (scaffold) but never import them in features. (Removing them is out of scope for Phase 0.)
- **Existing views:** `SplashView` (2s delay → `SplashGoToHome`/`SplashGoToLogin` from `hasSavedSession` token flag) — adapt to the Fily splash (fast/skippable, no network): home path only; login path retired (Fily-web's `LoginScreen` is a local identity form, no backend — port as `features/login` only if time allows, default to guest/auto identity).

### Spec ↔ source discrepancies (decisions locked — do not silently flip)
1. **Formula engine caps:** Spec says length ≤ 200 / depth ≤ 12 / range ≤ 1000 cells. The web source (`formulaEngine.ts`) uses **512 / 32 / 5000** and the web test suite is calibrated to those. **Decision: port the source values (512/32/5000)** so behavior + existing tests 1:1 map. Expose them as named constants at the top of `formula_engine.dart` so they can be tightened later in one place.
2. **`sanitizeFilename`:** source strips `^\.+` *then* caps at 120 and appends `fallbackExt` — port verbatim (Dart `String.replaceAll` with `RegExp`).
3. **`isSafeExternalUrl`:** `cryptoWorkspace.ts` allows **`http:`/`https:` only** (used by PDF link scanner + scanner). `documentMutations.ts` has a second copy that **also allows `mailto:`** (used for opening links). **Decision: one canonical `UrlSanitizer.isSafeExternalUrl` (http/https)**; link-opening path separately permits `mailto:` via `isShareableUrl`. Document in `url_sanitizer.dart` header.
4. **ZIP extraction:** web uses `DecompressionStream('deflate-raw')` + CRC-32 check. Dart has **no** `DecompressionStream`. **Decision: use the `archive` package** (`ZipDecoder().decodeBytes` + per-entry `Inflate`/stored copy) behind a pure `ZipGuard` API that enforces the same caps (60 MB / 500 entries / 35 MB per entry / 120 MB total / 250× ratio) *before* decompression, and re-check decompressed size + CRC-32 (`archive` exposes entry metadata; verify with `computeCrc32` port of `ooxmlBuilder.ts`). Entry listing (manifest) is parsed from the **central directory** via `archive`'s `ZipFileSystem` so previews never require full extraction.
5. **PDF rendering:** web rasterizes with pdfjs. Dart: `syncfusion_flutter_pdf` is commercial; **Decision: `pdfrx` (free)** for read/render/extract + `pdf` package (Dart, writes PDF) for merge/split/export building, with `crypto` for hashing page images. If `pdfrx` proves unsuitable during Phase 2, fall back to `pdfx` (same author, lower-level) — keep the boundary in `lib/core/pdf/` so the choice is swappable.
6. **`Caveat` and `Red Hat Text` licensing:** all five fonts are OFL; must obtain `.ttf` files before Phase 0 build step that bundles them (see 1.0b).

---

## 1. Core Directives (binding, from the master prompt)

1. **100% offline:** every parser, renderer, formula evaluator, converter, ZIP extractor, redaction engine and crypto op runs on-device. Zero required network calls. No feature may import `dio` or `connectivity_plus`.
2. **Two workspace modes** (user-selectable in Settings → Storage):
   - **Offline Vault Mode (default):** workspace JSON (documents, signatures, activity) is persisted as an **encrypted `.fily` envelope** (PBKDF2-SHA256 210k + AES-256-GCM) in the app sandbox. Vault passphrase is either (a) an app-set master passphrase the user chooses at first launch, or (b) derived via `flutter_local_authentications`-style secure key — **Decision:** user-chosen passphrase stored through `flutter_secure_storage` (Keychain/Keystore) keyed by user; in-memory cache of the derived key while app is alive. Settings (theme/lang/workspace mode) persist unencrypted in Hive (no secrets).
   - **Ephemeral Privacy Mode (toggle):** state lives in memory only. Inactivity **15 min** → auto-clear; at **13 min** a warning banner appears (**2 min** left); "Clear Now" wipes instantly. Wipe clears all `FilyDocument`s, `SavedSignature`s, session activity, in-memory PDF byte stores, and derived keys.
3. **Package verification gate:** before ANY `pubspec.yaml` change, run `pub_dev_search` (Dart MCP) **and** `context7` to confirm the latest compatible major + current API surface. Record the chosen version in the checklist below. Never guess.
4. **Clean architecture:** `core/` (theme, localization, models, security, crypto, storage, pdf, excel engines, widgets) + `features/` (feature-first: data/domain/presentation). **Pure Dart engines** (`security_scanner`, `crypto_workspace`, `formula_engine`, `zip_guard`, converters, `document_mutations`) live under `lib/core/` and **must be platform-free + unit-tested** (no Flutter imports). Heavy work runs in isolates via `compute()`.
5. **EN (LTR) / AR (RTL)** full parity. Fonts bundled offline (rule below). `Cairo` for all AR UI text; `Red Hat Text`/`Radio Canada Big` for EN; `JetBrains Mono` for hashes/formulas; `Caveat` for typed signatures. `fontFeatures: [FontFeature.tabularFigures()]` on counters, page numbers, file sizes, cells.

### 1.0 Offline Font Rule (Phase 0 hard gate)
Bundle in `assets/fonts/`: `RedHatText-{Regular,Medium,SemiBold,Bold}.ttf`, `RadioCanadaBig-{Regular,Medium,SemiBold,Bold}.ttf`, `Cairo-{Regular,Medium,SemiBold,Bold}.ttf`, `JetBrainsMono-{Regular,Medium,Bold}.ttf`, `Caveat-Regular.ttf`. Declare in `pubspec.yaml` `flutter:` section. **Source:** download OFL builds from the canonical GitHub releases (Google Fonts / IBM / RedHatDesign / JetBrains) — record URLs in `assets/fonts/README.md`. If any fetch is unavailable at Phase 0, stop and ask the user rather than substituting a different typeface.

### 1.1 Package verification checklist (fill during Phase 0 — do not add until verified)

| Capability | Chosen | Verified version (pub.dev, 2026-12-16) | Added in | Notes |
| :--- | :--- | :--- | :--- | :--- |
| Immutable models (runtime) | `freezed_annotation` | **3.1.0** | Phase 0 | pairs with `freezed` 4.0.3 |
| JSON annotation | `json_annotation` | **4.12.0** | Phase 0 | |
| Codegen | `build_runner` / `freezed` / `json_serializable` | **2.17.2 / 4.0.3 / 6.15.2** | Phase 0 (dev) | run via `dart run build_runner build` |
| Crypto primitives | `cryptography` + `crypto` | **2.9.0 + 3.0.8** | Phase 0 | PBKDF2 210k + AES-GCM via `cryptography`; SHA-256 hex via `crypto`. Context7 has no Dart index → API verified against pub-cache source after `pub get`. |
| Secure key storage | `flutter_secure_storage` | **11.2.0** | Phase 0 | passphrase-at-rest (Keychain/Keystore) |
| Local dirs | `path_provider` | **2.1.6** | Phase 0 | `getApplicationSupportDirectory()` for `.fily` vault |
| File picking | `file_picker` | **13.6.3** | Phase 1 | import local files |
| Share/export | `share_plus` | **13.3.1** | Phase 4 | share exported bytes |
| PDF read/render | `pdfrx` (fallback `pdfx`) | **3.7.0** (fb 2.11.1) | Phase 2 | boundary isolated in `core/pdf/` |
| PDF build/merge/split | `pdf` | **3.13.1** | Phase 2 | clean-PDF builder |
| ZIP/OOXML | `archive` | **4.7.1** | Phase 4 | central dir, inflate, zip-bomb guard; also OOXML (docx) build in Phase 3 |
| XLSX read/write | `excel` | **4.0.6** | Phase 3 | `.xlsx` import/export |
| CSV | `csv` | **8.1.0** | Phase 3 | CSV import/export + formula-injection guard |
| Images | `image` | **4.13.1** | Phase 2 | redaction pixel-burn, overlays, image→PDF |
| Charts (Excel) | custom `CustomPainter` | — | Phase 3 | no extra dep |
| Icons | Material icons (scaffold) | — | — | — |
| Biometric (optional) | `local_auth` | defer | — | Phase 5 if requested |

> **Staggering rule:** a package is added to `pubspec.yaml` in the phase that first uses it (verified above), to keep `pub get` minimal each phase.

**Rule:** a row may be marked "used" only when the version is verified through both `pub_dev_search` and `context7`, and `flutter pub get` succeeds.

---

## 2. Target Folder Structure (`lib/`)

```text
lib/
├── main.dart                        # init: EasyLocalization, ScreenUtil, Hive, DI, vault bootstrap
├── app.dart                         # MaterialApp: FilyTheme(light/dark), locale dir, IdlePrivacyGuard
├── core/
│   ├── theme/
│   │   ├── fily_colors.dart         # exact tokens (index.css) + doc-format colors
│   │   ├── fily_typography.dart     # roles: display/headline/label/title/body/mono/signature; LTR & RTL sets
│   │   └── fily_theme.dart          # ThemeData light & dark builders
│   ├── localization/
│   │   ├── meta_localizer.dart      # drive names/status, stamp labels, relative time, N pages/… (port i18n.ts)
│   │   └── (easy_localization JSON: assets/translations/{en,ar}.json + codegen loader keep)
│   ├── models/
│   │   ├── doc_format.dart  drive_source.dart  app_screen.dart  hub_bottom_tab.dart
│   │   ├── pdf_models.dart         # PdfData, PdfPageContent, PdfTextItem, overlays, security report
│   │   ├── word_models.dart        # WordData, WordSection, WordComment, WordImageAttachment
│   │   ├── excel_models.dart       # ExcelData, ExcelSheet
│   │   ├── ppt_models.dart         # PptData, PresentationSlide, SlideMetric, SlideOverlayElement, InkStroke
│   │   ├── workspace_models.dart   # SavedSignature, SessionActivityEntry, ConnectedDrive, WorkspaceSettings
│   │   └── fily_document.dart      # FilyDocument + PriorityAction
│   ├── security/
│   │   ├── security_scanner.dart   # 50MB cap, %PDF- magic, 65k objs, 11 tokens, SHA-256, URL classify
│   │   ├── redaction_presets.dart  # 5 regex presets (port REDACTION_PRESETS)
│   │   └── url_sanitizer.dart      # isSafeExternalUrl (http/https), isShareableUrl, sanitizeFilename
│   ├── crypto/
│   │   └── crypto_workspace.dart   # sha256Hex, PBKDF2 210k, AES-256-GCM encrypt/decrypt .fily, envelope
│   ├── excel/
│   │   └── formula_engine.dart     # tokenizer + recursive-descent parser + 28 fns + caps + catalog
│   ├── storage/
│   │   ├── offline_vault_service.dart # .fily file I/O, save/load, settings (Hive)
│   │   ├── secure_key_store.dart    # flutter_secure_storage passphrase store
│   │   └── idle_privacy_guard.dart  # 15-min timer, 2-min warning, clear-now, on-wipe callback
│   ├── pdf/
│   │   ├── pdf_safe_open.dart      # pipeline: as-is | safe-copy | rasterized (+password prompt)
│   │   ├── pdf_page_renderer.dart  # isolate: page → JPEG/PNG bytes
│   │   ├── pdf_builder.dart        # merge/split/extract via `pdf`
│   │   └── pdf_diff.dart           # page-text diff lines
│   ├── zip/
│   │   └── zip_guard.dart          # caps, path-traversal sanitize, manifest via central dir, extract
│   ├── doc/
│   │   ├── document_mutations.dart # reorder/dup/normalize excel sheets, slide clones (pure)
│   │   └── page_remap.dart         # add/duplicate/move/delete page + atomic overlay remap (pure)
│   ├── templates/
│   │   └── initial_documents.dart  # port INITIAL_DOCUMENTS / INIT signatures / drives + Create templates
│   └── widgets/                      # FilyBadge, ConfirmDialog, FilyToast, RiskChip, EmptyState, FilyButton
├── features/
│   ├── splash/           # port of existing SplashView → Fily splash (fast/skippable) → hub
│   ├── hub/
│   │   ├── documents_tab.dart      # search, pin, filter (format/drive), import, priority-action banner
│   │   ├── quick_edit_tab.dart     # one-tap: Sign NDA / Fix Forecast / Proposal / Convert / Inspect ZIP
│   │   ├── signatures_tab.dart     # signature gallery + delete
│   │   ├── tools_tab.dart          # PDF tools, Convert, ZIP, Export/Import .fily, Activity log, Clear
│   │   ├── document_hub.dart       # 4-tab shell + PdfSafetyModal + CreateDocumentModal + SignaturePadModal
│   │   └── cubits/ (hub_cubit, workspace_cubit)
│   ├── create_document/# blank + template (Service_Agreement / Project_Proposal / Monthly_Budget / Quarterly_Pitch)
│   ├── pdf_studio/
│   │   ├── pdf_studio.dart         # 3 modes: Read | Annotate&Edit | Sign&Fill
│   │   ├── read_mode.dart          # zoom/rotation/jump, security report, safe links
│   │   ├── annotate_mode.dart      # text edit, highlight, overlays, drag/scale/rotate, undo/redo, ink+eraser
│   │   ├── sign_fill_mode.dart     # place saved/typed signatures, counter-signer
│   │   ├── redact_bar.dart         # 5 presets + keyword + draw box + Apply Permanently (pixel-burn)
│   │   ├── page_manager.dart       # add/dup/move/delete + atomic remap
│   │   └── pdf_tools_modal.dart    # merge, split/extract, page-text diff
│   ├── word_editor/    # sections, typography, images, comments, find/replace, count, import/export
│   ├── excel_editor/   # virtualized grid, formula bar, sheets, stats, bar chart, CSV guard
│   ├── ppt_viewer/     # 16:9 canvas, 4 layouts, 4 theme variants, KPIs, overlays, ink, filmstrip, presenter
│   ├── signatures/     # draw (CustomPainter) + type (Caveat) pad, save to vault
│   ├── convert_center/ # cross-format matrix + image→PDF (fit/a4/letter)
│   ├── export_center/  # scrub metadata, watermark, page scope, HD/Compact, SHA-256 display
│   └── zip_archive/    # manifest list, text/image preview, safe extract into workspace
└── (generated/ remains)
```

**Dependency direction (do not violate):** `features → core`; `core` never imports `features`. Pure-engine files under `core/{security,crypto,excel,zip,doc}` import only `dart:core`, `dart:math`, `dart:convert`, `package:crypto`, `package:cryptography`, `package:archive` — never `package:flutter/*`.

---

## 3. Phase Plan

### Phase 0 — Foundation, Theme, Localization, Models, Storage (FIRST)
**Goal:** buildable, themed, localized shell + all immutable models + security/crypto/vault core with tests. No feature UI yet (hub is a stub).

Steps:
1. **Packages:** verify rows of §1.1 via `pub_dev_search` + `context7`. Add to `pubspec.yaml` (expected additions, pending verification): `freezed_annotation`, `json_annotation`, `crypto`, `cryptography`, `flutter_secure_storage`, `path_provider`, `file_picker`, `share_plus`, `archive`, `excel`, `csv`, `image`, `pdfrx`, `pdf`. Dev: `build_runner`, `freezed`, `json_serializable`, `mockito` (or plain hand-written fakes to keep it light). Keep existing deps.
2. **Fonts:** bundle the 5 font families (§1.0) into `assets/fonts/` + `pubspec.yaml` `fonts:` entries + `assets/fonts/README.md` (sources).
3. **Theme:** `fily_colors.dart` (exact §4 tokens), `fily_typography.dart` (roles + LTR/RTL font mapping + `tabularFigures` helper `TextStyle.tabular`), `fily_theme.dart` (`FilyTheme.light()/dark()` building `ColorScheme` + `TextTheme` + `AppBar/BottomNav` styles).
4. **Localization:** expand `assets/translations/{en,ar}.json` for all hub/create/safety-modal terms (keep nested `app.*`/`auth.*`), regenerate `locale_keys.g.dart` via the existing codegen loader, add `meta_localizer.dart` (port of `i18n.ts` incl. AR exact-counts map + `N pages/slides/sections/rows` transforms). RTL: `MaterialApp` uses `Locale('ar')` → widget tree is RTL automatically; verify `TextDirection` flips in widgets that hardcode alignment.
5. **Models:** freezed + `json_serializable` for every type in §4 (enums as freezed unions or `enum` + custom `JsonEnum`), matching `fily.ts` field-for-field. Add `initial_documents.dart` port (documents, signatures, drives, create-templates) in `core/templates/`.
6. **Security + Crypto (pure Dart):** `security_scanner.dart` (port of `securityScanner.ts`, 11 tokens verbatim), `crypto_workspace.dart` (envelope format `fily-encrypted-v1`, PBKDF2 **210 000**, AES-256-GCM, 16B salt / 12B IV, base64, ≥6-char passphrase), `url_sanitizer.dart` (`sanitizeFilename`, `isSafeExternalUrl` http/https, `isShareableUrl` +mailto), `redaction_presets.dart` (5 regexes verbatim). All take/return plain `Uint8List`/`Map`/`String` — testable without Flutter.
7. **Storage:** `offline_vault_service.dart` (locate `<ApplicationSupport>/fily_vault.fily`; `loadWorkspace()`→`WorkspaceSnapshot{documents, signatures, activity}` decrypted with stored passphrase; `saveWorkspace()` encrypts; settings in Hive `fily_settings` box: `lang, theme, workspaceMode, autoScanBeforeOpen, showAppbarControllers`), `secure_key_store.dart` (passphrase set/get via `flutter_secure_storage`), `idle_privacy_guard.dart` (stateless service: `start/resume/reset`, emits `warning` at 13:00, auto-clear at 15:00; `clearNow()`; emits via `ValueNotifier<IdleState>`; calls a `WipeHandler` callback set by app).
8. **App wiring:** `main.dart` keeps EasyLocalization+ScreenUtil+Hive+DI; add vault bootstrap (load or seed `INITIAL_*` when no vault file); `app.dart` applies `FilyTheme` by stored theme + locale + wraps home in `IdlePrivacyGuard` (ephemeral mode only). Adapt existing `SplashView`/`SplashCubit` to navigate to `DocumentHub` (stub) with the 3.7s Fily progress animation (port `fily-progress` keyframes, RTL-aware) and a Skip tap.
9. **Tests (Phase 0 exit gate):**
   - `crypto_roundtrip_test.dart`: encrypt→decrypt round-trips payload & equals; wrong passphrase throws; envelope fields (`format/cipher/kdf/iterations`) match; short passphrase throws; `sanitizeFilename` cases (control chars, `/\\`, `..`, `< > : " | ? *`, leading dots, >120 cap, fallback ext); `sanitizeJsonValue` drops `__proto__/constructor/prototype`; `isSafeExternalUrl` (http/https true; `javascript:`, `data:`, mailto false).
   - `security_scanner_test.dart`: 0-byte reject; >50 MB reject; bad `%PDF-` header reject; >65 000 objects reject; each of 11 tokens detected with correct severity & risk level; `/Encrypt` & `/ByteRange` flags; URI classification (https allowed, `javascript:` blocked → risk high); SHA-256 known-vector match.
   - `redaction_presets_test.dart`: each preset matches its sample (email, `+1 (415) 555-2671`, `4242 4242 4242 4242`, `DE89370400440532013000`, `123-45-6789`) and does NOT over-match negatives.
   - `workspace_models_test.dart`: every model round-trips `toJson`→`fromJson` to equality; enum values match web string forms (`google_drive`, `as-is`, `safe-copy`, `rasterized`…).
   - `idle_privacy_guard_test.dart` (FakeAsync or injected clock): warning at 13 min, auto-clear at 15 min, `clearNow` immediate, activity resets timer.
   - Run: `flutter analyze` (0 issues) + `flutter test` green **before** Phase 1.

**Phase 0 exit criteria:** `flutter run` shows themed Fily splash → 4-tab hub stub (documents list seeded from `INITIAL_DOCUMENTS`), AR/EN switch flips fonts & direction, light/dark toggle works, vault file created at rest, ephemeral-mode wipe works, all Phase 0 tests pass.

---

### Phase 1 — Security Scanner UI, Crypto Vault Flow & Document Hub
1. `PdfSafetyModal` (risk chip low/medium/high, findings list, removable items, open-mode selector **As-Is / Safe Copy / Rasterized**) — fed by `security_scanner.dart` + `compute()` on file bytes.
2. Hub tabs (4) fully: search, pin/unpin, filter by format & drive, priority-action banner, import picker (→ `file_picker`), desktop drag&drop — **DECIDED (2026-12-17): file-picker only, no DnD library.** Verified: `flutter_dnd` is the Android "Do Not Disturb" plugin (not drag-and-drop), `flutter_dropzone` is web-only (no mobile SDK), and `flutter_dnd_windows` is alpha-quality; the web drag&drop targets desktop browsers with no clean mobile equivalent. Import goes through the "Open File" FAB + import buttons (multi-select, web accept list); no drag overlay on mobile, create button, quick-edit shortcuts (Sign NDA / Edit Forecast Formulas / Edit Proposal / Convert / Inspect ZIP → deep-link stubs), signatures gallery, tools grid (PDF tools, Convert, ZIP, **Export/Import Encrypted `.fily` Backup** (passphrase prompt → `encryptWorkspacePayload`/`decryptWorkspacePayload`), Session Activity Log, **Clear Session Memory** (with confirm)).
3. `CreateDocumentModal` (blank × 4 formats + 4 named templates from `core/templates/`), `SignaturePadModal` (draw canvas via `CustomPainter` + typed `Caveat` → `SavedSignature` to vault).
4. Session activity: every open/scan/redact/export/clear/create appends `SessionActivityEntry` (persist in vault).
5. Wire `autoScanBeforeOpen` setting (default: scan before opening any PDF; toggle in Tools).

**Import pipeline scope — DECIDED (2026-12-17), per §1.1 package timing:**
- **PDF = full path:** header check (`%PDF-` in first 1024 bytes) → `SecurityScanner.preScanPdf` via `compute()` → `PdfSafetyModal` (honors `autoScanBeforeOpen`; password-guard fallback → `passwordPromptOnly` mode). On open-mode choice the doc is created as a **minimal `pdfData` shell** (page count from scan, empty sections); real page parsing/rendering is Phase 2 (`pdfEngine` port). Matches exit criterion "opens in hub PDF stub."
- **`.txt / .md / .markdown / .json` = full pure-Dart import** (port `textDocumentParser.parsePlainOrMarkdownDocument` into `core/doc/text_document_parser.dart`; JSON goes through `sanitizeJsonValue` first).
- **`.html/.htm`, `.docx`, `.xlsx/.xls/.csv`, images, `.zip` = accepted by the picker but show a deferred notice** (`html`/`archive`/`excel`/`csv`/`image` packages are scheduled Phase 2–4 per §1.1; deep DOM/ZIP parsing deferred with the ZIP tools).
- **"Open" for any created/imported doc** = per-format hub stub screen (`DocumentStubScreen`, back button, doc meta + findings) until the real editor lands (Phases 2–4).

**Exit:** `flutter analyze` 0 issues; tests: hub state transitions (pin/filter/search), `.fily` export→import round-trip with passphrase, activity log append/trim; manual: import a benign PDF → safety modal → opens in hub PDF stub.

---

### Phase 2 — PDF Studio (core offline flagship)
1. **Safe-open pipeline** (`core/pdf/pdf_safe_open.dart`, isolate): as-is (render + text layer), safe-copy (strip `/JavaScript,/JS,/OpenAction,/AA,/Launch,/SubmitForm,/RichMedia,/XFA,/EmbeddedFile,/GoToR` via object rewriting or raster fallback; XFA disabled), rasterized (every page → flat JPEG, zero active elements), encrypted → **password prompt** then re-scan.
2. **Read mode:** pinch + button zoom, rotation, page jump, security report sheet, safe-link list (click → confirm "leaving Fily" → `url_launcher` **only** for http/https; mailto via share sheet).
3. **Annotate & Edit:** inline `PdfTextItem` edit/delete/highlight/font-scale; phrase highlight (4 colors) / strikethrough / replacement on sections; draggable+scalable+rotatable overlays: TextBox, Stamp (APPROVED/REVIEWED/CONFIDENTIAL/FINAL, localized), Shape (rect/circle/arrow/line/check/highlight-box), Image, Link annotation, Sticky note; freehand ink (strokes with `points`) + eraser (hit-test delete); **Undo/Redo stack** (snapshot-based on `PdfData`, cap 50).
4. **Search & Redact:** 5 presets + keyword (current page / all pages) + draw black box; `pendingRedactions` counter + warning banner; **Apply Redactions Permanently** = (1) pixel-burn boxes onto page image (`image` package, isolate), (2) clear undo/redo, (3) `pendingRedactions=0`, `redactionsApplied=true`, (4) log `redact`.
5. **Page Manager:** add blank, duplicate, move up/down, delete — all through `core/doc/page_remap.dart` (**port `remapPdfAfterPageOrder`**: renumber, `oldToNewPageMap`, remap notes/strokes/textBoxes/stamps/shapes/images/links/signatures + `highlights` keys; guard ≥1 page; currentPage clamping).
6. **PDF Tools modal:** Merge (≥2 docs, `pdf_builder.dart`), Split/Extract (page range → new doc), Compare (page-by-page text diff lines: added/removed/unchanged).
7. Performance: page render & redaction-burn in `compute()`; virtualized page list (keep N-1…N+1 rendered).

**Exit:** tests: `page_remap_test.dart` (add/dup/move/delete remap overlay pages + highlights keys + currentPage clamp + ≥1-page guard), merge/split doc structure, redaction burn reduces target pixels (image assert), safe-copy strips token strings; `flutter analyze` + `flutter test` green; manual: full NDA sign+counter-sign + redact a phone number permanently in airplane mode.

---

### Phase 3 — Word, Excel (+Formula Engine), Presentation
1. **Excel (pure engine first):** port `formula_engine.dart` verbatim from `formulaEngine.ts` (tokenizer precedence: comparison → concat(`&`) → `+ -` → `* /` → `^` (right-assoc) → unary; 28 functions incl. `SUMIF/COUNTIF` with criteria operators; `#CYCLE!` / `#ERR`; `buildCellLookupMap` with `Map<String,String>` — prototype-pollution-proof; display rounding `Math.round(x*100)/100` + 2-decimal formatting; `indexToColLetter`/`colLetterToIndex`; `buildSmartFormulaSnippet`). **Tests:** port all web test vectors from `workspaceLogic.test.ts` formula section + edge cases (deep recursion, 512+ char formula, 5000+ cell range, cycle, `#ERR` on bad syntax, string escapes `""`).
   Then UI: virtualized grid (fixed logical cells, `ListView`-based rows/cols or `CustomPaint`), formula bar + smart snippet autocomplete, multi-sheet tabs (add/rename/duplicate/delete via `document_mutations.dart`), add/delete rows & columns, column stats (sum/avg/min/max), live bar chart (custom `CustomPainter` from `chartColumnIdx`/`chartLabelColIdx`, animated), CSV/XLSX import/export; **CSV formula-injection guard:** prepend `'` to cells starting with `= + - @ \t \r` on CSV export.
2. **Word editor:** multi-section (add/reorder/duplicate/delete via `moveWordSection`/`duplicateWordSection`), typography (`fontSize` sm/md/lg, `fontFamily` sans/serif/mono, `textAlign` 4 ways), image attachments with caption + width %, comments with resolve toggle, find & replace (case-insensitive, section-spanning), live word count, transforms (upper/lower/trim), import `.txt/.md/.docx/.json` and export same (docx via `archive` OOXML zip using `ooxmlBuilder.ts` CRC-32 + XML template).
3. **PPT viewer/editor:** 16:9 canvas, 4 layouts (cover/bullets/metrics/split), 4 theme variants (indigo/slate/crimson/emerald) as color+type palettes, inline editing (kicker/title/subtitle/bullets/secondary/footers/notes), `SlideMetric` cards (add/edit/delete, accent, scale), overlays (callout/badge/rect/circle/arrow/image via `createSlideOverlayElement` defaults), ink per slide (`PptData.inkStrokes` map), filmstrip reorder (add/duplicate/move left-right/delete + `renumberSlides`), **fullscreen presenter** (swipe/keyboard nav, 5s auto-play toggle, laser pointer overlay, speaker notes view), export/print landscape 16:9 deck PDF (with notes page toggle).

**Exit:** formula engine test parity with web suite (100% of vectors), Excel UI renders 100×50 sheet at 60fps (isolate recompute on demand), Word docx round-trip (import→export→re-import equal sections), PPT deck prints with notes; `flutter analyze` + full `flutter test` green.

---

### Phase 4 — Export Center, Convert Center & ZIP Explorer
1. **Export Center:** block with warning when `pendingRedactions>0`; checklist (scrub metadata author/XMP/GPS, dynamic watermark text+opacity, page scope all/current/range, quality HD/Compact, mode safe-copy/rasterized/standard); produce file via `pdf_builder.dart`, compute & display **SHA-256** (copyable, `JetBrains Mono`), share/save (`share_plus`/`file_picker` save path), log `export`.
2. **Convert Center:** implement conversion matrix rows exactly as specified (PDF→docx/xlsx/pptx/png/jpeg/webp/md/txt/html/json; Word→pdf/docx/pptx/md/txt/html/json; Excel→pdf/xlsx/csv/docx/md/html/json; PPT→pdf/pptx/docx/md/txt/html/json) as pure-Dart mappers over `FilyDocument` (text/structure level — **not** pixel-perfect layout engines) + **Images→PDF** (multi-image, page size fit/a4/letter, one page each) in `core/convert/converters.dart` (each converter: `FilyDocument source → ConvertedResult{bytes, ext, metaLabel}`) with unit tests per target format.
3. **ZIP Explorer:** port `zip_guard.dart` from `zipExtractor.ts` caps (60 MB / 500 / 35 MB / 120 MB / 250×) + `sanitizeZipEntryPath` traversal block (`..`, absolute, drive) + DOS-date decode + entry kind classify; manifest via central directory (`archive`); text preview (≤1 MB) & image preview without full extraction; "Add to workspace" imports openable exts as new `FilyDocument`s (runs security scanner first for PDFs); batch extract with cumulative 120 MB guard + per-entry CRC-32 verify.

**Exit:** tests: zip guard (oversized archive, >500 entries, traversal path, 250× ratio synthetic, encrypted entry rejected, unsupported method rejected), converter matrix smoke tests (each format produces non-empty, well-formed output & stable SHA-256 for fixed input), watermark pixel check; `flutter analyze` + `flutter test` green; manual: full export→verify hash→share on device, airplane mode.

---

### Phase 5 — Verification & Offline Hardening
1. `flutter analyze` 0 issues; `flutter test` 100% (engines, remap, crypto, zip, converters, vault, idle guard).
2. **Airplane-mode pass** on Android + iOS + Windows (desktop): import file → PDF redact → `.fily` export/import → EN↔AR (fonts, RTL, localized stamps/metadata) → Dark↔Light → ephemeral auto-clear demo.
3. Perf: isolate-bound heavy ops; 60/120fps scroll on hub grid & Excel grid; memory ceiling check on 50 MB PDF raster path.
4. Doc: update `README.md` (build, offline guarantees, vault passphrase recovery notes) + `assets/fonts/README.md`.

---

## 4. Design Tokens (exact, port to `fily_colors.dart`)

```dart
// Doc format & semantic
const docPdf = 0xFFD32F2F;        const docPdfContainer  = 0xFFFFEBEE;
const docWord = 0xFF1E58A4;       const docWordContainer = 0xFFE8F0FE;
const docExcel = 0xFF0E7A3E;      const docExcelContainer= 0xFFE6F4EA;
const docPpt = 0xFFD13438;        const docPptContainer  = 0xFFFCE8E6;
const accent = 0xFF2563EB;        const accentSubtle = 0xFFEFF6FF;
const success = 0xFF15803D;       const warning = 0xFFB45309;
const error = 0xFFDC2626;

// Surface palette
//                    light        dark
// primary            #1E293B      #E2E8F0
// onPrimary          #FFFFFF      #0F172A
// primaryContainer   #F1F5F9      #334155
// onPrimaryContainer #0F172A      #F8FAFC
// surface            #FFFFFF      #0B0F17
// onSurface          #0F172A      #F8FAFC
// surfContainerLow   #F8FAFC      #111827
// surfContainer      #F1F5F9      #1E293B
// surfContainerHigh  #E2E8F0      #334155
// onSurfaceVariant   #475569      #94A3B8
// outline            #CBD5E1      #475569
// outlineVariant     #E2E8F0      #334155
```

Typography roles: `display/headline/label → Red Hat Text`; `title/body → Radio Canada Big`; `mono → JetBrains Mono`; `signature → Caveat`; AR: all UI roles → `Cairo` (fallback above). Splash progress: 3.7s `cubic-bezier(0.22,1,0.36,1)`, RTL-aware. Focus ring: 2px `accent`.

## 5. Security & Crypto Contracts (port verbatim)
- **Files:** ≤50 MB (`50*1024*1024`), reject 0-byte; PDF: `%PDF-` in first 1024 bytes (latin1), `N N obj` count ≤65 000, page count via `/Type /Page` (not `/Pages`).
- **11 active tokens (severity):** high → `/JavaScript /JS /OpenAction /AA /Launch /SubmitForm /RichMedia /XFA`; medium → `/EmbeddedFile /GoToR /URI`. Risk = high if any high, else medium if any medium, else low. `javascript:`/`data:` URIs ⇒ high.
- **Crypto envelope:** `{"format":"fily-encrypted-v1","cipher":"AES-256-GCM","kdf":"PBKDF2-SHA256","iterations":210000,"salt":b64(16),"iv":b64(12),"ciphertext":b64,"createdAt":ISO8601}`; passphrase ≥6 chars (trimmed); wrong key ⇒ GCM auth failure → throw.
- **ZIP caps:** 60 MB archive, 500 entries, 35 MB/entry, 120 MB total, 250× ratio (only when compressed>0 & uncompressed>1 MB); traversal (`..`, absolute, `A:\`) blocked/normalized + warned; `__MACOSX/` & `.DS_Store` skipped; duplicate safe-paths dedup-suffixed; encrypted/unsupported-method entries flagged `canOpenInFily=false`.

## 6. Definition of Done (global)
- [ ] `flutter analyze` — 0 errors, 0 warnings (infos acceptable only with justification).
- [ ] `flutter test` — 100% passing, engines fully unit-covered.
- [ ] Every heavy op isolated; UI thread never blocks >1 frame.
- [ ] EN + AR + light + dark all exercised on affected screens.
- [ ] No network import in `features/`; no `dio` usage.
- [ ] Vault file encrypted at rest; wipe verified in ephemeral mode.
- [ ] README updated per phase.
