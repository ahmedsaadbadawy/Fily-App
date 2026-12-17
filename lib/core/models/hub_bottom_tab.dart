import 'package:json_annotation/json_annotation.dart';

/// Hub bottom bar tabs (web `HubBottomTab`).
enum HubBottomTab {
  documents,

  @JsonValue('quick-edit')
  quickEdit,

  signatures,
  tools;
}
