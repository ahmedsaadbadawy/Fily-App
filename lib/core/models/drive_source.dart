import 'package:json_annotation/json_annotation.dart';

/// Where a document lives (web `DriveSource`).
/// Mobile has no real cloud — `google_drive` / `onedrive` are display
/// metadata carried over from the seed data & filters.
enum DriveSource {
  local,

  @JsonValue('google_drive')
  googleDrive,

  onedrive;
}
