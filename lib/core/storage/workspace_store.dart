import 'package:flutter/foundation.dart';

import '../models/fily_document.dart';
import '../models/workspace_models.dart';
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
final class WorkspaceStore extends ValueNotifier<WorkspaceSnapshot> {
  WorkspaceStore(super.value);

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

  /// Ephemeral wipe (web `handleClearSessionMemory`): every list is emptied
  /// and a single `clear` entry is logged (idle vs manual reasons).
  void clear({WipeReason reason = WipeReason.manual}) {
    final timestamp =
        _twoDigitTime(DateTime.now(), withSeconds: false);
    value = WorkspaceSnapshot(
      documents: const [],
      signatures: const [],
      activity: [_clearEntry(reason, timestamp)],
      drives: const [],
    );
  }

  /// Logs + persists an activity entry (web `logActivity`: cap 50, newest
  /// first). Returns the new snapshot.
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
    return value;
  }

  void commit(WorkspaceSnapshot next) => value = next;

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
