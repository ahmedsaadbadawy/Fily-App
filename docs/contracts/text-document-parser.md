# Contract: textDocumentParser.ts (web) → Flutter port

Source: `D:\Front-End\My_Projects\Fily-web\src\utils\textDocumentParser.ts` (294 lines, read in full — the LAST web file; do NOT re-read).
Port target: `lib/core/doc/text_document_parser.dart`.

## `parsePlainOrMarkdownDocument(fileName, rawText, ext, nowSeed = Date.now())`

Returns `{ title: string; sourceFormat: 'txt' | 'md' | 'json'; sections: WordSection[] }`.

`ext` is the lowercased extension (e.g. `md`, `markdown`, `txt`, `json`).

### baseTitle
`fileName` with trailing `.md | .markdown | .txt | .json` removed; if that yields empty, fall back to the raw `fileName`.

### Empty input
If `rawText.trim()` is empty → single section:
- md: `{ id: 'md-{seed}-0', heading: baseTitle, body: normalized.trim() }` (body = the whole normalized text, i.e. `''` if truly empty)
- txt/json: `{ id: 'txt-{seed}-0', heading: baseTitle, body: normalized.trim() }`
where `normalized = rawText.replace(/\r\n/g, '\n').trim()`.

### Markdown branch (`ext === 'md' || ext === 'markdown'`)
Walk lines; accumulate a `buffer`:
- A line matching `/^#\s+(.*)$/` (exactly one `#`):
  - **Only** if no sections have been emitted yet AND buffer is empty → this H1 becomes `title` (docTitle) and is skipped (not a section).
  - Otherwise → flush current section, start new with `heading = h` (or fallback).
- A line matching `/^(##|###)\s+(.*)$/` → flush current section `{ id: 'md-{seed}-{idx}', heading: h || (firstSection ? 'Overview' : 'Section {sectionCount + 1}'), body: buffer.join('\n').trim() }`; start new.

**Heading fallback rule (exact):** when the heading text is empty:
- if it is the very first flushed section (no sections yet) → `'Overview'`
- else → `'Section {existingSections.length + 1}'`

- Section cap: **60** — ignore further headings/blocks beyond.
- After the loop: flush the final section the same way (idx counts flushed sections).
- `title` = captured H1 or `baseTitle`.

### Plain text / JSON branch
- Split on `/\\n{2,}/` (blank-line paragraphs), trim each, drop empties, cap at **60**.
- Section i: `{ id: 'txt-{seed}-{i}', heading: i === 0 ? baseTitle : 'Section {i + 1}', body: paragraph }`.
- If no paragraphs → single section `{ id: 'txt-{seed}-0', heading: baseTitle, body: normalized.trim() }`.
- (JSON is pre-sanitized by the CALLER — `file-parser.md` step 7 — before calling this function; this function treats it as plain text.)

### `sourceFormat`
`md`/`markdown` → `'md'`; `json` → `'json'`; else `'txt'`.

## Renderer tokenizers — NOT part of import (Phase 3 Word UI)

`parseInlineMarkdown(text)` and `parseMarkdownBlocks(text)` produce render-token arrays for the Word editor's live preview (bold/italic/code/links; blocks: hr, code fence, table with `:?-{2,}:?` separator row, h1–h3, quote, checklist `- [x]`, ul, ol, p). Phase 1 port does **not** include them (no Word editor yet). Re-read this file section when implementing the Word editor in Phase 3.

## Flutter notes
- `WordSection` exists in `lib/core/models/word_models.dart` (`id/heading/body`).
- `WordSourceFormat` enum exists: `docx/txt/md/json`.
- Keep the function deterministic (seed as an `int` param defaulting to `DateTime.now().millisecondsSinceEpoch`) so tests can pin ids.
