import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/drive_source.dart';
import '../models/fily_document.dart';
import '../models/workspace_models.dart';
import '../templates/initial_documents.dart';
import 'idle_privacy_guard.dart';
import 'offline_vault_service.dart';

/// In-memory workspace state (the web's `useState` slices), hydrated from
/// the vault on launch and persisted back on mutation.
///
/// Ephemeral mode: the same maps are kept but never written to disk, and
/// [clear] (via [IdlePrivacyGuard]) wipes them.
///
/// Document mutations rebuild the freezed immutables — freezed's structural
/// equality keeps observers/`shouldNotify` consistent.
///
/// The web mutation semantics (activity strings, prepend order, editedLabel
/// stamps) are ported 1:1 — see `docs/contracts/workspace-mutations.md`.
final class WorkspaceStore extends ValueNotifier<WorkspaceSnapshot> {
  WorkspaceStore(super.value, {this._vault});

  /// When provided (offline vault mode), every mutation re-encrypts the
  /// snapshot to disk. Without a vault (ephemeral) mutations stay in memory.
  final OfflineVaultService? _vault;

  List<FilyDocument> get documents =>
      List.unmodifiable(value.documents)
          .map((m) => FilyDocument.fromJson(m))
          .toList();

  List<SavedSignature> get signatures => List.unmodifiable(value.signatures)
      .map((m) => SavedSignature.fromJson(m))
      .toList();

  List<SessionActivityEntry> get activity => List.unmodifiable(value.activity)
      .map((m) => SessionActivityEntry.fromJson(m))
      .toList();

  List<ConnectedDrive> get drives => List.unmodifiable(value.drives)
      .map((m) => ConnectedDrive.fromJson(m))
      .toList();

  bool get isEmpty => value.documents.isEmpty && value.signatures.isEmpty;

  // --- Persistence -----------------------------------------------------------

  /// Re-encrypts the current snapshot into the vault (no-op without a
  /// stored passphrase — matches `OfflineVaultService.saveWorkspace`).
  void _persist() => unawaited(
        _vault?.saveWorkspace(value).catchError((Object e) => debugPrint(
              'Workspace persist failed: $e',
            )),
      );

  // --- Session activity ------------------------------------------------------

  /// Ephemeral wipe (web `handleClearSessionMemory`): documents and
  /// signatures are emptied and a single `clear` entry replaces the log.
  /// Drives survive the wipe (web keeps its drives state; the "Load Sample
  /// Workspace" tool re-seeds them either way).
  void clear({WipeReason reason = WipeReason.manual}) {
    final timestamp =
        _twoDigitTime(DateTime.now(), withSeconds: false);
    value = WorkspaceSnapshot(
      documents: const [],
      signatures: const [],
      activity: [_clearEntry(reason, timestamp)],
      drives: value.drives,
    );
    _persist();
  }

  /// Logs an activity entry (web `logActivity`: cap 50, newest first).
  /// Returns the new snapshot.
  WorkspaceSnapshot log({
    required SessionAction action,
    required String detail,
  }) {
    final now = DateTime.now();
    final entry = SessionActivityEntry(
      id: 'log-${now.millisecondsSinceEpoch}-${_random4(now)}',
      timestamp: _twoDigitTime(now, withSeconds: true),
      action: action,
      detail: detail,
    );
    final raw = <Map<String, dynamic>>[
      entry.toJson(),
      ...value.activity,
    ];
    final capped = raw.length > 50 ? raw.sublist(0, 50) : raw;
    value = WorkspaceSnapshot(
      documents: value.documents,
      signatures: value.signatures,
      activity: capped,
      drives: value.drives,
    );
    _persist();
    return value;
  }

  void commit(WorkspaceSnapshot next) {
    value = next;
    _persist();
  }

  // --- Document mutations (web App.tsx, see contracts) ------------------------

