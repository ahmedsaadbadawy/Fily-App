// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workspace_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SessionActivityEntry {

 String get id; String get timestamp; SessionAction get action; String get detail;
/// Create a copy of SessionActivityEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionActivityEntryCopyWith<SessionActivityEntry> get copyWith => _$SessionActivityEntryCopyWithImpl<SessionActivityEntry>(this as SessionActivityEntry, _$identity);

  /// Serializes this SessionActivityEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SessionActivityEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionActivityEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.detail, _this.detail) || other.detail == _this.detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SessionActivityEntry;
  return Object.hash(runtimeType,_this.id,_this.timestamp,_this.action,_this.detail);
}

@override
String toString() {
  final _this = this as SessionActivityEntry;
  return 'SessionActivityEntry(id: ${_this.id}, timestamp: ${_this.timestamp}, action: ${_this.action}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $SessionActivityEntryCopyWith<$Res>  {
  factory $SessionActivityEntryCopyWith(SessionActivityEntry value, $Res Function(SessionActivityEntry) _then) = _$SessionActivityEntryCopyWithImpl;
@useResult
$Res call({
 String id, String timestamp, SessionAction action, String detail
});




}
/// @nodoc
class _$SessionActivityEntryCopyWithImpl<$Res>
    implements $SessionActivityEntryCopyWith<$Res> {
  _$SessionActivityEntryCopyWithImpl(this._self, this._then);

  final SessionActivityEntry _self;
  final $Res Function(SessionActivityEntry) _then;

/// Create a copy of SessionActivityEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? timestamp = null,Object? action = null,Object? detail = null,}) {
  return _then(SessionActivityEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as SessionAction,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionActivityEntry].
extension SessionActivityEntryPatterns on SessionActivityEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionActivityEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionActivityEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionActivityEntry value)  $default,){
final _that = this;
switch (_that) {
case _SessionActivityEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionActivityEntry value)?  $default,){
final _that = this;
switch (_that) {
case _SessionActivityEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String timestamp,  SessionAction action,  String detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionActivityEntry() when $default != null:
return $default(_that.id,_that.timestamp,_that.action,_that.detail);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String timestamp,  SessionAction action,  String detail)  $default,) {final _that = this;
switch (_that) {
case _SessionActivityEntry():
return $default(_that.id,_that.timestamp,_that.action,_that.detail);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String timestamp,  SessionAction action,  String detail)?  $default,) {final _that = this;
switch (_that) {
case _SessionActivityEntry() when $default != null:
return $default(_that.id,_that.timestamp,_that.action,_that.detail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SessionActivityEntry implements SessionActivityEntry {
  const _SessionActivityEntry({required this.id, required this.timestamp, required this.action, required this.detail});
  factory _SessionActivityEntry.fromJson(Map<String, dynamic> json) => _$SessionActivityEntryFromJson(json);

@override final  String id;
@override final  String timestamp;
@override final  SessionAction action;
@override final  String detail;

/// Create a copy of SessionActivityEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionActivityEntryCopyWith<_SessionActivityEntry> get copyWith => __$SessionActivityEntryCopyWithImpl<_SessionActivityEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionActivityEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionActivityEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.action, action) || other.action == action)&&(identical(other.detail, detail) || other.detail == detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,timestamp,action,detail);
}

@override
String toString() {
    return 'SessionActivityEntry(id: $id, timestamp: $timestamp, action: $action, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$SessionActivityEntryCopyWith<$Res> implements $SessionActivityEntryCopyWith<$Res> {
  factory _$SessionActivityEntryCopyWith(_SessionActivityEntry value, $Res Function(_SessionActivityEntry) _then) = __$SessionActivityEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String timestamp, SessionAction action, String detail
});




}
/// @nodoc
class __$SessionActivityEntryCopyWithImpl<$Res>
    implements _$SessionActivityEntryCopyWith<$Res> {
  __$SessionActivityEntryCopyWithImpl(this._self, this._then);

  final _SessionActivityEntry _self;
  final $Res Function(_SessionActivityEntry) _then;

/// Create a copy of SessionActivityEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? timestamp = null,Object? action = null,Object? detail = null,}) {
  return _then(_SessionActivityEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as SessionAction,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SavedSignature {

 String get id; String get name; String get createdAt; SignatureStyle get style; String? get dataUrl; String? get typedText; String? get color;
/// Create a copy of SavedSignature
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedSignatureCopyWith<SavedSignature> get copyWith => _$SavedSignatureCopyWithImpl<SavedSignature>(this as SavedSignature, _$identity);

  /// Serializes this SavedSignature to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedSignature;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedSignature&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.dataUrl, _this.dataUrl) || other.dataUrl == _this.dataUrl)&&(identical(other.typedText, _this.typedText) || other.typedText == _this.typedText)&&(identical(other.color, _this.color) || other.color == _this.color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedSignature;
  return Object.hash(runtimeType,_this.id,_this.name,_this.createdAt,_this.style,_this.dataUrl,_this.typedText,_this.color);
}

@override
String toString() {
  final _this = this as SavedSignature;
  return 'SavedSignature(id: ${_this.id}, name: ${_this.name}, createdAt: ${_this.createdAt}, style: ${_this.style}, dataUrl: ${_this.dataUrl}, typedText: ${_this.typedText}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $SavedSignatureCopyWith<$Res>  {
  factory $SavedSignatureCopyWith(SavedSignature value, $Res Function(SavedSignature) _then) = _$SavedSignatureCopyWithImpl;
@useResult
$Res call({
 String id, String name, String createdAt, SignatureStyle style, String? dataUrl, String? typedText, String? color
});




}
/// @nodoc
class _$SavedSignatureCopyWithImpl<$Res>
    implements $SavedSignatureCopyWith<$Res> {
  _$SavedSignatureCopyWithImpl(this._self, this._then);

  final SavedSignature _self;
  final $Res Function(SavedSignature) _then;

/// Create a copy of SavedSignature
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? style = null,Object? dataUrl = freezed,Object? typedText = freezed,Object? color = freezed,}) {
  return _then(SavedSignature(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,style: null == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as SignatureStyle,dataUrl: freezed == dataUrl ? _self.dataUrl : dataUrl // ignore: cast_nullable_to_non_nullable
as String?,typedText: freezed == typedText ? _self.typedText : typedText // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedSignature].
extension SavedSignaturePatterns on SavedSignature {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedSignature value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedSignature() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedSignature value)  $default,){
final _that = this;
switch (_that) {
case _SavedSignature():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedSignature value)?  $default,){
final _that = this;
switch (_that) {
case _SavedSignature() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String createdAt,  SignatureStyle style,  String? dataUrl,  String? typedText,  String? color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedSignature() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.style,_that.dataUrl,_that.typedText,_that.color);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String createdAt,  SignatureStyle style,  String? dataUrl,  String? typedText,  String? color)  $default,) {final _that = this;
switch (_that) {
case _SavedSignature():
return $default(_that.id,_that.name,_that.createdAt,_that.style,_that.dataUrl,_that.typedText,_that.color);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String createdAt,  SignatureStyle style,  String? dataUrl,  String? typedText,  String? color)?  $default,) {final _that = this;
switch (_that) {
case _SavedSignature() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.style,_that.dataUrl,_that.typedText,_that.color);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SavedSignature implements SavedSignature {
  const _SavedSignature({required this.id, required this.name, required this.createdAt, required this.style, this.dataUrl, this.typedText, this.color});
  factory _SavedSignature.fromJson(Map<String, dynamic> json) => _$SavedSignatureFromJson(json);

@override final  String id;
@override final  String name;
@override final  String createdAt;
@override final  SignatureStyle style;
@override final  String? dataUrl;
@override final  String? typedText;
@override final  String? color;

/// Create a copy of SavedSignature
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedSignatureCopyWith<_SavedSignature> get copyWith => __$SavedSignatureCopyWithImpl<_SavedSignature>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedSignatureToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedSignature&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.style, style) || other.style == style)&&(identical(other.dataUrl, dataUrl) || other.dataUrl == dataUrl)&&(identical(other.typedText, typedText) || other.typedText == typedText)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,createdAt,style,dataUrl,typedText,color);
}

@override
String toString() {
    return 'SavedSignature(id: $id, name: $name, createdAt: $createdAt, style: $style, dataUrl: $dataUrl, typedText: $typedText, color: $color)';
}


}

