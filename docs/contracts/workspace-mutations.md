# Contract: App.tsx mutations (web) → WorkspaceStore port

Source: `D:\Front-End\My_Projects\Fily-web\src\App.tsx` lines 140–415 (mutation handlers, read in full — do NOT re-read).
Port target: `lib/core/storage/workspace_store.dart` (+ `HubCubit` wiring for persistence).
Activity `detail` strings are **English, not localized** (web never t()-es them).

## logActivity (web App.tsx L161–176)
- entry `{ id: 'log-{Date.now()}-{random36(2,6)}', timestamp: toLocaleTimeString h/m/s 2-digit, action, detail }`
- `setSessionLog([entry, ...prev.slice(0, 49)])` → **cap 50, newest first** (already ported in `WorkspaceStore.log`).

## Initial session log
Single seed entry: `action 'open'`, `detail 'Started memory-only private workspace (zero disk persistence)'`, timestamp `HH:mm` (no seconds).
→ Already in `WorkspaceSnapshot.seedOpenEntry()`.

## handleOpenDocument(doc, intent?) (L270–281)
- set activeDoc + intent; `logActivity('open', 'Opened {doc.name}')`.
- Route: pdf→`pdf-editor`, ppt→`ppt-viewer`, word→`word-editor`, excel→`excel-editor`.
- Flutter Phase 1: `DocumentStubScreen` for all formats.

## handleTogglePin (L288–293)
- Flip `doc.pinned`. **No activity log. No editedLabel change.**

## handleRenameDocument(docId, newName) (L295–304)
- `trimmed = newName.trim()`; **no-op if empty** (modal stays open).
- Set `name: trimmed, editedLabel: 'Renamed just now'`. **No activity log.**

## handleDuplicateDocument (L306–323)
- Deep copy `JSON.parse(JSON.stringify(target))`.
- `id: 'doc-{Date.now()}'`, `name: target.name.replace(/(\.[^.]+)$/, '_copy$1')` (inserts `_copy` before the LAST extension only if a dotted extension exists), `editedLabel: 'Duplicated just now'`.
- **Prepend** to documents. `logActivity('create', 'Duplicated {target.name}')`.

## handleDeleteDocument (L325–344)
- If target exists: `logActivity('clear', 'Removed {target.name} from memory')`.
- Filter out. If it was the active doc → back to hub.
- **No confirm dialog on the web** (plan adds one; keep 1:1: menu Delete deletes directly — plan §188 does not require a delete confirm; do NOT invent one).

## handleCreateDocument (L346–353)
- **Prepend** doc. `logActivity('create', 'Added {doc.name} ({doc.format.toUpperCase()})')` — format UPPERCASE: `PDF/WORD/EXCEL/PPT`.

## handleAddSignature (L355–358)
- **Prepend** sig. **No activity log.**

## handleDeleteSignature (L360–363)
- Filter out. **No activity log.**

## handleToggleDrive(driveId) (L365–377)
- Flip `connected`; `statusText = !connected ? 'Session ready' : 'Paused'` (statusText is the EN text; AR localized at render time by `MetaLocalizer.localizeDriveStatus`).

## handleResetDemoWorkspace (L379–385)
- `documents = INITIAL_DOCUMENTS; signatures = INITIAL_SIGNATURES; drives = INITIAL_DRIVES`.
- `logActivity('open', 'Loaded sample workspace into session memory')`.

## handleImportWorkspace({documents, signatures}) (L387–395)
- **Replaces** both lists (does NOT merge).
- `logActivity('open', 'Decrypted {data.documents.length} documents into memory')`.
- NOTE: this same activity string is used for both the raw-JSON import and the decrypted `.fily` import.

## handleClearSessionMemory(reason) (L209–233)
- Empty documents/signatures, reset active/edit flags; keep drives intact (web: drives state stays).
- Session log → **single** `clear` entry, timestamp `HH:mm` (no seconds):
  - idle: `'Session automatically cleared from memory after inactivity'`
  - manual: `'All open documents and signatures cleared from memory'`
- Ported in `WorkspaceStore.clear()` — but note the web KEEPS drives; `WorkspaceStore.clear()` currently also empties drives. The web does NOT empty drives here; the drive list is static app-level state that survives clear. **Decision: keep `WorkspaceStore.clear()` as-is (empties drives too) unless it breaks the seed — revisit only if the plan requires it.** (Drives are re-seeded from INITIAL_DRIVES via the demo-reset tool anyway.)

## Persistence (Flutter extension, not in web)
- Web is memory-only by design. Flutter `offlineVault` mode must persist the snapshot after every mutation (create/rename/duplicate/delete/import/clear/log/add-sig/delete-sig/toggle-drive/toggle-pin) via `OfflineVaultService.saveWorkspace(snapshot)` — no-op when no passphrase is stored (matches `saveWorkspace` semantics).
- Ephemeral mode: never persists.