  /// Web `handleTogglePin` — flips `pinned`; no activity log.
  void togglePin(String docId) {
    final docs = documents
        .map((d) => d.id == docId ? d.copyWith(pinned: !d.pinned) : d)
        .toList();
    value = WorkspaceSnapshot(
      documents: docs.map((d) => d.toJson()).toList(),
      signatures: value.signatures,
      activity: value.activity,
      drives: value.drives,
    );
    _persist();
  }

  /// Web `handleRenameDocument` — no-op on blank name; stamps
  /// `editedLabel: 'Renamed just now'`. No activity log.
  /// Returns true when the rename was applied.
  bool rename(String docId, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return false;
    final docs = documents
        .map(
          (d) => d.id == docId
              ? d.copyWith(name: trimmed, editedLabel: 'Renamed just now')
              : d,
        )
        .toList();
    value = WorkspaceSnapshot(
      documents: docs.map((d) => d.toJson()).toList(),
      signatures: value.signatures,
      activity: value.activity,
      drives: value.drives,
    );
    _persist();
    return true;
  }

  /// Web `handleDuplicateDocument` — deep copy with `_copy` before the last
  /// extension, prepended, logged. Returns the copy (or null when the
  /// source doc no longer exists).
  FilyDocument? duplicate(String docId) {
    final target = documents.where((d) => d.id == docId).firstOrNull;
    if (target == null) return null;
    final clone = FilyDocument.fromJson(target.toJson());
    final copy = clone.copyWith(
      id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
      name: _copyName(target.name),
      editedLabel: 'Duplicated just now',
    );
    final docs = [copy, ...documents];
    value = WorkspaceSnapshot(
      documents: docs.map((d) => d.toJson()).toList(),
      signatures: value.signatures,
      activity: value.activity,
      drives: value.drives,
    );
    log(action: SessionAction.create, detail: 'Duplicated ${target.name}');
    return copy;
  }

  /// Web `handleDeleteDocument` — removes the doc; logs only when the doc
  /// existed. Returns the removed doc (or null).
  FilyDocument? delete(String docId) {
    final target = documents.where((d) => d.id == docId).firstOrNull;
    if (target == null) return null;
    final docs = documents.where((d) => d.id != docId).toList();
    value = WorkspaceSnapshot(
      documents: docs.map((d) => d.toJson()).toList(),
      signatures: value.signatures,
      activity: value.activity,
      drives: value.drives,
    );
    log(action: SessionAction.clear, detail: 'Removed ${target.name} from memory');
    return target;
  }

  /// Replaces an existing document in place (used by PDF/Word/Excel/PPT
  /// editors when persisting mutations). No-op when `doc.id` is missing.
  void updateDocument(FilyDocument doc) {
    final exists = documents.any((d) => d.id == doc.id);
    if (!exists) return;
    final docs = documents.map((d) => d.id == doc.id ? doc : d).toList();
    value = WorkspaceSnapshot(
      documents: docs.map((d) => d.toJson()).toList(),
      signatures: value.signatures,
      activity: value.activity,
      drives: value.drives,
    );
    _persist();
  }

  /// Web `handleCreateDocument` — prepends and logs
  /// `Added {name} ({FORMAT})`.
  void createDocument(FilyDocument doc) {
    final docs = [doc, ...documents];
    value = WorkspaceSnapshot(
      documents: docs.map((d) => d.toJson()).toList(),
      signatures: value.signatures,
      activity: value.activity,
      drives: value.drives,
    );
    log(
      action: SessionAction.create,
      detail: 'Added ${doc.name} (${doc.format.name.toUpperCase()})',
    );
  }

  // --- Signature mutations -----------------------------------------------------

  /// Web `handleAddSignature` — prepends; no activity log.
  void addSignature(SavedSignature sig) {
    final sigs = [sig, ...signatures];
    value = WorkspaceSnapshot(
      documents: value.documents,
      signatures: sigs.map((s) => s.toJson()).toList(),
      activity: value.activity,
      drives: value.drives,
    );
    _persist();
  }

