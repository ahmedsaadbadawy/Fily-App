// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'word_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WordComment {

 String get id; String get author; String get timestamp; String get text; bool get resolved;
/// Create a copy of WordComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordCommentCopyWith<WordComment> get copyWith => _$WordCommentCopyWithImpl<WordComment>(this as WordComment, _$identity);

  /// Serializes this WordComment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WordComment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WordComment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.resolved, _this.resolved) || other.resolved == _this.resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WordComment;
  return Object.hash(runtimeType,_this.id,_this.author,_this.timestamp,_this.text,_this.resolved);
}

@override
String toString() {
  final _this = this as WordComment;
  return 'WordComment(id: ${_this.id}, author: ${_this.author}, timestamp: ${_this.timestamp}, text: ${_this.text}, resolved: ${_this.resolved})';
}


}

/// @nodoc
abstract mixin class $WordCommentCopyWith<$Res>  {
  factory $WordCommentCopyWith(WordComment value, $Res Function(WordComment) _then) = _$WordCommentCopyWithImpl;
@useResult
$Res call({
 String id, String author, String timestamp, String text, bool resolved
});




}
/// @nodoc
class _$WordCommentCopyWithImpl<$Res>
    implements $WordCommentCopyWith<$Res> {
  _$WordCommentCopyWithImpl(this._self, this._then);

  final WordComment _self;
  final $Res Function(WordComment) _then;

/// Create a copy of WordComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? timestamp = null,Object? text = null,Object? resolved = null,}) {
  return _then(WordComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WordComment].
extension WordCommentPatterns on WordComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WordComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WordComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WordComment value)  $default,){
final _that = this;
switch (_that) {
case _WordComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WordComment value)?  $default,){
final _that = this;
switch (_that) {
case _WordComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String author,  String timestamp,  String text,  bool resolved)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WordComment() when $default != null:
return $default(_that.id,_that.author,_that.timestamp,_that.text,_that.resolved);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String author,  String timestamp,  String text,  bool resolved)  $default,) {final _that = this;
switch (_that) {
case _WordComment():
return $default(_that.id,_that.author,_that.timestamp,_that.text,_that.resolved);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String author,  String timestamp,  String text,  bool resolved)?  $default,) {final _that = this;
switch (_that) {
case _WordComment() when $default != null:
return $default(_that.id,_that.author,_that.timestamp,_that.text,_that.resolved);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WordComment implements WordComment {
  const _WordComment({required this.id, required this.author, required this.timestamp, required this.text, required this.resolved});
  factory _WordComment.fromJson(Map<String, dynamic> json) => _$WordCommentFromJson(json);

@override final  String id;
@override final  String author;
@override final  String timestamp;
@override final  String text;
@override final  bool resolved;

/// Create a copy of WordComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordCommentCopyWith<_WordComment> get copyWith => __$WordCommentCopyWithImpl<_WordComment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordCommentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WordComment&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.text, text) || other.text == text)&&(identical(other.resolved, resolved) || other.resolved == resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,author,timestamp,text,resolved);
}

@override
String toString() {
    return 'WordComment(id: $id, author: $author, timestamp: $timestamp, text: $text, resolved: $resolved)';
}


}

/// @nodoc
abstract mixin class _$WordCommentCopyWith<$Res> implements $WordCommentCopyWith<$Res> {
  factory _$WordCommentCopyWith(_WordComment value, $Res Function(_WordComment) _then) = __$WordCommentCopyWithImpl;
@override @useResult
$Res call({
 String id, String author, String timestamp, String text, bool resolved
});




}
/// @nodoc
class __$WordCommentCopyWithImpl<$Res>
    implements _$WordCommentCopyWith<$Res> {
  __$WordCommentCopyWithImpl(this._self, this._then);

  final _WordComment _self;
  final $Res Function(_WordComment) _then;

/// Create a copy of WordComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? author = null,Object? timestamp = null,Object? text = null,Object? resolved = null,}) {
  return _then(_WordComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$WordSection {

 String get id; String get heading; String get body;
/// Create a copy of WordSection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordSectionCopyWith<WordSection> get copyWith => _$WordSectionCopyWithImpl<WordSection>(this as WordSection, _$identity);

  /// Serializes this WordSection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WordSection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WordSection&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.heading, _this.heading) || other.heading == _this.heading)&&(identical(other.body, _this.body) || other.body == _this.body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WordSection;
  return Object.hash(runtimeType,_this.id,_this.heading,_this.body);
}

@override
String toString() {
  final _this = this as WordSection;
  return 'WordSection(id: ${_this.id}, heading: ${_this.heading}, body: ${_this.body})';
}


}

/// @nodoc
abstract mixin class $WordSectionCopyWith<$Res>  {
  factory $WordSectionCopyWith(WordSection value, $Res Function(WordSection) _then) = _$WordSectionCopyWithImpl;
@useResult
$Res call({
 String id, String heading, String body
});




}
/// @nodoc
class _$WordSectionCopyWithImpl<$Res>
    implements $WordSectionCopyWith<$Res> {
  _$WordSectionCopyWithImpl(this._self, this._then);

  final WordSection _self;
  final $Res Function(WordSection) _then;

/// Create a copy of WordSection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? heading = null,Object? body = null,}) {
  return _then(WordSection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WordSection].
extension WordSectionPatterns on WordSection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WordSection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WordSection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WordSection value)  $default,){
final _that = this;
switch (_that) {
case _WordSection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WordSection value)?  $default,){
final _that = this;
switch (_that) {
case _WordSection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String heading,  String body)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WordSection() when $default != null:
return $default(_that.id,_that.heading,_that.body);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String heading,  String body)  $default,) {final _that = this;
switch (_that) {
case _WordSection():
return $default(_that.id,_that.heading,_that.body);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String heading,  String body)?  $default,) {final _that = this;
switch (_that) {
case _WordSection() when $default != null:
return $default(_that.id,_that.heading,_that.body);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WordSection implements WordSection {
  const _WordSection({required this.id, required this.heading, required this.body});
  factory _WordSection.fromJson(Map<String, dynamic> json) => _$WordSectionFromJson(json);

@override final  String id;
@override final  String heading;
@override final  String body;

/// Create a copy of WordSection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordSectionCopyWith<_WordSection> get copyWith => __$WordSectionCopyWithImpl<_WordSection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordSectionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WordSection&&(identical(other.id, id) || other.id == id)&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.body, body) || other.body == body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,heading,body);
}

@override
String toString() {
    return 'WordSection(id: $id, heading: $heading, body: $body)';
}


}

/// @nodoc
abstract mixin class _$WordSectionCopyWith<$Res> implements $WordSectionCopyWith<$Res> {
  factory _$WordSectionCopyWith(_WordSection value, $Res Function(_WordSection) _then) = __$WordSectionCopyWithImpl;
@override @useResult
$Res call({
 String id, String heading, String body
});




}
/// @nodoc
class __$WordSectionCopyWithImpl<$Res>
    implements _$WordSectionCopyWith<$Res> {
  __$WordSectionCopyWithImpl(this._self, this._then);

  final _WordSection _self;
  final $Res Function(_WordSection) _then;

/// Create a copy of WordSection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? heading = null,Object? body = null,}) {
  return _then(_WordSection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$WordImageAttachment {

 String get id; String get sectionId; String get dataUrl; String? get caption; double? get widthPct;
/// Create a copy of WordImageAttachment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordImageAttachmentCopyWith<WordImageAttachment> get copyWith => _$WordImageAttachmentCopyWithImpl<WordImageAttachment>(this as WordImageAttachment, _$identity);

  /// Serializes this WordImageAttachment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WordImageAttachment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WordImageAttachment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sectionId, _this.sectionId) || other.sectionId == _this.sectionId)&&(identical(other.dataUrl, _this.dataUrl) || other.dataUrl == _this.dataUrl)&&(identical(other.caption, _this.caption) || other.caption == _this.caption)&&(identical(other.widthPct, _this.widthPct) || other.widthPct == _this.widthPct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WordImageAttachment;
  return Object.hash(runtimeType,_this.id,_this.sectionId,_this.dataUrl,_this.caption,_this.widthPct);
}

@override
String toString() {
  final _this = this as WordImageAttachment;
  return 'WordImageAttachment(id: ${_this.id}, sectionId: ${_this.sectionId}, dataUrl: ${_this.dataUrl}, caption: ${_this.caption}, widthPct: ${_this.widthPct})';
}


}

/// @nodoc
abstract mixin class $WordImageAttachmentCopyWith<$Res>  {
  factory $WordImageAttachmentCopyWith(WordImageAttachment value, $Res Function(WordImageAttachment) _then) = _$WordImageAttachmentCopyWithImpl;
@useResult
$Res call({
 String id, String sectionId, String dataUrl, String? caption, double? widthPct
});




}
/// @nodoc
class _$WordImageAttachmentCopyWithImpl<$Res>
    implements $WordImageAttachmentCopyWith<$Res> {
  _$WordImageAttachmentCopyWithImpl(this._self, this._then);

  final WordImageAttachment _self;
  final $Res Function(WordImageAttachment) _then;

/// Create a copy of WordImageAttachment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sectionId = null,Object? dataUrl = null,Object? caption = freezed,Object? widthPct = freezed,}) {
  return _then(WordImageAttachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,dataUrl: null == dataUrl ? _self.dataUrl : dataUrl // ignore: cast_nullable_to_non_nullable
as String,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,widthPct: freezed == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [WordImageAttachment].
extension WordImageAttachmentPatterns on WordImageAttachment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WordImageAttachment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WordImageAttachment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WordImageAttachment value)  $default,){
final _that = this;
switch (_that) {
case _WordImageAttachment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WordImageAttachment value)?  $default,){
final _that = this;
switch (_that) {
case _WordImageAttachment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sectionId,  String dataUrl,  String? caption,  double? widthPct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WordImageAttachment() when $default != null:
return $default(_that.id,_that.sectionId,_that.dataUrl,_that.caption,_that.widthPct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sectionId,  String dataUrl,  String? caption,  double? widthPct)  $default,) {final _that = this;
switch (_that) {
case _WordImageAttachment():
return $default(_that.id,_that.sectionId,_that.dataUrl,_that.caption,_that.widthPct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sectionId,  String dataUrl,  String? caption,  double? widthPct)?  $default,) {final _that = this;
switch (_that) {
case _WordImageAttachment() when $default != null:
return $default(_that.id,_that.sectionId,_that.dataUrl,_that.caption,_that.widthPct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WordImageAttachment implements WordImageAttachment {
  const _WordImageAttachment({required this.id, required this.sectionId, required this.dataUrl, this.caption, this.widthPct});
  factory _WordImageAttachment.fromJson(Map<String, dynamic> json) => _$WordImageAttachmentFromJson(json);

@override final  String id;
@override final  String sectionId;
@override final  String dataUrl;
@override final  String? caption;
@override final  double? widthPct;

/// Create a copy of WordImageAttachment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordImageAttachmentCopyWith<_WordImageAttachment> get copyWith => __$WordImageAttachmentCopyWithImpl<_WordImageAttachment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordImageAttachmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WordImageAttachment&&(identical(other.id, id) || other.id == id)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.dataUrl, dataUrl) || other.dataUrl == dataUrl)&&(identical(other.caption, caption) || other.caption == caption)&&(identical(other.widthPct, widthPct) || other.widthPct == widthPct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,sectionId,dataUrl,caption,widthPct);
}

@override
String toString() {
    return 'WordImageAttachment(id: $id, sectionId: $sectionId, dataUrl: $dataUrl, caption: $caption, widthPct: $widthPct)';
}


}

/// @nodoc
abstract mixin class _$WordImageAttachmentCopyWith<$Res> implements $WordImageAttachmentCopyWith<$Res> {
  factory _$WordImageAttachmentCopyWith(_WordImageAttachment value, $Res Function(_WordImageAttachment) _then) = __$WordImageAttachmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String sectionId, String dataUrl, String? caption, double? widthPct
});




}
/// @nodoc
class __$WordImageAttachmentCopyWithImpl<$Res>
    implements _$WordImageAttachmentCopyWith<$Res> {
  __$WordImageAttachmentCopyWithImpl(this._self, this._then);

  final _WordImageAttachment _self;
  final $Res Function(_WordImageAttachment) _then;

/// Create a copy of WordImageAttachment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sectionId = null,Object? dataUrl = null,Object? caption = freezed,Object? widthPct = freezed,}) {
  return _then(_WordImageAttachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,dataUrl: null == dataUrl ? _self.dataUrl : dataUrl // ignore: cast_nullable_to_non_nullable
as String,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,widthPct: freezed == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$WordData {

 String get title; String get subtitle; String? get footerText; WordSourceFormat? get sourceFormat; WordFontSize? get fontSize; WordFontFamily? get fontFamily; WordTextAlign? get textAlign; List<WordSection> get sections; List<WordImageAttachment>? get images; List<WordComment> get comments; int? get wordCount;
/// Create a copy of WordData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordDataCopyWith<WordData> get copyWith => _$WordDataCopyWithImpl<WordData>(this as WordData, _$identity);

  /// Serializes this WordData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WordData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WordData&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.footerText, _this.footerText) || other.footerText == _this.footerText)&&(identical(other.sourceFormat, _this.sourceFormat) || other.sourceFormat == _this.sourceFormat)&&(identical(other.fontSize, _this.fontSize) || other.fontSize == _this.fontSize)&&(identical(other.fontFamily, _this.fontFamily) || other.fontFamily == _this.fontFamily)&&(identical(other.textAlign, _this.textAlign) || other.textAlign == _this.textAlign)&&const DeepCollectionEquality().equals(other.sections, _this.sections)&&const DeepCollectionEquality().equals(other.images, _this.images)&&const DeepCollectionEquality().equals(other.comments, _this.comments)&&(identical(other.wordCount, _this.wordCount) || other.wordCount == _this.wordCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WordData;
  return Object.hash(runtimeType,_this.title,_this.subtitle,_this.footerText,_this.sourceFormat,_this.fontSize,_this.fontFamily,_this.textAlign,const DeepCollectionEquality().hash(_this.sections),const DeepCollectionEquality().hash(_this.images),const DeepCollectionEquality().hash(_this.comments),_this.wordCount);
}

@override
String toString() {
  final _this = this as WordData;
  return 'WordData(title: ${_this.title}, subtitle: ${_this.subtitle}, footerText: ${_this.footerText}, sourceFormat: ${_this.sourceFormat}, fontSize: ${_this.fontSize}, fontFamily: ${_this.fontFamily}, textAlign: ${_this.textAlign}, sections: ${_this.sections}, images: ${_this.images}, comments: ${_this.comments}, wordCount: ${_this.wordCount})';
}


}

/// @nodoc
abstract mixin class $WordDataCopyWith<$Res>  {
  factory $WordDataCopyWith(WordData value, $Res Function(WordData) _then) = _$WordDataCopyWithImpl;
@useResult
$Res call({
 String title, String subtitle, String? footerText, WordSourceFormat? sourceFormat, WordFontSize? fontSize, WordFontFamily? fontFamily, WordTextAlign? textAlign, List<WordSection> sections, List<WordImageAttachment>? images, List<WordComment> comments, int? wordCount
});




}
/// @nodoc
class _$WordDataCopyWithImpl<$Res>
    implements $WordDataCopyWith<$Res> {
  _$WordDataCopyWithImpl(this._self, this._then);

  final WordData _self;
  final $Res Function(WordData) _then;

/// Create a copy of WordData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? subtitle = null,Object? footerText = freezed,Object? sourceFormat = freezed,Object? fontSize = freezed,Object? fontFamily = freezed,Object? textAlign = freezed,Object? sections = null,Object? images = freezed,Object? comments = null,Object? wordCount = freezed,}) {
  return _then(WordData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,footerText: freezed == footerText ? _self.footerText : footerText // ignore: cast_nullable_to_non_nullable
as String?,sourceFormat: freezed == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as WordSourceFormat?,fontSize: freezed == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as WordFontSize?,fontFamily: freezed == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as WordFontFamily?,textAlign: freezed == textAlign ? _self.textAlign : textAlign // ignore: cast_nullable_to_non_nullable
as WordTextAlign?,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<WordSection>,images: freezed == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<WordImageAttachment>?,comments: null == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as List<WordComment>,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WordData].
extension WordDataPatterns on WordData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WordData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WordData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WordData value)  $default,){
final _that = this;
switch (_that) {
case _WordData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WordData value)?  $default,){
final _that = this;
switch (_that) {
case _WordData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String subtitle,  String? footerText,  WordSourceFormat? sourceFormat,  WordFontSize? fontSize,  WordFontFamily? fontFamily,  WordTextAlign? textAlign,  List<WordSection> sections,  List<WordImageAttachment>? images,  List<WordComment> comments,  int? wordCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WordData() when $default != null:
return $default(_that.title,_that.subtitle,_that.footerText,_that.sourceFormat,_that.fontSize,_that.fontFamily,_that.textAlign,_that.sections,_that.images,_that.comments,_that.wordCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String subtitle,  String? footerText,  WordSourceFormat? sourceFormat,  WordFontSize? fontSize,  WordFontFamily? fontFamily,  WordTextAlign? textAlign,  List<WordSection> sections,  List<WordImageAttachment>? images,  List<WordComment> comments,  int? wordCount)  $default,) {final _that = this;
switch (_that) {
case _WordData():
return $default(_that.title,_that.subtitle,_that.footerText,_that.sourceFormat,_that.fontSize,_that.fontFamily,_that.textAlign,_that.sections,_that.images,_that.comments,_that.wordCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String subtitle,  String? footerText,  WordSourceFormat? sourceFormat,  WordFontSize? fontSize,  WordFontFamily? fontFamily,  WordTextAlign? textAlign,  List<WordSection> sections,  List<WordImageAttachment>? images,  List<WordComment> comments,  int? wordCount)?  $default,) {final _that = this;
switch (_that) {
case _WordData() when $default != null:
return $default(_that.title,_that.subtitle,_that.footerText,_that.sourceFormat,_that.fontSize,_that.fontFamily,_that.textAlign,_that.sections,_that.images,_that.comments,_that.wordCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WordData implements WordData {
  const _WordData({required this.title, required this.subtitle, this.footerText, this.sourceFormat, this.fontSize, this.fontFamily, this.textAlign,  List<WordSection> sections = const [],  List<WordImageAttachment>? images,  List<WordComment> comments = const [], this.wordCount}): _sections = sections,_images = images,_comments = comments;
  factory _WordData.fromJson(Map<String, dynamic> json) => _$WordDataFromJson(json);

@override final  String title;
@override final  String subtitle;
@override final  String? footerText;
@override final  WordSourceFormat? sourceFormat;
@override final  WordFontSize? fontSize;
@override final  WordFontFamily? fontFamily;
@override final  WordTextAlign? textAlign;
 final  List<WordSection> _sections;
@override@JsonKey() List<WordSection> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}

 final  List<WordImageAttachment>? _images;
@override List<WordImageAttachment>? get images {
  final value = _images;
  if (value == null) return null;
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<WordComment> _comments;
@override@JsonKey() List<WordComment> get comments {
  if (_comments is EqualUnmodifiableListView) return _comments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_comments);
}

@override final  int? wordCount;

/// Create a copy of WordData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordDataCopyWith<_WordData> get copyWith => __$WordDataCopyWithImpl<_WordData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WordData&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.footerText, footerText) || other.footerText == footerText)&&(identical(other.sourceFormat, sourceFormat) || other.sourceFormat == sourceFormat)&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.textAlign, textAlign) || other.textAlign == textAlign)&&const DeepCollectionEquality().equals(other.sections, _sections)&&const DeepCollectionEquality().equals(other.images, _images)&&const DeepCollectionEquality().equals(other.comments, _comments)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,subtitle,footerText,sourceFormat,fontSize,fontFamily,textAlign,const DeepCollectionEquality().hash(_sections),const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_comments),wordCount);
}

@override
String toString() {
    return 'WordData(title: $title, subtitle: $subtitle, footerText: $footerText, sourceFormat: $sourceFormat, fontSize: $fontSize, fontFamily: $fontFamily, textAlign: $textAlign, sections: $sections, images: $images, comments: $comments, wordCount: $wordCount)';
}


}

/// @nodoc
abstract mixin class _$WordDataCopyWith<$Res> implements $WordDataCopyWith<$Res> {
  factory _$WordDataCopyWith(_WordData value, $Res Function(_WordData) _then) = __$WordDataCopyWithImpl;
@override @useResult
$Res call({
 String title, String subtitle, String? footerText, WordSourceFormat? sourceFormat, WordFontSize? fontSize, WordFontFamily? fontFamily, WordTextAlign? textAlign, List<WordSection> sections, List<WordImageAttachment>? images, List<WordComment> comments, int? wordCount
});




}
/// @nodoc
class __$WordDataCopyWithImpl<$Res>
    implements _$WordDataCopyWith<$Res> {
  __$WordDataCopyWithImpl(this._self, this._then);

  final _WordData _self;
  final $Res Function(_WordData) _then;

/// Create a copy of WordData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? subtitle = null,Object? footerText = freezed,Object? sourceFormat = freezed,Object? fontSize = freezed,Object? fontFamily = freezed,Object? textAlign = freezed,Object? sections = null,Object? images = freezed,Object? comments = null,Object? wordCount = freezed,}) {
  return _then(_WordData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,footerText: freezed == footerText ? _self.footerText : footerText // ignore: cast_nullable_to_non_nullable
as String?,sourceFormat: freezed == sourceFormat ? _self.sourceFormat : sourceFormat // ignore: cast_nullable_to_non_nullable
as WordSourceFormat?,fontSize: freezed == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as WordFontSize?,fontFamily: freezed == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as WordFontFamily?,textAlign: freezed == textAlign ? _self.textAlign : textAlign // ignore: cast_nullable_to_non_nullable
as WordTextAlign?,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<WordSection>,images: freezed == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<WordImageAttachment>?,comments: null == comments ? _self._comments : comments // ignore: cast_nullable_to_non_nullable
as List<WordComment>,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
