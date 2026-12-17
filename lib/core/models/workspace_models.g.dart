// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SessionActivityEntry _$SessionActivityEntryFromJson(
  Map<String, dynamic> json,
) => _SessionActivityEntry(
  id: json['id'] as String,
  timestamp: json['timestamp'] as String,
  action: $enumDecode(_$SessionActionEnumMap, json['action']),
  detail: json['detail'] as String,
);

Map<String, dynamic> _$SessionActivityEntryToJson(
  _SessionActivityEntry instance,
) => <String, dynamic>{
  'id': instance.id,
  'timestamp': instance.timestamp,
  'action': _$SessionActionEnumMap[instance.action]!,
  'detail': instance.detail,
};

const _$SessionActionEnumMap = {
  SessionAction.open: 'open',
  SessionAction.scan: 'scan',
  SessionAction.redact: 'redact',
  SessionAction.export: 'export',
  SessionAction.clear: 'clear',
  SessionAction.create: 'create',
};

_SavedSignature _$SavedSignatureFromJson(Map<String, dynamic> json) =>
    _SavedSignature(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: json['createdAt'] as String,
      style: $enumDecode(_$SignatureStyleEnumMap, json['style']),
      dataUrl: json['dataUrl'] as String?,
      typedText: json['typedText'] as String?,
      color: json['color'] as String?,
    );

Map<String, dynamic> _$SavedSignatureToJson(_SavedSignature instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'createdAt': instance.createdAt,
      'style': _$SignatureStyleEnumMap[instance.style]!,
      'dataUrl': instance.dataUrl,
      'typedText': instance.typedText,
      'color': instance.color,
    };

const _$SignatureStyleEnumMap = {
  SignatureStyle.drawn: 'drawn',
  SignatureStyle.typed: 'typed',
};

_FilyUser _$FilyUserFromJson(Map<String, dynamic> json) => _FilyUser(
  name: json['name'] as String,
  email: json['email'] as String,
  isGuest: json['isGuest'] as bool? ?? true,
  rememberDevice: json['rememberDevice'] as bool? ?? false,
  faceIdEnabled: json['faceIdEnabled'] as bool? ?? false,
);

Map<String, dynamic> _$FilyUserToJson(_FilyUser instance) => <String, dynamic>{
  'name': instance.name,
  'email': instance.email,
  'isGuest': instance.isGuest,
  'rememberDevice': instance.rememberDevice,
  'faceIdEnabled': instance.faceIdEnabled,
};

_ConnectedDrive _$ConnectedDriveFromJson(Map<String, dynamic> json) =>
    _ConnectedDrive(
      id: $enumDecode(_$DriveSourceEnumMap, json['id']),
      name: json['name'] as String,
      statusText: json['statusText'] as String,
      connected: json['connected'] as bool? ?? false,
    );

Map<String, dynamic> _$ConnectedDriveToJson(_ConnectedDrive instance) =>
    <String, dynamic>{
      'id': _$DriveSourceEnumMap[instance.id]!,
      'name': instance.name,
      'statusText': instance.statusText,
      'connected': instance.connected,
    };

const _$DriveSourceEnumMap = {
  DriveSource.local: 'local',
  DriveSource.googleDrive: 'google_drive',
  DriveSource.onedrive: 'onedrive',
};
