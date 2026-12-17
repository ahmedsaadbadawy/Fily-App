import 'package:freezed_annotation/freezed_annotation.dart';

import 'drive_source.dart';

part 'workspace_models.freezed.dart';
part 'workspace_models.g.dart';

/// Web `SessionActivityEntry.action`.
enum SessionAction {
  open,
  scan,
  redact,
  export,
  clear,
  create;
}

/// Web `SavedSignature.style`.
enum SignatureStyle {
  drawn,
  typed;
}

/// Web `SessionActivityEntry`.
@freezed
abstract class SessionActivityEntry with _$SessionActivityEntry {
  const factory SessionActivityEntry({
    required String id,
    required String timestamp,
    required SessionAction action,
    required String detail,
  }) = _SessionActivityEntry;

  factory SessionActivityEntry.fromJson(Map<String, dynamic> json) =>
      _$SessionActivityEntryFromJson(json);
}

/// Web `SavedSignature`.
@freezed
abstract class SavedSignature with _$SavedSignature {
  const factory SavedSignature({
    required String id,
    required String name,
    required String createdAt,
    required SignatureStyle style,
    String? dataUrl,
    String? typedText,
    String? color,
  }) = _SavedSignature;

  factory SavedSignature.fromJson(Map<String, dynamic> json) =>
      _$SavedSignatureFromJson(json);
}

/// Web `FilyUser`.
@freezed
abstract class FilyUser with _$FilyUser {
  const factory FilyUser({
    required String name,
    required String email,
    @Default(true) bool isGuest,
    @Default(false) bool rememberDevice,
    @Default(false) bool faceIdEnabled,
  }) = _FilyUser;

  factory FilyUser.fromJson(Map<String, dynamic> json) =>
      _$FilyUserFromJson(json);
}

/// Web `ConnectedDrive`.
@freezed
abstract class ConnectedDrive with _$ConnectedDrive {
  const factory ConnectedDrive({
    required DriveSource id,
    required String name,
    required String statusText,
    @Default(false) bool connected,
  }) = _ConnectedDrive;

  factory ConnectedDrive.fromJson(Map<String, dynamic> json) =>
      _$ConnectedDriveFromJson(json);
}
