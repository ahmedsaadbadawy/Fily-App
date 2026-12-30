# Fily

**Fily** is a 100% offline-first Flutter document studio for mobile and desktop. Every parser, renderer, formula evaluator, converter, ZIP extractor, redaction engine, and encryption operation runs strictly on-device with zero required network calls.

## Features

- **Document Hub (`lib/features/hub/`)** — 4-tab shell (Documents, Quick Edit, Signatures, Tools) with search, sort, format/drive filters, pinning, rename/duplicate/delete, and PDF pre-scan safety modal.
- **PDF Studio (`lib/features/pdf_studio/`)** — Read, Annotate & Edit, and Sign & Fill modes, undo/redo history, page manager with atomic overlay remapping (`PageRemap`), safe-open token neutralization (`PdfSafeOpen`), search & permanent redaction (`PdfRedactionBurn`), and Merge / Split / Diff tools.
- **Word Editor (`lib/features/word_editor/`)** — Multi-section editing, typography controls, images, comments, find & replace, live word count, and TXT/MD/DOCX/JSON import/export.
- **Excel Editor (`lib/features/excel_editor/`)** — Pure-Dart formula engine (`FormulaEngine`, 512-char / 32-depth / 5000-cell caps), multi-sheet management, column stats, live bar chart, CSV formula-injection guard, and XLSX/CSV import/export.
- **Presentation Viewer (`lib/features/ppt_viewer/`)** — 16:9 slide canvas, layouts, theme variants, metrics, overlays, ink per slide, filmstrip reordering, speaker notes, and fullscreen presenter.
- **Convert Center (`lib/features/convert_center/`)** — Cross-format conversion matrix and multi-image-to-PDF builder.
- **Export Center (`lib/features/hub/export_center_modal.dart`)** — Metadata scrubbing, dynamic watermark, page scope, quality/mode selection, copyable SHA-256 checksum, and redaction warning gate.
- **ZIP Explorer (`lib/features/zip_explorer/`)** — Guarded central-directory inspection (60 MB archive, 500 entries, 35 MB/entry, 120 MB total, 250× ratio caps), path-traversal sanitization, previews, and CRC-32-verified extraction.

## Offline & Privacy Guarantees

- **Zero feature network calls:** No file in `lib/features/` imports `dio`, `connectivity_plus`, or `package:http`.
- **Two workspace modes:**
  - **Offline Vault Mode (default):** Workspace state is encrypted at rest as a `fily-encrypted-v1` envelope (**PBKDF2-SHA256 210,000 iterations + AES-256-GCM**) in the app support directory (`fily_vault.fily`). Keys are managed via `flutter_secure_storage`.
  - **Ephemeral Privacy Mode:** Data lives strictly in memory; inactivity warning appears at **13 min** and auto-clears at **15 min** (or immediately via **Clear now**).
- **Passphrase recovery:** Because encryption is performed locally with your passphrase and no cloud backend exists, a forgotten `.fily` backup passphrase cannot be recovered.
- **Bundled offline fonts:** `Cairo` (AR), `Red Hat Text` & `Radio Canada Big` (EN), `JetBrains Mono` (hashes/formulas), and `Caveat` (signatures). Sources are documented in [assets/fonts/README.md](assets/fonts/README.md).

## Bilingual & Theming

- Full **Arabic (RTL, default)** and **English (LTR)** parity via `easy_localization` (`assets/translations/{en,ar}.json`).
- Light and dark Material 3 themes defined in `lib/core/theme/`.

## Getting Started

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
