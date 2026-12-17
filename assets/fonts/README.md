# Fily offline fonts

All fonts are **silently bundled for 100% offline rendering** — no runtime
network fetch (the web app uses `google_fonts` at runtime; this port does not).

| Family | Weights bundled | Used for (per `Fily-web/src/index.css`) |
| :--- | :--- | :--- |
| `Cairo` | 400 Regular, 500 Medium, 600 SemiBold, 700 Bold | **All Arabic UI text** (`[dir="rtl"]` fallback chain) — EN fallback for display/headline/label |
| `Red Hat Text` | 500 Medium, 600 SemiBold, 700 Bold | `--font-display`, `--font-headline`, `--font-label` (LTR) |
| `Radio Canada Big` | 400 Regular, 500 Medium, 600 SemiBold, 700 Bold | `--font-title`, `--font-body` (LTR) + EN fallback chain |
| `JetBrains Mono` | 400 Regular, 500 Medium, 600 SemiBold | `--font-mono` (hashes, formulas, file sizes) |
| `Caveat` | 600 Bold, 700 ExtraBold | `--font-signature` (typed signatures) |

## Source & license

Every file is the OFL-licensed static TTF of the exact family/weight the web app
loads from the Google Fonts CSS2 API
(`Cairo:400;500;600;700`, `Red+Hat+Text:500;600;700`,
`Radio+Canada+Big:400;500;600;700`, `JetBrains+Mono:400;500;600`,
`Caveat:600;700`).

- `tools/fetch_fonts.ps1` re-downloads all of them (run with
  `powershell -ExecutionPolicy Bypass -File tools/fetch_fonts.ps1`).
- Each download is validated for the TTF magic `00 01 00 00` before it is kept;
  Arabic glyph coverage for Cairo (ALEF/BEH/SEEN coverage records) was verified
  at audit time.
- Licenses (OFL 1.1) apply to all files:
  - Cairo — Mohamed Hamada, Google Fonts
  - Red Hat Text — Jonathan Barnbrook, Red Hat Foundry
  - Radio Canada Big — Robert Lebeck / Radio-Canada
  - JetBrains Mono — JetBrains (based on DejaVu Sans Mono by the DejaVu team)
  - Caveat — Impallari Type

The TTFs are full fonts (not latin subset files), so Arabic + Latin are both
covered in every file.