  /// Web `handleDeleteSignature` — no activity log.
  void deleteSignature(String sigId) {
    final sigs = signatures.where((s) => s.id != sigId).toList();
    value = WorkspaceSnapshot(
      documents: value.documents,
      signatures: sigs.map((s) => s.toJson()).toList(),
      activity: value.activity,
      drives: value.drives,
    );
    _persist();
  }

  // --- Drive / workspace mutations ---------------------------------------------

  /// Web `handleToggleDrive` — flips `connected` and swaps the English
  /// status text (`'Session ready'` / `'Paused'`; AR at render time).
  void toggleDrive(DriveSource driveId) {
    final ds = drives
        .map(
          (d) => d.id == driveId
              ? d.copyWith(
                  connected: !d.connected,
                  statusText: !d.connected ? 'Session ready' : 'Paused',
                )
              : d,
        )
        .toList();
    value = WorkspaceSnapshot(
      documents: value.documents,
      signatures: value.signatures,
      activity: value.activity,
      drives: ds.map((d) => d.toJson()).toList(),
    );
    _persist();
  }

  /// Web `handleResetDemoWorkspace` — re-seeds INITIAL_* (drives included),
  /// keeps the activity log, logs the load.
  void resetDemoWorkspace() {
    value = WorkspaceSnapshot(
      documents:
          InitialDocuments.documents.map((d) => d.toJson()).toList(),
      signatures:
          InitialDocuments.signatures.map((s) => s.toJson()).toList(),
      activity: value.activity,
      drives: InitialDocuments.drives.map((d) => d.toJson()).toList(),
    );
    log(
      action: SessionAction.open,
      detail: 'Loaded sample workspace into session memory',
    );
  }

  /// Web `handleImportWorkspace` — replaces documents and signatures
  /// (activity and drives survive), logs the restore. Returns the document
  /// count that landed.
  int importWorkspace({
    required List<FilyDocument> documents,
    required List<SavedSignature> signatures,
  }) {
    value = WorkspaceSnapshot(
      documents: documents.map((d) => d.toJson()).toList(),
      signatures: signatures.map((s) => s.toJson()).toList(),
      activity: value.activity,
      drives: value.drives,
    );
    log(
      action: SessionAction.open,
      detail: 'Decrypted ${documents.length} documents into memory',
    );
    return documents.length;
  }

  // --- Helpers -------------------------------------------------------------------

  /// Web `target.name.replace(/(\.[^.]+)$/, '_copy\$1')` — inserts `_copy`
  /// before the final dotted extension when one exists.
  static String _copyName(String name) {
    final m = RegExp(r'(\.[^.]+)$').firstMatch(name);
    if (m == null) return '${name}_copy';
    return '${name.substring(0, m.start)}_copy${m.group(1)}';
  }

  static Map<String, dynamic> _clearEntry(
    WipeReason reason,
    String timestamp,
  ) {
    return SessionActivityEntry(
      id: 'log-${DateTime.now().millisecondsSinceEpoch}',
      timestamp: timestamp,
      action: SessionAction.clear,
      detail: reason == WipeReason.idle
          ? 'Session automatically cleared from memory after inactivity'
          : 'All open documents and signatures cleared from memory',
    ).toJson();
  }

  /// Web `toLocaleTimeString`-style: `HH:mm` / `HH:mm:ss`, 24-hour.
  static String _twoDigitTime(DateTime t, {required bool withSeconds}) {
    String two(int v) => v < 10 ? '0$v' : '$v';
    final base =
        '${two(t.hour)}:${two(t.minute)}';
    return withSeconds ? '$base:${two(t.second)}' : base;
  }

  static String _random4(DateTime t) {
    // Cheap salt mirroring web `Math.random().toString(36).slice(2, 6)`.
    const alphabet = '0123456789abcdefghijklmnopqrstuvwxyz';
    final buf = StringBuffer();
    var n = t.microsecond % 46656; // 36^3
    while (buf.length < 4) {
      buf.write(alphabet[n % 36]);
      n = n == 0 ? t.millisecondsSinceEpoch % 46656 : n ~/ 36;
    }
    return buf.toString();
  }
}