/// @nodoc
abstract mixin class _$SavedSignatureCopyWith<$Res> implements $SavedSignatureCopyWith<$Res> {
  factory _$SavedSignatureCopyWith(_SavedSignature value, $Res Function(_SavedSignature) _then) = __$SavedSignatureCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String createdAt, SignatureStyle style, String? dataUrl, String? typedText, String? color
});




}
/// @nodoc
class __$SavedSignatureCopyWithImpl<$Res>
    implements _$SavedSignatureCopyWith<$Res> {
  __$SavedSignatureCopyWithImpl(this._self, this._then);

  final _SavedSignature _self;
  final $Res Function(_SavedSignature) _then;

/// Create a copy of SavedSignature
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? createdAt = null,Object? style = null,Object? dataUrl = freezed,Object? typedText = freezed,Object? color = freezed,}) {
  return _then(_SavedSignature(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,style: null == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as SignatureStyle,dataUrl: freezed == dataUrl ? _self.dataUrl : dataUrl // ignore: cast_nullable_to_non_nullable
as String?,typedText: freezed == typedText ? _self.typedText : typedText // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FilyUser {

 String get name; String get email; bool get isGuest; bool get rememberDevice; bool get faceIdEnabled;
/// Create a copy of FilyUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilyUserCopyWith<FilyUser> get copyWith => _$FilyUserCopyWithImpl<FilyUser>(this as FilyUser, _$identity);

  /// Serializes this FilyUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FilyUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilyUser&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.isGuest, _this.isGuest) || other.isGuest == _this.isGuest)&&(identical(other.rememberDevice, _this.rememberDevice) || other.rememberDevice == _this.rememberDevice)&&(identical(other.faceIdEnabled, _this.faceIdEnabled) || other.faceIdEnabled == _this.faceIdEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FilyUser;
  return Object.hash(runtimeType,_this.name,_this.email,_this.isGuest,_this.rememberDevice,_this.faceIdEnabled);
}

@override
String toString() {
  final _this = this as FilyUser;
  return 'FilyUser(name: ${_this.name}, email: ${_this.email}, isGuest: ${_this.isGuest}, rememberDevice: ${_this.rememberDevice}, faceIdEnabled: ${_this.faceIdEnabled})';
}


}

/// @nodoc
abstract mixin class $FilyUserCopyWith<$Res>  {
  factory $FilyUserCopyWith(FilyUser value, $Res Function(FilyUser) _then) = _$FilyUserCopyWithImpl;
@useResult
$Res call({
 String name, String email, bool isGuest, bool rememberDevice, bool faceIdEnabled
});




}
/// @nodoc
class _$FilyUserCopyWithImpl<$Res>
    implements $FilyUserCopyWith<$Res> {
  _$FilyUserCopyWithImpl(this._self, this._then);

  final FilyUser _self;
  final $Res Function(FilyUser) _then;

/// Create a copy of FilyUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? email = null,Object? isGuest = null,Object? rememberDevice = null,Object? faceIdEnabled = null,}) {
  return _then(FilyUser(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,isGuest: null == isGuest ? _self.isGuest : isGuest // ignore: cast_nullable_to_non_nullable
as bool,rememberDevice: null == rememberDevice ? _self.rememberDevice : rememberDevice // ignore: cast_nullable_to_non_nullable
as bool,faceIdEnabled: null == faceIdEnabled ? _self.faceIdEnabled : faceIdEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FilyUser].
extension FilyUserPatterns on FilyUser {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FilyUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FilyUser() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FilyUser value)  $default,){
final _that = this;
switch (_that) {
case _FilyUser():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FilyUser value)?  $default,){
final _that = this;
switch (_that) {
case _FilyUser() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String email,  bool isGuest,  bool rememberDevice,  bool faceIdEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FilyUser() when $default != null:
return $default(_that.name,_that.email,_that.isGuest,_that.rememberDevice,_that.faceIdEnabled);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String email,  bool isGuest,  bool rememberDevice,  bool faceIdEnabled)  $default,) {final _that = this;
switch (_that) {
case _FilyUser():
return $default(_that.name,_that.email,_that.isGuest,_that.rememberDevice,_that.faceIdEnabled);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String email,  bool isGuest,  bool rememberDevice,  bool faceIdEnabled)?  $default,) {final _that = this;
switch (_that) {
case _FilyUser() when $default != null:
return $default(_that.name,_that.email,_that.isGuest,_that.rememberDevice,_that.faceIdEnabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FilyUser implements FilyUser {
  const _FilyUser({required this.name, required this.email, this.isGuest = true, this.rememberDevice = false, this.faceIdEnabled = false});
  factory _FilyUser.fromJson(Map<String, dynamic> json) => _$FilyUserFromJson(json);

@override final  String name;
@override final  String email;
@override@JsonKey() final  bool isGuest;
@override@JsonKey() final  bool rememberDevice;
@override@JsonKey() final  bool faceIdEnabled;

/// Create a copy of FilyUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilyUserCopyWith<_FilyUser> get copyWith => __$FilyUserCopyWithImpl<_FilyUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FilyUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilyUser&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.isGuest, isGuest) || other.isGuest == isGuest)&&(identical(other.rememberDevice, rememberDevice) || other.rememberDevice == rememberDevice)&&(identical(other.faceIdEnabled, faceIdEnabled) || other.faceIdEnabled == faceIdEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,email,isGuest,rememberDevice,faceIdEnabled);
}

@override
String toString() {
    return 'FilyUser(name: $name, email: $email, isGuest: $isGuest, rememberDevice: $rememberDevice, faceIdEnabled: $faceIdEnabled)';
}


}

/// @nodoc
abstract mixin class _$FilyUserCopyWith<$Res> implements $FilyUserCopyWith<$Res> {
  factory _$FilyUserCopyWith(_FilyUser value, $Res Function(_FilyUser) _then) = __$FilyUserCopyWithImpl;
@override @useResult
$Res call({
 String name, String email, bool isGuest, bool rememberDevice, bool faceIdEnabled
});




}
/// @nodoc
class __$FilyUserCopyWithImpl<$Res>
    implements _$FilyUserCopyWith<$Res> {
  __$FilyUserCopyWithImpl(this._self, this._then);

  final _FilyUser _self;
  final $Res Function(_FilyUser) _then;

/// Create a copy of FilyUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? email = null,Object? isGuest = null,Object? rememberDevice = null,Object? faceIdEnabled = null,}) {
  return _then(_FilyUser(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,isGuest: null == isGuest ? _self.isGuest : isGuest // ignore: cast_nullable_to_non_nullable
as bool,rememberDevice: null == rememberDevice ? _self.rememberDevice : rememberDevice // ignore: cast_nullable_to_non_nullable
as bool,faceIdEnabled: null == faceIdEnabled ? _self.faceIdEnabled : faceIdEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ConnectedDrive {

 DriveSource get id; String get name; String get statusText; bool get connected;
/// Create a copy of ConnectedDrive
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectedDriveCopyWith<ConnectedDrive> get copyWith => _$ConnectedDriveCopyWithImpl<ConnectedDrive>(this as ConnectedDrive, _$identity);

  /// Serializes this ConnectedDrive to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConnectedDrive;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectedDrive&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.statusText, _this.statusText) || other.statusText == _this.statusText)&&(identical(other.connected, _this.connected) || other.connected == _this.connected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConnectedDrive;
  return Object.hash(runtimeType,_this.id,_this.name,_this.statusText,_this.connected);
}

@override
String toString() {
  final _this = this as ConnectedDrive;
  return 'ConnectedDrive(id: ${_this.id}, name: ${_this.name}, statusText: ${_this.statusText}, connected: ${_this.connected})';
}


}

/// @nodoc
abstract mixin class $ConnectedDriveCopyWith<$Res>  {
  factory $ConnectedDriveCopyWith(ConnectedDrive value, $Res Function(ConnectedDrive) _then) = _$ConnectedDriveCopyWithImpl;
@useResult
$Res call({
 DriveSource id, String name, String statusText, bool connected
});




}
/// @nodoc
class _$ConnectedDriveCopyWithImpl<$Res>
    implements $ConnectedDriveCopyWith<$Res> {
  _$ConnectedDriveCopyWithImpl(this._self, this._then);

  final ConnectedDrive _self;
  final $Res Function(ConnectedDrive) _then;

/// Create a copy of ConnectedDrive
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? statusText = null,Object? connected = null,}) {
  return _then(ConnectedDrive(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as DriveSource,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,statusText: null == statusText ? _self.statusText : statusText // ignore: cast_nullable_to_non_nullable
as String,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ConnectedDrive].
extension ConnectedDrivePatterns on ConnectedDrive {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConnectedDrive value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConnectedDrive() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConnectedDrive value)  $default,){
final _that = this;
switch (_that) {
case _ConnectedDrive():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConnectedDrive value)?  $default,){
final _that = this;
switch (_that) {
case _ConnectedDrive() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DriveSource id,  String name,  String statusText,  bool connected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConnectedDrive() when $default != null:
return $default(_that.id,_that.name,_that.statusText,_that.connected);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DriveSource id,  String name,  String statusText,  bool connected)  $default,) {final _that = this;
switch (_that) {
case _ConnectedDrive():
return $default(_that.id,_that.name,_that.statusText,_that.connected);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DriveSource id,  String name,  String statusText,  bool connected)?  $default,) {final _that = this;
switch (_that) {
case _ConnectedDrive() when $default != null:
return $default(_that.id,_that.name,_that.statusText,_that.connected);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConnectedDrive implements ConnectedDrive {
  const _ConnectedDrive({required this.id, required this.name, required this.statusText, this.connected = false});
  factory _ConnectedDrive.fromJson(Map<String, dynamic> json) => _$ConnectedDriveFromJson(json);

@override final  DriveSource id;
@override final  String name;
@override final  String statusText;
@override@JsonKey() final  bool connected;

/// Create a copy of ConnectedDrive
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectedDriveCopyWith<_ConnectedDrive> get copyWith => __$ConnectedDriveCopyWithImpl<_ConnectedDrive>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConnectedDriveToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectedDrive&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.statusText, statusText) || other.statusText == statusText)&&(identical(other.connected, connected) || other.connected == connected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,statusText,connected);
}

@override
String toString() {
    return 'ConnectedDrive(id: $id, name: $name, statusText: $statusText, connected: $connected)';
}


}

/// @nodoc
abstract mixin class _$ConnectedDriveCopyWith<$Res> implements $ConnectedDriveCopyWith<$Res> {
  factory _$ConnectedDriveCopyWith(_ConnectedDrive value, $Res Function(_ConnectedDrive) _then) = __$ConnectedDriveCopyWithImpl;
@override @useResult
$Res call({
 DriveSource id, String name, String statusText, bool connected
});




}
/// @nodoc
class __$ConnectedDriveCopyWithImpl<$Res>
    implements _$ConnectedDriveCopyWith<$Res> {
  __$ConnectedDriveCopyWithImpl(this._self, this._then);

  final _ConnectedDrive _self;
  final $Res Function(_ConnectedDrive) _then;

/// Create a copy of ConnectedDrive
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? statusText = null,Object? connected = null,}) {
  return _then(_ConnectedDrive(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as DriveSource,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,statusText: null == statusText ? _self.statusText : statusText // ignore: cast_nullable_to_non_nullable
as String,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
