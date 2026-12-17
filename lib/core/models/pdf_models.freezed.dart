// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pdf_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PdfPoint {

 double get x; double get y;
/// Create a copy of PdfPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfPointCopyWith<PdfPoint> get copyWith => _$PdfPointCopyWithImpl<PdfPoint>(this as PdfPoint, _$identity);

  /// Serializes this PdfPoint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfPoint&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfPoint;
  return Object.hash(runtimeType,_this.x,_this.y);
}

@override
String toString() {
  final _this = this as PdfPoint;
  return 'PdfPoint(x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $PdfPointCopyWith<$Res>  {
  factory $PdfPointCopyWith(PdfPoint value, $Res Function(PdfPoint) _then) = _$PdfPointCopyWithImpl;
@useResult
$Res call({
 double x, double y
});




}
/// @nodoc
class _$PdfPointCopyWithImpl<$Res>
    implements $PdfPointCopyWith<$Res> {
  _$PdfPointCopyWithImpl(this._self, this._then);

  final PdfPoint _self;
  final $Res Function(PdfPoint) _then;

/// Create a copy of PdfPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? x = null,Object? y = null,}) {
  return _then(PdfPoint(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfPoint].
extension PdfPointPatterns on PdfPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfPoint value)  $default,){
final _that = this;
switch (_that) {
case _PdfPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfPoint value)?  $default,){
final _that = this;
switch (_that) {
case _PdfPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double x,  double y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfPoint() when $default != null:
return $default(_that.x,_that.y);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double x,  double y)  $default,) {final _that = this;
switch (_that) {
case _PdfPoint():
return $default(_that.x,_that.y);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double x,  double y)?  $default,) {final _that = this;
switch (_that) {
case _PdfPoint() when $default != null:
return $default(_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfPoint implements PdfPoint {
  const _PdfPoint({required this.x, required this.y});
  factory _PdfPoint.fromJson(Map<String, dynamic> json) => _$PdfPointFromJson(json);

@override final  double x;
@override final  double y;

/// Create a copy of PdfPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfPointCopyWith<_PdfPoint> get copyWith => __$PdfPointCopyWithImpl<_PdfPoint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfPointToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfPoint&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,x,y);
}

@override
String toString() {
    return 'PdfPoint(x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$PdfPointCopyWith<$Res> implements $PdfPointCopyWith<$Res> {
  factory _$PdfPointCopyWith(_PdfPoint value, $Res Function(_PdfPoint) _then) = __$PdfPointCopyWithImpl;
@override @useResult
$Res call({
 double x, double y
});




}
/// @nodoc
class __$PdfPointCopyWithImpl<$Res>
    implements _$PdfPointCopyWith<$Res> {
  __$PdfPointCopyWithImpl(this._self, this._then);

  final _PdfPoint _self;
  final $Res Function(_PdfPoint) _then;

/// Create a copy of PdfPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? x = null,Object? y = null,}) {
  return _then(_PdfPoint(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PdfAnnotationNote {

 String get id; int get page; String get author; String get timestamp; String get text; NoteColor get color;
/// Create a copy of PdfAnnotationNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfAnnotationNoteCopyWith<PdfAnnotationNote> get copyWith => _$PdfAnnotationNoteCopyWithImpl<PdfAnnotationNote>(this as PdfAnnotationNote, _$identity);

  /// Serializes this PdfAnnotationNote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfAnnotationNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfAnnotationNote&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.color, _this.color) || other.color == _this.color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfAnnotationNote;
  return Object.hash(runtimeType,_this.id,_this.page,_this.author,_this.timestamp,_this.text,_this.color);
}

@override
String toString() {
  final _this = this as PdfAnnotationNote;
  return 'PdfAnnotationNote(id: ${_this.id}, page: ${_this.page}, author: ${_this.author}, timestamp: ${_this.timestamp}, text: ${_this.text}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $PdfAnnotationNoteCopyWith<$Res>  {
  factory $PdfAnnotationNoteCopyWith(PdfAnnotationNote value, $Res Function(PdfAnnotationNote) _then) = _$PdfAnnotationNoteCopyWithImpl;
@useResult
$Res call({
 String id, int page, String author, String timestamp, String text, NoteColor color
});




}
/// @nodoc
class _$PdfAnnotationNoteCopyWithImpl<$Res>
    implements $PdfAnnotationNoteCopyWith<$Res> {
  _$PdfAnnotationNoteCopyWithImpl(this._self, this._then);

  final PdfAnnotationNote _self;
  final $Res Function(PdfAnnotationNote) _then;

/// Create a copy of PdfAnnotationNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? page = null,Object? author = null,Object? timestamp = null,Object? text = null,Object? color = null,}) {
  return _then(PdfAnnotationNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as NoteColor,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfAnnotationNote].
extension PdfAnnotationNotePatterns on PdfAnnotationNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfAnnotationNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfAnnotationNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfAnnotationNote value)  $default,){
final _that = this;
switch (_that) {
case _PdfAnnotationNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfAnnotationNote value)?  $default,){
final _that = this;
switch (_that) {
case _PdfAnnotationNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int page,  String author,  String timestamp,  String text,  NoteColor color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfAnnotationNote() when $default != null:
return $default(_that.id,_that.page,_that.author,_that.timestamp,_that.text,_that.color);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int page,  String author,  String timestamp,  String text,  NoteColor color)  $default,) {final _that = this;
switch (_that) {
case _PdfAnnotationNote():
return $default(_that.id,_that.page,_that.author,_that.timestamp,_that.text,_that.color);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int page,  String author,  String timestamp,  String text,  NoteColor color)?  $default,) {final _that = this;
switch (_that) {
case _PdfAnnotationNote() when $default != null:
return $default(_that.id,_that.page,_that.author,_that.timestamp,_that.text,_that.color);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfAnnotationNote implements PdfAnnotationNote {
  const _PdfAnnotationNote({required this.id, required this.page, required this.author, required this.timestamp, required this.text, required this.color});
  factory _PdfAnnotationNote.fromJson(Map<String, dynamic> json) => _$PdfAnnotationNoteFromJson(json);

@override final  String id;
@override final  int page;
@override final  String author;
@override final  String timestamp;
@override final  String text;
@override final  NoteColor color;

/// Create a copy of PdfAnnotationNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfAnnotationNoteCopyWith<_PdfAnnotationNote> get copyWith => __$PdfAnnotationNoteCopyWithImpl<_PdfAnnotationNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfAnnotationNoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfAnnotationNote&&(identical(other.id, id) || other.id == id)&&(identical(other.page, page) || other.page == page)&&(identical(other.author, author) || other.author == author)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.text, text) || other.text == text)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,page,author,timestamp,text,color);
}

@override
String toString() {
    return 'PdfAnnotationNote(id: $id, page: $page, author: $author, timestamp: $timestamp, text: $text, color: $color)';
}


}

/// @nodoc
abstract mixin class _$PdfAnnotationNoteCopyWith<$Res> implements $PdfAnnotationNoteCopyWith<$Res> {
  factory _$PdfAnnotationNoteCopyWith(_PdfAnnotationNote value, $Res Function(_PdfAnnotationNote) _then) = __$PdfAnnotationNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, int page, String author, String timestamp, String text, NoteColor color
});




}
/// @nodoc
class __$PdfAnnotationNoteCopyWithImpl<$Res>
    implements _$PdfAnnotationNoteCopyWith<$Res> {
  __$PdfAnnotationNoteCopyWithImpl(this._self, this._then);

  final _PdfAnnotationNote _self;
  final $Res Function(_PdfAnnotationNote) _then;

/// Create a copy of PdfAnnotationNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? page = null,Object? author = null,Object? timestamp = null,Object? text = null,Object? color = null,}) {
  return _then(_PdfAnnotationNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as NoteColor,
  ));
}


}


/// @nodoc
mixin _$PdfStroke {

 String get id; int get page; String get color; double get strokeWidth; List<PdfPoint> get points;
/// Create a copy of PdfStroke
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfStrokeCopyWith<PdfStroke> get copyWith => _$PdfStrokeCopyWithImpl<PdfStroke>(this as PdfStroke, _$identity);

  /// Serializes this PdfStroke to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfStroke;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfStroke&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.strokeWidth, _this.strokeWidth) || other.strokeWidth == _this.strokeWidth)&&const DeepCollectionEquality().equals(other.points, _this.points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfStroke;
  return Object.hash(runtimeType,_this.id,_this.page,_this.color,_this.strokeWidth,const DeepCollectionEquality().hash(_this.points));
}

@override
String toString() {
  final _this = this as PdfStroke;
  return 'PdfStroke(id: ${_this.id}, page: ${_this.page}, color: ${_this.color}, strokeWidth: ${_this.strokeWidth}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $PdfStrokeCopyWith<$Res>  {
  factory $PdfStrokeCopyWith(PdfStroke value, $Res Function(PdfStroke) _then) = _$PdfStrokeCopyWithImpl;
@useResult
$Res call({
 String id, int page, String color, double strokeWidth, List<PdfPoint> points
});




}
/// @nodoc
class _$PdfStrokeCopyWithImpl<$Res>
    implements $PdfStrokeCopyWith<$Res> {
  _$PdfStrokeCopyWithImpl(this._self, this._then);

  final PdfStroke _self;
  final $Res Function(PdfStroke) _then;

/// Create a copy of PdfStroke
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? page = null,Object? color = null,Object? strokeWidth = null,Object? points = null,}) {
  return _then(PdfStroke(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,strokeWidth: null == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<PdfPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfStroke].
extension PdfStrokePatterns on PdfStroke {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfStroke value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfStroke() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfStroke value)  $default,){
final _that = this;
switch (_that) {
case _PdfStroke():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfStroke value)?  $default,){
final _that = this;
switch (_that) {
case _PdfStroke() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int page,  String color,  double strokeWidth,  List<PdfPoint> points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfStroke() when $default != null:
return $default(_that.id,_that.page,_that.color,_that.strokeWidth,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int page,  String color,  double strokeWidth,  List<PdfPoint> points)  $default,) {final _that = this;
switch (_that) {
case _PdfStroke():
return $default(_that.id,_that.page,_that.color,_that.strokeWidth,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int page,  String color,  double strokeWidth,  List<PdfPoint> points)?  $default,) {final _that = this;
switch (_that) {
case _PdfStroke() when $default != null:
return $default(_that.id,_that.page,_that.color,_that.strokeWidth,_that.points);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfStroke implements PdfStroke {
  const _PdfStroke({required this.id, required this.page, required this.color, required this.strokeWidth, required  List<PdfPoint> points}): _points = points;
  factory _PdfStroke.fromJson(Map<String, dynamic> json) => _$PdfStrokeFromJson(json);

@override final  String id;
@override final  int page;
@override final  String color;
@override final  double strokeWidth;
 final  List<PdfPoint> _points;
@override List<PdfPoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}


/// Create a copy of PdfStroke
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfStrokeCopyWith<_PdfStroke> get copyWith => __$PdfStrokeCopyWithImpl<_PdfStroke>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfStrokeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfStroke&&(identical(other.id, id) || other.id == id)&&(identical(other.page, page) || other.page == page)&&(identical(other.color, color) || other.color == color)&&(identical(other.strokeWidth, strokeWidth) || other.strokeWidth == strokeWidth)&&const DeepCollectionEquality().equals(other.points, _points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,page,color,strokeWidth,const DeepCollectionEquality().hash(_points));
}

@override
String toString() {
    return 'PdfStroke(id: $id, page: $page, color: $color, strokeWidth: $strokeWidth, points: $points)';
}


}

/// @nodoc
abstract mixin class _$PdfStrokeCopyWith<$Res> implements $PdfStrokeCopyWith<$Res> {
  factory _$PdfStrokeCopyWith(_PdfStroke value, $Res Function(_PdfStroke) _then) = __$PdfStrokeCopyWithImpl;
@override @useResult
$Res call({
 String id, int page, String color, double strokeWidth, List<PdfPoint> points
});




}
/// @nodoc
class __$PdfStrokeCopyWithImpl<$Res>
    implements _$PdfStrokeCopyWith<$Res> {
  __$PdfStrokeCopyWithImpl(this._self, this._then);

  final _PdfStroke _self;
  final $Res Function(_PdfStroke) _then;

/// Create a copy of PdfStroke
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? page = null,Object? color = null,Object? strokeWidth = null,Object? points = null,}) {
  return _then(_PdfStroke(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,strokeWidth: null == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<PdfPoint>,
  ));
}


}


/// @nodoc
mixin _$PdfTextBox {

 String get id; int get page; double get x; double get y; String get text; String get color; double? get scale; double? get widthPct; double? get rotationDeg;
/// Create a copy of PdfTextBox
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfTextBoxCopyWith<PdfTextBox> get copyWith => _$PdfTextBoxCopyWithImpl<PdfTextBox>(this as PdfTextBox, _$identity);

  /// Serializes this PdfTextBox to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfTextBox;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfTextBox&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.scale, _this.scale) || other.scale == _this.scale)&&(identical(other.widthPct, _this.widthPct) || other.widthPct == _this.widthPct)&&(identical(other.rotationDeg, _this.rotationDeg) || other.rotationDeg == _this.rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfTextBox;
  return Object.hash(runtimeType,_this.id,_this.page,_this.x,_this.y,_this.text,_this.color,_this.scale,_this.widthPct,_this.rotationDeg);
}

@override
String toString() {
  final _this = this as PdfTextBox;
  return 'PdfTextBox(id: ${_this.id}, page: ${_this.page}, x: ${_this.x}, y: ${_this.y}, text: ${_this.text}, color: ${_this.color}, scale: ${_this.scale}, widthPct: ${_this.widthPct}, rotationDeg: ${_this.rotationDeg})';
}


}

/// @nodoc
abstract mixin class $PdfTextBoxCopyWith<$Res>  {
  factory $PdfTextBoxCopyWith(PdfTextBox value, $Res Function(PdfTextBox) _then) = _$PdfTextBoxCopyWithImpl;
@useResult
$Res call({
 String id, int page, double x, double y, String text, String color, double? scale, double? widthPct, double? rotationDeg
});




}
/// @nodoc
class _$PdfTextBoxCopyWithImpl<$Res>
    implements $PdfTextBoxCopyWith<$Res> {
  _$PdfTextBoxCopyWithImpl(this._self, this._then);

  final PdfTextBox _self;
  final $Res Function(PdfTextBox) _then;

/// Create a copy of PdfTextBox
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? page = null,Object? x = null,Object? y = null,Object? text = null,Object? color = null,Object? scale = freezed,Object? widthPct = freezed,Object? rotationDeg = freezed,}) {
  return _then(PdfTextBox(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,widthPct: freezed == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfTextBox].
extension PdfTextBoxPatterns on PdfTextBox {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfTextBox value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfTextBox() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfTextBox value)  $default,){
final _that = this;
switch (_that) {
case _PdfTextBox():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfTextBox value)?  $default,){
final _that = this;
switch (_that) {
case _PdfTextBox() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int page,  double x,  double y,  String text,  String color,  double? scale,  double? widthPct,  double? rotationDeg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfTextBox() when $default != null:
return $default(_that.id,_that.page,_that.x,_that.y,_that.text,_that.color,_that.scale,_that.widthPct,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int page,  double x,  double y,  String text,  String color,  double? scale,  double? widthPct,  double? rotationDeg)  $default,) {final _that = this;
switch (_that) {
case _PdfTextBox():
return $default(_that.id,_that.page,_that.x,_that.y,_that.text,_that.color,_that.scale,_that.widthPct,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int page,  double x,  double y,  String text,  String color,  double? scale,  double? widthPct,  double? rotationDeg)?  $default,) {final _that = this;
switch (_that) {
case _PdfTextBox() when $default != null:
return $default(_that.id,_that.page,_that.x,_that.y,_that.text,_that.color,_that.scale,_that.widthPct,_that.rotationDeg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfTextBox implements PdfTextBox {
  const _PdfTextBox({required this.id, required this.page, required this.x, required this.y, required this.text, required this.color, this.scale, this.widthPct, this.rotationDeg});
  factory _PdfTextBox.fromJson(Map<String, dynamic> json) => _$PdfTextBoxFromJson(json);

@override final  String id;
@override final  int page;
@override final  double x;
@override final  double y;
@override final  String text;
@override final  String color;
@override final  double? scale;
@override final  double? widthPct;
@override final  double? rotationDeg;

/// Create a copy of PdfTextBox
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfTextBoxCopyWith<_PdfTextBox> get copyWith => __$PdfTextBoxCopyWithImpl<_PdfTextBox>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfTextBoxToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfTextBox&&(identical(other.id, id) || other.id == id)&&(identical(other.page, page) || other.page == page)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.text, text) || other.text == text)&&(identical(other.color, color) || other.color == color)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.widthPct, widthPct) || other.widthPct == widthPct)&&(identical(other.rotationDeg, rotationDeg) || other.rotationDeg == rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,page,x,y,text,color,scale,widthPct,rotationDeg);
}

@override
String toString() {
    return 'PdfTextBox(id: $id, page: $page, x: $x, y: $y, text: $text, color: $color, scale: $scale, widthPct: $widthPct, rotationDeg: $rotationDeg)';
}


}

/// @nodoc
abstract mixin class _$PdfTextBoxCopyWith<$Res> implements $PdfTextBoxCopyWith<$Res> {
  factory _$PdfTextBoxCopyWith(_PdfTextBox value, $Res Function(_PdfTextBox) _then) = __$PdfTextBoxCopyWithImpl;
@override @useResult
$Res call({
 String id, int page, double x, double y, String text, String color, double? scale, double? widthPct, double? rotationDeg
});




}
/// @nodoc
class __$PdfTextBoxCopyWithImpl<$Res>
    implements _$PdfTextBoxCopyWith<$Res> {
  __$PdfTextBoxCopyWithImpl(this._self, this._then);

  final _PdfTextBox _self;
  final $Res Function(_PdfTextBox) _then;

/// Create a copy of PdfTextBox
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? page = null,Object? x = null,Object? y = null,Object? text = null,Object? color = null,Object? scale = freezed,Object? widthPct = freezed,Object? rotationDeg = freezed,}) {
  return _then(_PdfTextBox(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,widthPct: freezed == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$PdfStamp {

 String get id; int get page; double get x; double get y; String get label; String? get color; double? get scale; double? get rotationDeg;
/// Create a copy of PdfStamp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfStampCopyWith<PdfStamp> get copyWith => _$PdfStampCopyWithImpl<PdfStamp>(this as PdfStamp, _$identity);

  /// Serializes this PdfStamp to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfStamp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfStamp&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.scale, _this.scale) || other.scale == _this.scale)&&(identical(other.rotationDeg, _this.rotationDeg) || other.rotationDeg == _this.rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfStamp;
  return Object.hash(runtimeType,_this.id,_this.page,_this.x,_this.y,_this.label,_this.color,_this.scale,_this.rotationDeg);
}

@override
String toString() {
  final _this = this as PdfStamp;
  return 'PdfStamp(id: ${_this.id}, page: ${_this.page}, x: ${_this.x}, y: ${_this.y}, label: ${_this.label}, color: ${_this.color}, scale: ${_this.scale}, rotationDeg: ${_this.rotationDeg})';
}


}

/// @nodoc
abstract mixin class $PdfStampCopyWith<$Res>  {
  factory $PdfStampCopyWith(PdfStamp value, $Res Function(PdfStamp) _then) = _$PdfStampCopyWithImpl;
@useResult
$Res call({
 String id, int page, double x, double y, String label, String? color, double? scale, double? rotationDeg
});




}
/// @nodoc
class _$PdfStampCopyWithImpl<$Res>
    implements $PdfStampCopyWith<$Res> {
  _$PdfStampCopyWithImpl(this._self, this._then);

  final PdfStamp _self;
  final $Res Function(PdfStamp) _then;

/// Create a copy of PdfStamp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? page = null,Object? x = null,Object? y = null,Object? label = null,Object? color = freezed,Object? scale = freezed,Object? rotationDeg = freezed,}) {
  return _then(PdfStamp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfStamp].
extension PdfStampPatterns on PdfStamp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfStamp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfStamp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfStamp value)  $default,){
final _that = this;
switch (_that) {
case _PdfStamp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfStamp value)?  $default,){
final _that = this;
switch (_that) {
case _PdfStamp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int page,  double x,  double y,  String label,  String? color,  double? scale,  double? rotationDeg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfStamp() when $default != null:
return $default(_that.id,_that.page,_that.x,_that.y,_that.label,_that.color,_that.scale,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int page,  double x,  double y,  String label,  String? color,  double? scale,  double? rotationDeg)  $default,) {final _that = this;
switch (_that) {
case _PdfStamp():
return $default(_that.id,_that.page,_that.x,_that.y,_that.label,_that.color,_that.scale,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int page,  double x,  double y,  String label,  String? color,  double? scale,  double? rotationDeg)?  $default,) {final _that = this;
switch (_that) {
case _PdfStamp() when $default != null:
return $default(_that.id,_that.page,_that.x,_that.y,_that.label,_that.color,_that.scale,_that.rotationDeg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfStamp implements PdfStamp {
  const _PdfStamp({required this.id, required this.page, required this.x, required this.y, required this.label, this.color, this.scale, this.rotationDeg});
  factory _PdfStamp.fromJson(Map<String, dynamic> json) => _$PdfStampFromJson(json);

@override final  String id;
@override final  int page;
@override final  double x;
@override final  double y;
@override final  String label;
@override final  String? color;
@override final  double? scale;
@override final  double? rotationDeg;

/// Create a copy of PdfStamp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfStampCopyWith<_PdfStamp> get copyWith => __$PdfStampCopyWithImpl<_PdfStamp>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfStampToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfStamp&&(identical(other.id, id) || other.id == id)&&(identical(other.page, page) || other.page == page)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.label, label) || other.label == label)&&(identical(other.color, color) || other.color == color)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.rotationDeg, rotationDeg) || other.rotationDeg == rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,page,x,y,label,color,scale,rotationDeg);
}

@override
String toString() {
    return 'PdfStamp(id: $id, page: $page, x: $x, y: $y, label: $label, color: $color, scale: $scale, rotationDeg: $rotationDeg)';
}


}

/// @nodoc
abstract mixin class _$PdfStampCopyWith<$Res> implements $PdfStampCopyWith<$Res> {
  factory _$PdfStampCopyWith(_PdfStamp value, $Res Function(_PdfStamp) _then) = __$PdfStampCopyWithImpl;
@override @useResult
$Res call({
 String id, int page, double x, double y, String label, String? color, double? scale, double? rotationDeg
});




}
/// @nodoc
class __$PdfStampCopyWithImpl<$Res>
    implements _$PdfStampCopyWith<$Res> {
  __$PdfStampCopyWithImpl(this._self, this._then);

  final _PdfStamp _self;
  final $Res Function(_PdfStamp) _then;

/// Create a copy of PdfStamp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? page = null,Object? x = null,Object? y = null,Object? label = null,Object? color = freezed,Object? scale = freezed,Object? rotationDeg = freezed,}) {
  return _then(_PdfStamp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$PdfShapeOverlay {

 String get id; int get page; PdfShapeKind get kind; double get x; double get y; double get widthPct; double get heightPct; String get color; String? get fillColor; double? get strokeWidth; double? get rotationDeg;
/// Create a copy of PdfShapeOverlay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfShapeOverlayCopyWith<PdfShapeOverlay> get copyWith => _$PdfShapeOverlayCopyWithImpl<PdfShapeOverlay>(this as PdfShapeOverlay, _$identity);

  /// Serializes this PdfShapeOverlay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfShapeOverlay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfShapeOverlay&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.widthPct, _this.widthPct) || other.widthPct == _this.widthPct)&&(identical(other.heightPct, _this.heightPct) || other.heightPct == _this.heightPct)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.fillColor, _this.fillColor) || other.fillColor == _this.fillColor)&&(identical(other.strokeWidth, _this.strokeWidth) || other.strokeWidth == _this.strokeWidth)&&(identical(other.rotationDeg, _this.rotationDeg) || other.rotationDeg == _this.rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfShapeOverlay;
  return Object.hash(runtimeType,_this.id,_this.page,_this.kind,_this.x,_this.y,_this.widthPct,_this.heightPct,_this.color,_this.fillColor,_this.strokeWidth,_this.rotationDeg);
}

@override
String toString() {
  final _this = this as PdfShapeOverlay;
  return 'PdfShapeOverlay(id: ${_this.id}, page: ${_this.page}, kind: ${_this.kind}, x: ${_this.x}, y: ${_this.y}, widthPct: ${_this.widthPct}, heightPct: ${_this.heightPct}, color: ${_this.color}, fillColor: ${_this.fillColor}, strokeWidth: ${_this.strokeWidth}, rotationDeg: ${_this.rotationDeg})';
}


}

/// @nodoc
abstract mixin class $PdfShapeOverlayCopyWith<$Res>  {
  factory $PdfShapeOverlayCopyWith(PdfShapeOverlay value, $Res Function(PdfShapeOverlay) _then) = _$PdfShapeOverlayCopyWithImpl;
@useResult
$Res call({
 String id, int page, PdfShapeKind kind, double x, double y, double widthPct, double heightPct, String color, String? fillColor, double? strokeWidth, double? rotationDeg
});




}
/// @nodoc
class _$PdfShapeOverlayCopyWithImpl<$Res>
    implements $PdfShapeOverlayCopyWith<$Res> {
  _$PdfShapeOverlayCopyWithImpl(this._self, this._then);

  final PdfShapeOverlay _self;
  final $Res Function(PdfShapeOverlay) _then;

/// Create a copy of PdfShapeOverlay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? page = null,Object? kind = null,Object? x = null,Object? y = null,Object? widthPct = null,Object? heightPct = null,Object? color = null,Object? fillColor = freezed,Object? strokeWidth = freezed,Object? rotationDeg = freezed,}) {
  return _then(PdfShapeOverlay(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PdfShapeKind,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,widthPct: null == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double,heightPct: null == heightPct ? _self.heightPct : heightPct // ignore: cast_nullable_to_non_nullable
as double,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,fillColor: freezed == fillColor ? _self.fillColor : fillColor // ignore: cast_nullable_to_non_nullable
as String?,strokeWidth: freezed == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfShapeOverlay].
extension PdfShapeOverlayPatterns on PdfShapeOverlay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfShapeOverlay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfShapeOverlay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfShapeOverlay value)  $default,){
final _that = this;
switch (_that) {
case _PdfShapeOverlay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfShapeOverlay value)?  $default,){
final _that = this;
switch (_that) {
case _PdfShapeOverlay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int page,  PdfShapeKind kind,  double x,  double y,  double widthPct,  double heightPct,  String color,  String? fillColor,  double? strokeWidth,  double? rotationDeg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfShapeOverlay() when $default != null:
return $default(_that.id,_that.page,_that.kind,_that.x,_that.y,_that.widthPct,_that.heightPct,_that.color,_that.fillColor,_that.strokeWidth,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int page,  PdfShapeKind kind,  double x,  double y,  double widthPct,  double heightPct,  String color,  String? fillColor,  double? strokeWidth,  double? rotationDeg)  $default,) {final _that = this;
switch (_that) {
case _PdfShapeOverlay():
return $default(_that.id,_that.page,_that.kind,_that.x,_that.y,_that.widthPct,_that.heightPct,_that.color,_that.fillColor,_that.strokeWidth,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int page,  PdfShapeKind kind,  double x,  double y,  double widthPct,  double heightPct,  String color,  String? fillColor,  double? strokeWidth,  double? rotationDeg)?  $default,) {final _that = this;
switch (_that) {
case _PdfShapeOverlay() when $default != null:
return $default(_that.id,_that.page,_that.kind,_that.x,_that.y,_that.widthPct,_that.heightPct,_that.color,_that.fillColor,_that.strokeWidth,_that.rotationDeg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfShapeOverlay implements PdfShapeOverlay {
  const _PdfShapeOverlay({required this.id, required this.page, required this.kind, required this.x, required this.y, required this.widthPct, required this.heightPct, required this.color, this.fillColor, this.strokeWidth, this.rotationDeg});
  factory _PdfShapeOverlay.fromJson(Map<String, dynamic> json) => _$PdfShapeOverlayFromJson(json);

@override final  String id;
@override final  int page;
@override final  PdfShapeKind kind;
@override final  double x;
@override final  double y;
@override final  double widthPct;
@override final  double heightPct;
@override final  String color;
@override final  String? fillColor;
@override final  double? strokeWidth;
@override final  double? rotationDeg;

/// Create a copy of PdfShapeOverlay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfShapeOverlayCopyWith<_PdfShapeOverlay> get copyWith => __$PdfShapeOverlayCopyWithImpl<_PdfShapeOverlay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfShapeOverlayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfShapeOverlay&&(identical(other.id, id) || other.id == id)&&(identical(other.page, page) || other.page == page)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.widthPct, widthPct) || other.widthPct == widthPct)&&(identical(other.heightPct, heightPct) || other.heightPct == heightPct)&&(identical(other.color, color) || other.color == color)&&(identical(other.fillColor, fillColor) || other.fillColor == fillColor)&&(identical(other.strokeWidth, strokeWidth) || other.strokeWidth == strokeWidth)&&(identical(other.rotationDeg, rotationDeg) || other.rotationDeg == rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,page,kind,x,y,widthPct,heightPct,color,fillColor,strokeWidth,rotationDeg);
}

@override
String toString() {
    return 'PdfShapeOverlay(id: $id, page: $page, kind: $kind, x: $x, y: $y, widthPct: $widthPct, heightPct: $heightPct, color: $color, fillColor: $fillColor, strokeWidth: $strokeWidth, rotationDeg: $rotationDeg)';
}


}

/// @nodoc
abstract mixin class _$PdfShapeOverlayCopyWith<$Res> implements $PdfShapeOverlayCopyWith<$Res> {
  factory _$PdfShapeOverlayCopyWith(_PdfShapeOverlay value, $Res Function(_PdfShapeOverlay) _then) = __$PdfShapeOverlayCopyWithImpl;
@override @useResult
$Res call({
 String id, int page, PdfShapeKind kind, double x, double y, double widthPct, double heightPct, String color, String? fillColor, double? strokeWidth, double? rotationDeg
});




}
/// @nodoc
class __$PdfShapeOverlayCopyWithImpl<$Res>
    implements _$PdfShapeOverlayCopyWith<$Res> {
  __$PdfShapeOverlayCopyWithImpl(this._self, this._then);

  final _PdfShapeOverlay _self;
  final $Res Function(_PdfShapeOverlay) _then;

/// Create a copy of PdfShapeOverlay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? page = null,Object? kind = null,Object? x = null,Object? y = null,Object? widthPct = null,Object? heightPct = null,Object? color = null,Object? fillColor = freezed,Object? strokeWidth = freezed,Object? rotationDeg = freezed,}) {
  return _then(_PdfShapeOverlay(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PdfShapeKind,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,widthPct: null == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double,heightPct: null == heightPct ? _self.heightPct : heightPct // ignore: cast_nullable_to_non_nullable
as double,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,fillColor: freezed == fillColor ? _self.fillColor : fillColor // ignore: cast_nullable_to_non_nullable
as String?,strokeWidth: freezed == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$PdfImageOverlay {

 String get id; int get page; String get dataUrl; double get x; double get y; double get widthPct; double? get scale; double? get rotationDeg; String? get alt;
/// Create a copy of PdfImageOverlay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfImageOverlayCopyWith<PdfImageOverlay> get copyWith => _$PdfImageOverlayCopyWithImpl<PdfImageOverlay>(this as PdfImageOverlay, _$identity);

  /// Serializes this PdfImageOverlay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfImageOverlay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfImageOverlay&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.dataUrl, _this.dataUrl) || other.dataUrl == _this.dataUrl)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.widthPct, _this.widthPct) || other.widthPct == _this.widthPct)&&(identical(other.scale, _this.scale) || other.scale == _this.scale)&&(identical(other.rotationDeg, _this.rotationDeg) || other.rotationDeg == _this.rotationDeg)&&(identical(other.alt, _this.alt) || other.alt == _this.alt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfImageOverlay;
  return Object.hash(runtimeType,_this.id,_this.page,_this.dataUrl,_this.x,_this.y,_this.widthPct,_this.scale,_this.rotationDeg,_this.alt);
}

@override
String toString() {
  final _this = this as PdfImageOverlay;
  return 'PdfImageOverlay(id: ${_this.id}, page: ${_this.page}, dataUrl: ${_this.dataUrl}, x: ${_this.x}, y: ${_this.y}, widthPct: ${_this.widthPct}, scale: ${_this.scale}, rotationDeg: ${_this.rotationDeg}, alt: ${_this.alt})';
}


}

/// @nodoc
abstract mixin class $PdfImageOverlayCopyWith<$Res>  {
  factory $PdfImageOverlayCopyWith(PdfImageOverlay value, $Res Function(PdfImageOverlay) _then) = _$PdfImageOverlayCopyWithImpl;
@useResult
$Res call({
 String id, int page, String dataUrl, double x, double y, double widthPct, double? scale, double? rotationDeg, String? alt
});




}
/// @nodoc
class _$PdfImageOverlayCopyWithImpl<$Res>
    implements $PdfImageOverlayCopyWith<$Res> {
  _$PdfImageOverlayCopyWithImpl(this._self, this._then);

  final PdfImageOverlay _self;
  final $Res Function(PdfImageOverlay) _then;

/// Create a copy of PdfImageOverlay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? page = null,Object? dataUrl = null,Object? x = null,Object? y = null,Object? widthPct = null,Object? scale = freezed,Object? rotationDeg = freezed,Object? alt = freezed,}) {
  return _then(PdfImageOverlay(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,dataUrl: null == dataUrl ? _self.dataUrl : dataUrl // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,widthPct: null == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,alt: freezed == alt ? _self.alt : alt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfImageOverlay].
extension PdfImageOverlayPatterns on PdfImageOverlay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfImageOverlay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfImageOverlay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfImageOverlay value)  $default,){
final _that = this;
switch (_that) {
case _PdfImageOverlay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfImageOverlay value)?  $default,){
final _that = this;
switch (_that) {
case _PdfImageOverlay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int page,  String dataUrl,  double x,  double y,  double widthPct,  double? scale,  double? rotationDeg,  String? alt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfImageOverlay() when $default != null:
return $default(_that.id,_that.page,_that.dataUrl,_that.x,_that.y,_that.widthPct,_that.scale,_that.rotationDeg,_that.alt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int page,  String dataUrl,  double x,  double y,  double widthPct,  double? scale,  double? rotationDeg,  String? alt)  $default,) {final _that = this;
switch (_that) {
case _PdfImageOverlay():
return $default(_that.id,_that.page,_that.dataUrl,_that.x,_that.y,_that.widthPct,_that.scale,_that.rotationDeg,_that.alt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int page,  String dataUrl,  double x,  double y,  double widthPct,  double? scale,  double? rotationDeg,  String? alt)?  $default,) {final _that = this;
switch (_that) {
case _PdfImageOverlay() when $default != null:
return $default(_that.id,_that.page,_that.dataUrl,_that.x,_that.y,_that.widthPct,_that.scale,_that.rotationDeg,_that.alt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfImageOverlay implements PdfImageOverlay {
  const _PdfImageOverlay({required this.id, required this.page, required this.dataUrl, required this.x, required this.y, required this.widthPct, this.scale, this.rotationDeg, this.alt});
  factory _PdfImageOverlay.fromJson(Map<String, dynamic> json) => _$PdfImageOverlayFromJson(json);

@override final  String id;
@override final  int page;
@override final  String dataUrl;
@override final  double x;
@override final  double y;
@override final  double widthPct;
@override final  double? scale;
@override final  double? rotationDeg;
@override final  String? alt;

/// Create a copy of PdfImageOverlay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfImageOverlayCopyWith<_PdfImageOverlay> get copyWith => __$PdfImageOverlayCopyWithImpl<_PdfImageOverlay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfImageOverlayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfImageOverlay&&(identical(other.id, id) || other.id == id)&&(identical(other.page, page) || other.page == page)&&(identical(other.dataUrl, dataUrl) || other.dataUrl == dataUrl)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.widthPct, widthPct) || other.widthPct == widthPct)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.rotationDeg, rotationDeg) || other.rotationDeg == rotationDeg)&&(identical(other.alt, alt) || other.alt == alt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,page,dataUrl,x,y,widthPct,scale,rotationDeg,alt);
}

@override
String toString() {
    return 'PdfImageOverlay(id: $id, page: $page, dataUrl: $dataUrl, x: $x, y: $y, widthPct: $widthPct, scale: $scale, rotationDeg: $rotationDeg, alt: $alt)';
}


}

/// @nodoc
abstract mixin class _$PdfImageOverlayCopyWith<$Res> implements $PdfImageOverlayCopyWith<$Res> {
  factory _$PdfImageOverlayCopyWith(_PdfImageOverlay value, $Res Function(_PdfImageOverlay) _then) = __$PdfImageOverlayCopyWithImpl;
@override @useResult
$Res call({
 String id, int page, String dataUrl, double x, double y, double widthPct, double? scale, double? rotationDeg, String? alt
});




}
/// @nodoc
class __$PdfImageOverlayCopyWithImpl<$Res>
    implements _$PdfImageOverlayCopyWith<$Res> {
  __$PdfImageOverlayCopyWithImpl(this._self, this._then);

  final _PdfImageOverlay _self;
  final $Res Function(_PdfImageOverlay) _then;

/// Create a copy of PdfImageOverlay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? page = null,Object? dataUrl = null,Object? x = null,Object? y = null,Object? widthPct = null,Object? scale = freezed,Object? rotationDeg = freezed,Object? alt = freezed,}) {
  return _then(_PdfImageOverlay(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,dataUrl: null == dataUrl ? _self.dataUrl : dataUrl // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,widthPct: null == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,alt: freezed == alt ? _self.alt : alt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PdfLinkAnnotation {

 String get id; int get page; String get label; String get url; double get x; double get y;
/// Create a copy of PdfLinkAnnotation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfLinkAnnotationCopyWith<PdfLinkAnnotation> get copyWith => _$PdfLinkAnnotationCopyWithImpl<PdfLinkAnnotation>(this as PdfLinkAnnotation, _$identity);

  /// Serializes this PdfLinkAnnotation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfLinkAnnotation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfLinkAnnotation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfLinkAnnotation;
  return Object.hash(runtimeType,_this.id,_this.page,_this.label,_this.url,_this.x,_this.y);
}

@override
String toString() {
  final _this = this as PdfLinkAnnotation;
  return 'PdfLinkAnnotation(id: ${_this.id}, page: ${_this.page}, label: ${_this.label}, url: ${_this.url}, x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $PdfLinkAnnotationCopyWith<$Res>  {
  factory $PdfLinkAnnotationCopyWith(PdfLinkAnnotation value, $Res Function(PdfLinkAnnotation) _then) = _$PdfLinkAnnotationCopyWithImpl;
@useResult
$Res call({
 String id, int page, String label, String url, double x, double y
});




}
/// @nodoc
class _$PdfLinkAnnotationCopyWithImpl<$Res>
    implements $PdfLinkAnnotationCopyWith<$Res> {
  _$PdfLinkAnnotationCopyWithImpl(this._self, this._then);

  final PdfLinkAnnotation _self;
  final $Res Function(PdfLinkAnnotation) _then;

/// Create a copy of PdfLinkAnnotation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? page = null,Object? label = null,Object? url = null,Object? x = null,Object? y = null,}) {
  return _then(PdfLinkAnnotation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfLinkAnnotation].
extension PdfLinkAnnotationPatterns on PdfLinkAnnotation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfLinkAnnotation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfLinkAnnotation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfLinkAnnotation value)  $default,){
final _that = this;
switch (_that) {
case _PdfLinkAnnotation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfLinkAnnotation value)?  $default,){
final _that = this;
switch (_that) {
case _PdfLinkAnnotation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int page,  String label,  String url,  double x,  double y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfLinkAnnotation() when $default != null:
return $default(_that.id,_that.page,_that.label,_that.url,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int page,  String label,  String url,  double x,  double y)  $default,) {final _that = this;
switch (_that) {
case _PdfLinkAnnotation():
return $default(_that.id,_that.page,_that.label,_that.url,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int page,  String label,  String url,  double x,  double y)?  $default,) {final _that = this;
switch (_that) {
case _PdfLinkAnnotation() when $default != null:
return $default(_that.id,_that.page,_that.label,_that.url,_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfLinkAnnotation implements PdfLinkAnnotation {
  const _PdfLinkAnnotation({required this.id, required this.page, required this.label, required this.url, required this.x, required this.y});
  factory _PdfLinkAnnotation.fromJson(Map<String, dynamic> json) => _$PdfLinkAnnotationFromJson(json);

@override final  String id;
@override final  int page;
@override final  String label;
@override final  String url;
@override final  double x;
@override final  double y;

/// Create a copy of PdfLinkAnnotation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfLinkAnnotationCopyWith<_PdfLinkAnnotation> get copyWith => __$PdfLinkAnnotationCopyWithImpl<_PdfLinkAnnotation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfLinkAnnotationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfLinkAnnotation&&(identical(other.id, id) || other.id == id)&&(identical(other.page, page) || other.page == page)&&(identical(other.label, label) || other.label == label)&&(identical(other.url, url) || other.url == url)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,page,label,url,x,y);
}

@override
String toString() {
    return 'PdfLinkAnnotation(id: $id, page: $page, label: $label, url: $url, x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$PdfLinkAnnotationCopyWith<$Res> implements $PdfLinkAnnotationCopyWith<$Res> {
  factory _$PdfLinkAnnotationCopyWith(_PdfLinkAnnotation value, $Res Function(_PdfLinkAnnotation) _then) = __$PdfLinkAnnotationCopyWithImpl;
@override @useResult
$Res call({
 String id, int page, String label, String url, double x, double y
});




}
/// @nodoc
class __$PdfLinkAnnotationCopyWithImpl<$Res>
    implements _$PdfLinkAnnotationCopyWith<$Res> {
  __$PdfLinkAnnotationCopyWithImpl(this._self, this._then);

  final _PdfLinkAnnotation _self;
  final $Res Function(_PdfLinkAnnotation) _then;

/// Create a copy of PdfLinkAnnotation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? page = null,Object? label = null,Object? url = null,Object? x = null,Object? y = null,}) {
  return _then(_PdfLinkAnnotation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PdfSignaturePlacement {

 String get id; String get signerName; String get role; String get signedAt; String? get imageDataUrl; String? get color; bool get valid; int get page; double? get x; double? get y; double? get scale; double? get rotationDeg;
/// Create a copy of PdfSignaturePlacement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfSignaturePlacementCopyWith<PdfSignaturePlacement> get copyWith => _$PdfSignaturePlacementCopyWithImpl<PdfSignaturePlacement>(this as PdfSignaturePlacement, _$identity);

  /// Serializes this PdfSignaturePlacement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfSignaturePlacement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfSignaturePlacement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.signerName, _this.signerName) || other.signerName == _this.signerName)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.signedAt, _this.signedAt) || other.signedAt == _this.signedAt)&&(identical(other.imageDataUrl, _this.imageDataUrl) || other.imageDataUrl == _this.imageDataUrl)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.valid, _this.valid) || other.valid == _this.valid)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.scale, _this.scale) || other.scale == _this.scale)&&(identical(other.rotationDeg, _this.rotationDeg) || other.rotationDeg == _this.rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfSignaturePlacement;
  return Object.hash(runtimeType,_this.id,_this.signerName,_this.role,_this.signedAt,_this.imageDataUrl,_this.color,_this.valid,_this.page,_this.x,_this.y,_this.scale,_this.rotationDeg);
}

@override
String toString() {
  final _this = this as PdfSignaturePlacement;
  return 'PdfSignaturePlacement(id: ${_this.id}, signerName: ${_this.signerName}, role: ${_this.role}, signedAt: ${_this.signedAt}, imageDataUrl: ${_this.imageDataUrl}, color: ${_this.color}, valid: ${_this.valid}, page: ${_this.page}, x: ${_this.x}, y: ${_this.y}, scale: ${_this.scale}, rotationDeg: ${_this.rotationDeg})';
}


}

/// @nodoc
abstract mixin class $PdfSignaturePlacementCopyWith<$Res>  {
  factory $PdfSignaturePlacementCopyWith(PdfSignaturePlacement value, $Res Function(PdfSignaturePlacement) _then) = _$PdfSignaturePlacementCopyWithImpl;
@useResult
$Res call({
 String id, String signerName, String role, String signedAt, String? imageDataUrl, String? color, bool valid, int page, double? x, double? y, double? scale, double? rotationDeg
});




}
/// @nodoc
class _$PdfSignaturePlacementCopyWithImpl<$Res>
    implements $PdfSignaturePlacementCopyWith<$Res> {
  _$PdfSignaturePlacementCopyWithImpl(this._self, this._then);

  final PdfSignaturePlacement _self;
  final $Res Function(PdfSignaturePlacement) _then;

/// Create a copy of PdfSignaturePlacement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? signerName = null,Object? role = null,Object? signedAt = null,Object? imageDataUrl = freezed,Object? color = freezed,Object? valid = null,Object? page = null,Object? x = freezed,Object? y = freezed,Object? scale = freezed,Object? rotationDeg = freezed,}) {
  return _then(PdfSignaturePlacement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,signerName: null == signerName ? _self.signerName : signerName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,signedAt: null == signedAt ? _self.signedAt : signedAt // ignore: cast_nullable_to_non_nullable
as String,imageDataUrl: freezed == imageDataUrl ? _self.imageDataUrl : imageDataUrl // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,x: freezed == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double?,y: freezed == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfSignaturePlacement].
extension PdfSignaturePlacementPatterns on PdfSignaturePlacement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfSignaturePlacement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfSignaturePlacement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfSignaturePlacement value)  $default,){
final _that = this;
switch (_that) {
case _PdfSignaturePlacement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfSignaturePlacement value)?  $default,){
final _that = this;
switch (_that) {
case _PdfSignaturePlacement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String signerName,  String role,  String signedAt,  String? imageDataUrl,  String? color,  bool valid,  int page,  double? x,  double? y,  double? scale,  double? rotationDeg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfSignaturePlacement() when $default != null:
return $default(_that.id,_that.signerName,_that.role,_that.signedAt,_that.imageDataUrl,_that.color,_that.valid,_that.page,_that.x,_that.y,_that.scale,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String signerName,  String role,  String signedAt,  String? imageDataUrl,  String? color,  bool valid,  int page,  double? x,  double? y,  double? scale,  double? rotationDeg)  $default,) {final _that = this;
switch (_that) {
case _PdfSignaturePlacement():
return $default(_that.id,_that.signerName,_that.role,_that.signedAt,_that.imageDataUrl,_that.color,_that.valid,_that.page,_that.x,_that.y,_that.scale,_that.rotationDeg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String signerName,  String role,  String signedAt,  String? imageDataUrl,  String? color,  bool valid,  int page,  double? x,  double? y,  double? scale,  double? rotationDeg)?  $default,) {final _that = this;
switch (_that) {
case _PdfSignaturePlacement() when $default != null:
return $default(_that.id,_that.signerName,_that.role,_that.signedAt,_that.imageDataUrl,_that.color,_that.valid,_that.page,_that.x,_that.y,_that.scale,_that.rotationDeg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfSignaturePlacement implements PdfSignaturePlacement {
  const _PdfSignaturePlacement({required this.id, required this.signerName, required this.role, required this.signedAt, this.imageDataUrl, this.color, required this.valid, required this.page, this.x, this.y, this.scale, this.rotationDeg});
  factory _PdfSignaturePlacement.fromJson(Map<String, dynamic> json) => _$PdfSignaturePlacementFromJson(json);

@override final  String id;
@override final  String signerName;
@override final  String role;
@override final  String signedAt;
@override final  String? imageDataUrl;
@override final  String? color;
@override final  bool valid;
@override final  int page;
@override final  double? x;
@override final  double? y;
@override final  double? scale;
@override final  double? rotationDeg;

/// Create a copy of PdfSignaturePlacement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfSignaturePlacementCopyWith<_PdfSignaturePlacement> get copyWith => __$PdfSignaturePlacementCopyWithImpl<_PdfSignaturePlacement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfSignaturePlacementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfSignaturePlacement&&(identical(other.id, id) || other.id == id)&&(identical(other.signerName, signerName) || other.signerName == signerName)&&(identical(other.role, role) || other.role == role)&&(identical(other.signedAt, signedAt) || other.signedAt == signedAt)&&(identical(other.imageDataUrl, imageDataUrl) || other.imageDataUrl == imageDataUrl)&&(identical(other.color, color) || other.color == color)&&(identical(other.valid, valid) || other.valid == valid)&&(identical(other.page, page) || other.page == page)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.rotationDeg, rotationDeg) || other.rotationDeg == rotationDeg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,signerName,role,signedAt,imageDataUrl,color,valid,page,x,y,scale,rotationDeg);
}

@override
String toString() {
    return 'PdfSignaturePlacement(id: $id, signerName: $signerName, role: $role, signedAt: $signedAt, imageDataUrl: $imageDataUrl, color: $color, valid: $valid, page: $page, x: $x, y: $y, scale: $scale, rotationDeg: $rotationDeg)';
}


}

/// @nodoc
abstract mixin class _$PdfSignaturePlacementCopyWith<$Res> implements $PdfSignaturePlacementCopyWith<$Res> {
  factory _$PdfSignaturePlacementCopyWith(_PdfSignaturePlacement value, $Res Function(_PdfSignaturePlacement) _then) = __$PdfSignaturePlacementCopyWithImpl;
@override @useResult
$Res call({
 String id, String signerName, String role, String signedAt, String? imageDataUrl, String? color, bool valid, int page, double? x, double? y, double? scale, double? rotationDeg
});




}
/// @nodoc
class __$PdfSignaturePlacementCopyWithImpl<$Res>
    implements _$PdfSignaturePlacementCopyWith<$Res> {
  __$PdfSignaturePlacementCopyWithImpl(this._self, this._then);

  final _PdfSignaturePlacement _self;
  final $Res Function(_PdfSignaturePlacement) _then;

/// Create a copy of PdfSignaturePlacement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? signerName = null,Object? role = null,Object? signedAt = null,Object? imageDataUrl = freezed,Object? color = freezed,Object? valid = null,Object? page = null,Object? x = freezed,Object? y = freezed,Object? scale = freezed,Object? rotationDeg = freezed,}) {
  return _then(_PdfSignaturePlacement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,signerName: null == signerName ? _self.signerName : signerName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,signedAt: null == signedAt ? _self.signedAt : signedAt // ignore: cast_nullable_to_non_nullable
as String,imageDataUrl: freezed == imageDataUrl ? _self.imageDataUrl : imageDataUrl // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,x: freezed == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double?,y: freezed == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$PdfPhraseHighlight {

 String get phrase; NoteColor get color;
/// Create a copy of PdfPhraseHighlight
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfPhraseHighlightCopyWith<PdfPhraseHighlight> get copyWith => _$PdfPhraseHighlightCopyWithImpl<PdfPhraseHighlight>(this as PdfPhraseHighlight, _$identity);

  /// Serializes this PdfPhraseHighlight to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfPhraseHighlight;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfPhraseHighlight&&(identical(other.phrase, _this.phrase) || other.phrase == _this.phrase)&&(identical(other.color, _this.color) || other.color == _this.color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfPhraseHighlight;
  return Object.hash(runtimeType,_this.phrase,_this.color);
}

@override
String toString() {
  final _this = this as PdfPhraseHighlight;
  return 'PdfPhraseHighlight(phrase: ${_this.phrase}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $PdfPhraseHighlightCopyWith<$Res>  {
  factory $PdfPhraseHighlightCopyWith(PdfPhraseHighlight value, $Res Function(PdfPhraseHighlight) _then) = _$PdfPhraseHighlightCopyWithImpl;
@useResult
$Res call({
 String phrase, NoteColor color
});




}
/// @nodoc
class _$PdfPhraseHighlightCopyWithImpl<$Res>
    implements $PdfPhraseHighlightCopyWith<$Res> {
  _$PdfPhraseHighlightCopyWithImpl(this._self, this._then);

  final PdfPhraseHighlight _self;
  final $Res Function(PdfPhraseHighlight) _then;

/// Create a copy of PdfPhraseHighlight
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phrase = null,Object? color = null,}) {
  return _then(PdfPhraseHighlight(
phrase: null == phrase ? _self.phrase : phrase // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as NoteColor,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfPhraseHighlight].
extension PdfPhraseHighlightPatterns on PdfPhraseHighlight {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfPhraseHighlight value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfPhraseHighlight() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfPhraseHighlight value)  $default,){
final _that = this;
switch (_that) {
case _PdfPhraseHighlight():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfPhraseHighlight value)?  $default,){
final _that = this;
switch (_that) {
case _PdfPhraseHighlight() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String phrase,  NoteColor color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfPhraseHighlight() when $default != null:
return $default(_that.phrase,_that.color);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String phrase,  NoteColor color)  $default,) {final _that = this;
switch (_that) {
case _PdfPhraseHighlight():
return $default(_that.phrase,_that.color);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String phrase,  NoteColor color)?  $default,) {final _that = this;
switch (_that) {
case _PdfPhraseHighlight() when $default != null:
return $default(_that.phrase,_that.color);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfPhraseHighlight implements PdfPhraseHighlight {
  const _PdfPhraseHighlight({required this.phrase, required this.color});
  factory _PdfPhraseHighlight.fromJson(Map<String, dynamic> json) => _$PdfPhraseHighlightFromJson(json);

@override final  String phrase;
@override final  NoteColor color;

/// Create a copy of PdfPhraseHighlight
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfPhraseHighlightCopyWith<_PdfPhraseHighlight> get copyWith => __$PdfPhraseHighlightCopyWithImpl<_PdfPhraseHighlight>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfPhraseHighlightToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfPhraseHighlight&&(identical(other.phrase, phrase) || other.phrase == phrase)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,phrase,color);
}

@override
String toString() {
    return 'PdfPhraseHighlight(phrase: $phrase, color: $color)';
}


}

/// @nodoc
abstract mixin class _$PdfPhraseHighlightCopyWith<$Res> implements $PdfPhraseHighlightCopyWith<$Res> {
  factory _$PdfPhraseHighlightCopyWith(_PdfPhraseHighlight value, $Res Function(_PdfPhraseHighlight) _then) = __$PdfPhraseHighlightCopyWithImpl;
@override @useResult
$Res call({
 String phrase, NoteColor color
});




}
/// @nodoc
class __$PdfPhraseHighlightCopyWithImpl<$Res>
    implements _$PdfPhraseHighlightCopyWith<$Res> {
  __$PdfPhraseHighlightCopyWithImpl(this._self, this._then);

  final _PdfPhraseHighlight _self;
  final $Res Function(_PdfPhraseHighlight) _then;

/// Create a copy of PdfPhraseHighlight
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phrase = null,Object? color = null,}) {
  return _then(_PdfPhraseHighlight(
phrase: null == phrase ? _self.phrase : phrase // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as NoteColor,
  ));
}


}


/// @nodoc
mixin _$PdfPageSection {

 String get heading; String get body; String? get highlightedPhrase; List<PdfPhraseHighlight>? get highlights; String? get strikethroughPhrase; String? get replacementPhrase;
/// Create a copy of PdfPageSection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfPageSectionCopyWith<PdfPageSection> get copyWith => _$PdfPageSectionCopyWithImpl<PdfPageSection>(this as PdfPageSection, _$identity);

  /// Serializes this PdfPageSection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfPageSection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfPageSection&&(identical(other.heading, _this.heading) || other.heading == _this.heading)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.highlightedPhrase, _this.highlightedPhrase) || other.highlightedPhrase == _this.highlightedPhrase)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&(identical(other.strikethroughPhrase, _this.strikethroughPhrase) || other.strikethroughPhrase == _this.strikethroughPhrase)&&(identical(other.replacementPhrase, _this.replacementPhrase) || other.replacementPhrase == _this.replacementPhrase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfPageSection;
  return Object.hash(runtimeType,_this.heading,_this.body,_this.highlightedPhrase,const DeepCollectionEquality().hash(_this.highlights),_this.strikethroughPhrase,_this.replacementPhrase);
}

@override
String toString() {
  final _this = this as PdfPageSection;
  return 'PdfPageSection(heading: ${_this.heading}, body: ${_this.body}, highlightedPhrase: ${_this.highlightedPhrase}, highlights: ${_this.highlights}, strikethroughPhrase: ${_this.strikethroughPhrase}, replacementPhrase: ${_this.replacementPhrase})';
}


}

/// @nodoc
abstract mixin class $PdfPageSectionCopyWith<$Res>  {
  factory $PdfPageSectionCopyWith(PdfPageSection value, $Res Function(PdfPageSection) _then) = _$PdfPageSectionCopyWithImpl;
@useResult
$Res call({
 String heading, String body, String? highlightedPhrase, List<PdfPhraseHighlight>? highlights, String? strikethroughPhrase, String? replacementPhrase
});




}
/// @nodoc
class _$PdfPageSectionCopyWithImpl<$Res>
    implements $PdfPageSectionCopyWith<$Res> {
  _$PdfPageSectionCopyWithImpl(this._self, this._then);

  final PdfPageSection _self;
  final $Res Function(PdfPageSection) _then;

/// Create a copy of PdfPageSection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? heading = null,Object? body = null,Object? highlightedPhrase = freezed,Object? highlights = freezed,Object? strikethroughPhrase = freezed,Object? replacementPhrase = freezed,}) {
  return _then(PdfPageSection(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,highlightedPhrase: freezed == highlightedPhrase ? _self.highlightedPhrase : highlightedPhrase // ignore: cast_nullable_to_non_nullable
as String?,highlights: freezed == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<PdfPhraseHighlight>?,strikethroughPhrase: freezed == strikethroughPhrase ? _self.strikethroughPhrase : strikethroughPhrase // ignore: cast_nullable_to_non_nullable
as String?,replacementPhrase: freezed == replacementPhrase ? _self.replacementPhrase : replacementPhrase // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfPageSection].
extension PdfPageSectionPatterns on PdfPageSection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfPageSection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfPageSection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfPageSection value)  $default,){
final _that = this;
switch (_that) {
case _PdfPageSection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfPageSection value)?  $default,){
final _that = this;
switch (_that) {
case _PdfPageSection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String heading,  String body,  String? highlightedPhrase,  List<PdfPhraseHighlight>? highlights,  String? strikethroughPhrase,  String? replacementPhrase)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfPageSection() when $default != null:
return $default(_that.heading,_that.body,_that.highlightedPhrase,_that.highlights,_that.strikethroughPhrase,_that.replacementPhrase);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String heading,  String body,  String? highlightedPhrase,  List<PdfPhraseHighlight>? highlights,  String? strikethroughPhrase,  String? replacementPhrase)  $default,) {final _that = this;
switch (_that) {
case _PdfPageSection():
return $default(_that.heading,_that.body,_that.highlightedPhrase,_that.highlights,_that.strikethroughPhrase,_that.replacementPhrase);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String heading,  String body,  String? highlightedPhrase,  List<PdfPhraseHighlight>? highlights,  String? strikethroughPhrase,  String? replacementPhrase)?  $default,) {final _that = this;
switch (_that) {
case _PdfPageSection() when $default != null:
return $default(_that.heading,_that.body,_that.highlightedPhrase,_that.highlights,_that.strikethroughPhrase,_that.replacementPhrase);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfPageSection implements PdfPageSection {
  const _PdfPageSection({required this.heading, required this.body, this.highlightedPhrase,  List<PdfPhraseHighlight>? highlights, this.strikethroughPhrase, this.replacementPhrase}): _highlights = highlights;
  factory _PdfPageSection.fromJson(Map<String, dynamic> json) => _$PdfPageSectionFromJson(json);

@override final  String heading;
@override final  String body;
@override final  String? highlightedPhrase;
 final  List<PdfPhraseHighlight>? _highlights;
@override List<PdfPhraseHighlight>? get highlights {
  final value = _highlights;
  if (value == null) return null;
  if (_highlights is EqualUnmodifiableListView) return _highlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? strikethroughPhrase;
@override final  String? replacementPhrase;

/// Create a copy of PdfPageSection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfPageSectionCopyWith<_PdfPageSection> get copyWith => __$PdfPageSectionCopyWithImpl<_PdfPageSection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfPageSectionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfPageSection&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.body, body) || other.body == body)&&(identical(other.highlightedPhrase, highlightedPhrase) || other.highlightedPhrase == highlightedPhrase)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&(identical(other.strikethroughPhrase, strikethroughPhrase) || other.strikethroughPhrase == strikethroughPhrase)&&(identical(other.replacementPhrase, replacementPhrase) || other.replacementPhrase == replacementPhrase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,heading,body,highlightedPhrase,const DeepCollectionEquality().hash(_highlights),strikethroughPhrase,replacementPhrase);
}

@override
String toString() {
    return 'PdfPageSection(heading: $heading, body: $body, highlightedPhrase: $highlightedPhrase, highlights: $highlights, strikethroughPhrase: $strikethroughPhrase, replacementPhrase: $replacementPhrase)';
}


}

/// @nodoc
abstract mixin class _$PdfPageSectionCopyWith<$Res> implements $PdfPageSectionCopyWith<$Res> {
  factory _$PdfPageSectionCopyWith(_PdfPageSection value, $Res Function(_PdfPageSection) _then) = __$PdfPageSectionCopyWithImpl;
@override @useResult
$Res call({
 String heading, String body, String? highlightedPhrase, List<PdfPhraseHighlight>? highlights, String? strikethroughPhrase, String? replacementPhrase
});




}
/// @nodoc
class __$PdfPageSectionCopyWithImpl<$Res>
    implements _$PdfPageSectionCopyWith<$Res> {
  __$PdfPageSectionCopyWithImpl(this._self, this._then);

  final _PdfPageSection _self;
  final $Res Function(_PdfPageSection) _then;

/// Create a copy of PdfPageSection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? heading = null,Object? body = null,Object? highlightedPhrase = freezed,Object? highlights = freezed,Object? strikethroughPhrase = freezed,Object? replacementPhrase = freezed,}) {
  return _then(_PdfPageSection(
heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,highlightedPhrase: freezed == highlightedPhrase ? _self.highlightedPhrase : highlightedPhrase // ignore: cast_nullable_to_non_nullable
as String?,highlights: freezed == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<PdfPhraseHighlight>?,strikethroughPhrase: freezed == strikethroughPhrase ? _self.strikethroughPhrase : strikethroughPhrase // ignore: cast_nullable_to_non_nullable
as String?,replacementPhrase: freezed == replacementPhrase ? _self.replacementPhrase : replacementPhrase // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PdfTextItem {

 String get id; String get text; String? get editedText; double? get editedFontScale; bool get deleted; bool get redacted; NoteColor? get highlightColor;/// left edge, 0..100 of page
 double get xPct;/// top edge, 0..100 of page
 double get yPct;/// width, 0..100 of page
 double get wPct;/// height, 0..100 of page
 double get hPct; double get fontSizePx; TextDir get dir;
/// Create a copy of PdfTextItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfTextItemCopyWith<PdfTextItem> get copyWith => _$PdfTextItemCopyWithImpl<PdfTextItem>(this as PdfTextItem, _$identity);

  /// Serializes this PdfTextItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfTextItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfTextItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.editedText, _this.editedText) || other.editedText == _this.editedText)&&(identical(other.editedFontScale, _this.editedFontScale) || other.editedFontScale == _this.editedFontScale)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.redacted, _this.redacted) || other.redacted == _this.redacted)&&(identical(other.highlightColor, _this.highlightColor) || other.highlightColor == _this.highlightColor)&&(identical(other.xPct, _this.xPct) || other.xPct == _this.xPct)&&(identical(other.yPct, _this.yPct) || other.yPct == _this.yPct)&&(identical(other.wPct, _this.wPct) || other.wPct == _this.wPct)&&(identical(other.hPct, _this.hPct) || other.hPct == _this.hPct)&&(identical(other.fontSizePx, _this.fontSizePx) || other.fontSizePx == _this.fontSizePx)&&(identical(other.dir, _this.dir) || other.dir == _this.dir));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfTextItem;
  return Object.hash(runtimeType,_this.id,_this.text,_this.editedText,_this.editedFontScale,_this.deleted,_this.redacted,_this.highlightColor,_this.xPct,_this.yPct,_this.wPct,_this.hPct,_this.fontSizePx,_this.dir);
}

@override
String toString() {
  final _this = this as PdfTextItem;
  return 'PdfTextItem(id: ${_this.id}, text: ${_this.text}, editedText: ${_this.editedText}, editedFontScale: ${_this.editedFontScale}, deleted: ${_this.deleted}, redacted: ${_this.redacted}, highlightColor: ${_this.highlightColor}, xPct: ${_this.xPct}, yPct: ${_this.yPct}, wPct: ${_this.wPct}, hPct: ${_this.hPct}, fontSizePx: ${_this.fontSizePx}, dir: ${_this.dir})';
}


}

/// @nodoc
abstract mixin class $PdfTextItemCopyWith<$Res>  {
  factory $PdfTextItemCopyWith(PdfTextItem value, $Res Function(PdfTextItem) _then) = _$PdfTextItemCopyWithImpl;
@useResult
$Res call({
 String id, String text, String? editedText, double? editedFontScale, bool deleted, bool redacted, NoteColor? highlightColor, double xPct, double yPct, double wPct, double hPct, double fontSizePx, TextDir dir
});




}
/// @nodoc
class _$PdfTextItemCopyWithImpl<$Res>
    implements $PdfTextItemCopyWith<$Res> {
  _$PdfTextItemCopyWithImpl(this._self, this._then);

  final PdfTextItem _self;
  final $Res Function(PdfTextItem) _then;

/// Create a copy of PdfTextItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? editedText = freezed,Object? editedFontScale = freezed,Object? deleted = null,Object? redacted = null,Object? highlightColor = freezed,Object? xPct = null,Object? yPct = null,Object? wPct = null,Object? hPct = null,Object? fontSizePx = null,Object? dir = null,}) {
  return _then(PdfTextItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,editedText: freezed == editedText ? _self.editedText : editedText // ignore: cast_nullable_to_non_nullable
as String?,editedFontScale: freezed == editedFontScale ? _self.editedFontScale : editedFontScale // ignore: cast_nullable_to_non_nullable
as double?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,redacted: null == redacted ? _self.redacted : redacted // ignore: cast_nullable_to_non_nullable
as bool,highlightColor: freezed == highlightColor ? _self.highlightColor : highlightColor // ignore: cast_nullable_to_non_nullable
as NoteColor?,xPct: null == xPct ? _self.xPct : xPct // ignore: cast_nullable_to_non_nullable
as double,yPct: null == yPct ? _self.yPct : yPct // ignore: cast_nullable_to_non_nullable
as double,wPct: null == wPct ? _self.wPct : wPct // ignore: cast_nullable_to_non_nullable
as double,hPct: null == hPct ? _self.hPct : hPct // ignore: cast_nullable_to_non_nullable
as double,fontSizePx: null == fontSizePx ? _self.fontSizePx : fontSizePx // ignore: cast_nullable_to_non_nullable
as double,dir: null == dir ? _self.dir : dir // ignore: cast_nullable_to_non_nullable
as TextDir,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfTextItem].
extension PdfTextItemPatterns on PdfTextItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfTextItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfTextItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfTextItem value)  $default,){
final _that = this;
switch (_that) {
case _PdfTextItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfTextItem value)?  $default,){
final _that = this;
switch (_that) {
case _PdfTextItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String text,  String? editedText,  double? editedFontScale,  bool deleted,  bool redacted,  NoteColor? highlightColor,  double xPct,  double yPct,  double wPct,  double hPct,  double fontSizePx,  TextDir dir)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfTextItem() when $default != null:
return $default(_that.id,_that.text,_that.editedText,_that.editedFontScale,_that.deleted,_that.redacted,_that.highlightColor,_that.xPct,_that.yPct,_that.wPct,_that.hPct,_that.fontSizePx,_that.dir);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String text,  String? editedText,  double? editedFontScale,  bool deleted,  bool redacted,  NoteColor? highlightColor,  double xPct,  double yPct,  double wPct,  double hPct,  double fontSizePx,  TextDir dir)  $default,) {final _that = this;
switch (_that) {
case _PdfTextItem():
return $default(_that.id,_that.text,_that.editedText,_that.editedFontScale,_that.deleted,_that.redacted,_that.highlightColor,_that.xPct,_that.yPct,_that.wPct,_that.hPct,_that.fontSizePx,_that.dir);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String text,  String? editedText,  double? editedFontScale,  bool deleted,  bool redacted,  NoteColor? highlightColor,  double xPct,  double yPct,  double wPct,  double hPct,  double fontSizePx,  TextDir dir)?  $default,) {final _that = this;
switch (_that) {
case _PdfTextItem() when $default != null:
return $default(_that.id,_that.text,_that.editedText,_that.editedFontScale,_that.deleted,_that.redacted,_that.highlightColor,_that.xPct,_that.yPct,_that.wPct,_that.hPct,_that.fontSizePx,_that.dir);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfTextItem implements PdfTextItem {
  const _PdfTextItem({required this.id, required this.text, this.editedText, this.editedFontScale, this.deleted = false, this.redacted = false, this.highlightColor, required this.xPct, required this.yPct, required this.wPct, required this.hPct, required this.fontSizePx, required this.dir});
  factory _PdfTextItem.fromJson(Map<String, dynamic> json) => _$PdfTextItemFromJson(json);

@override final  String id;
@override final  String text;
@override final  String? editedText;
@override final  double? editedFontScale;
@override@JsonKey() final  bool deleted;
@override@JsonKey() final  bool redacted;
@override final  NoteColor? highlightColor;
/// left edge, 0..100 of page
@override final  double xPct;
/// top edge, 0..100 of page
@override final  double yPct;
/// width, 0..100 of page
@override final  double wPct;
/// height, 0..100 of page
@override final  double hPct;
@override final  double fontSizePx;
@override final  TextDir dir;

/// Create a copy of PdfTextItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfTextItemCopyWith<_PdfTextItem> get copyWith => __$PdfTextItemCopyWithImpl<_PdfTextItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfTextItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfTextItem&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.editedText, editedText) || other.editedText == editedText)&&(identical(other.editedFontScale, editedFontScale) || other.editedFontScale == editedFontScale)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.redacted, redacted) || other.redacted == redacted)&&(identical(other.highlightColor, highlightColor) || other.highlightColor == highlightColor)&&(identical(other.xPct, xPct) || other.xPct == xPct)&&(identical(other.yPct, yPct) || other.yPct == yPct)&&(identical(other.wPct, wPct) || other.wPct == wPct)&&(identical(other.hPct, hPct) || other.hPct == hPct)&&(identical(other.fontSizePx, fontSizePx) || other.fontSizePx == fontSizePx)&&(identical(other.dir, dir) || other.dir == dir));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,text,editedText,editedFontScale,deleted,redacted,highlightColor,xPct,yPct,wPct,hPct,fontSizePx,dir);
}

@override
String toString() {
    return 'PdfTextItem(id: $id, text: $text, editedText: $editedText, editedFontScale: $editedFontScale, deleted: $deleted, redacted: $redacted, highlightColor: $highlightColor, xPct: $xPct, yPct: $yPct, wPct: $wPct, hPct: $hPct, fontSizePx: $fontSizePx, dir: $dir)';
}


}

/// @nodoc
abstract mixin class _$PdfTextItemCopyWith<$Res> implements $PdfTextItemCopyWith<$Res> {
  factory _$PdfTextItemCopyWith(_PdfTextItem value, $Res Function(_PdfTextItem) _then) = __$PdfTextItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, String? editedText, double? editedFontScale, bool deleted, bool redacted, NoteColor? highlightColor, double xPct, double yPct, double wPct, double hPct, double fontSizePx, TextDir dir
});




}
/// @nodoc
class __$PdfTextItemCopyWithImpl<$Res>
    implements _$PdfTextItemCopyWith<$Res> {
  __$PdfTextItemCopyWithImpl(this._self, this._then);

  final _PdfTextItem _self;
  final $Res Function(_PdfTextItem) _then;

/// Create a copy of PdfTextItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? editedText = freezed,Object? editedFontScale = freezed,Object? deleted = null,Object? redacted = null,Object? highlightColor = freezed,Object? xPct = null,Object? yPct = null,Object? wPct = null,Object? hPct = null,Object? fontSizePx = null,Object? dir = null,}) {
  return _then(_PdfTextItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,editedText: freezed == editedText ? _self.editedText : editedText // ignore: cast_nullable_to_non_nullable
as String?,editedFontScale: freezed == editedFontScale ? _self.editedFontScale : editedFontScale // ignore: cast_nullable_to_non_nullable
as double?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,redacted: null == redacted ? _self.redacted : redacted // ignore: cast_nullable_to_non_nullable
as bool,highlightColor: freezed == highlightColor ? _self.highlightColor : highlightColor // ignore: cast_nullable_to_non_nullable
as NoteColor?,xPct: null == xPct ? _self.xPct : xPct // ignore: cast_nullable_to_non_nullable
as double,yPct: null == yPct ? _self.yPct : yPct // ignore: cast_nullable_to_non_nullable
as double,wPct: null == wPct ? _self.wPct : wPct // ignore: cast_nullable_to_non_nullable
as double,hPct: null == hPct ? _self.hPct : hPct // ignore: cast_nullable_to_non_nullable
as double,fontSizePx: null == fontSizePx ? _self.fontSizePx : fontSizePx // ignore: cast_nullable_to_non_nullable
as double,dir: null == dir ? _self.dir : dir // ignore: cast_nullable_to_non_nullable
as TextDir,
  ));
}


}


/// @nodoc
mixin _$PdfRedactionBox {

 String get id; double get x; double get y; double get w; double get h;
/// Create a copy of PdfRedactionBox
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfRedactionBoxCopyWith<PdfRedactionBox> get copyWith => _$PdfRedactionBoxCopyWithImpl<PdfRedactionBox>(this as PdfRedactionBox, _$identity);

  /// Serializes this PdfRedactionBox to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfRedactionBox;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfRedactionBox&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.w, _this.w) || other.w == _this.w)&&(identical(other.h, _this.h) || other.h == _this.h));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfRedactionBox;
  return Object.hash(runtimeType,_this.id,_this.x,_this.y,_this.w,_this.h);
}

@override
String toString() {
  final _this = this as PdfRedactionBox;
  return 'PdfRedactionBox(id: ${_this.id}, x: ${_this.x}, y: ${_this.y}, w: ${_this.w}, h: ${_this.h})';
}


}

/// @nodoc
abstract mixin class $PdfRedactionBoxCopyWith<$Res>  {
  factory $PdfRedactionBoxCopyWith(PdfRedactionBox value, $Res Function(PdfRedactionBox) _then) = _$PdfRedactionBoxCopyWithImpl;
@useResult
$Res call({
 String id, double x, double y, double w, double h
});




}
/// @nodoc
class _$PdfRedactionBoxCopyWithImpl<$Res>
    implements $PdfRedactionBoxCopyWith<$Res> {
  _$PdfRedactionBoxCopyWithImpl(this._self, this._then);

  final PdfRedactionBox _self;
  final $Res Function(PdfRedactionBox) _then;

/// Create a copy of PdfRedactionBox
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? x = null,Object? y = null,Object? w = null,Object? h = null,}) {
  return _then(PdfRedactionBox(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,w: null == w ? _self.w : w // ignore: cast_nullable_to_non_nullable
as double,h: null == h ? _self.h : h // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfRedactionBox].
extension PdfRedactionBoxPatterns on PdfRedactionBox {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfRedactionBox value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfRedactionBox() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfRedactionBox value)  $default,){
final _that = this;
switch (_that) {
case _PdfRedactionBox():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfRedactionBox value)?  $default,){
final _that = this;
switch (_that) {
case _PdfRedactionBox() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  double x,  double y,  double w,  double h)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfRedactionBox() when $default != null:
return $default(_that.id,_that.x,_that.y,_that.w,_that.h);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  double x,  double y,  double w,  double h)  $default,) {final _that = this;
switch (_that) {
case _PdfRedactionBox():
return $default(_that.id,_that.x,_that.y,_that.w,_that.h);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  double x,  double y,  double w,  double h)?  $default,) {final _that = this;
switch (_that) {
case _PdfRedactionBox() when $default != null:
return $default(_that.id,_that.x,_that.y,_that.w,_that.h);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfRedactionBox implements PdfRedactionBox {
  const _PdfRedactionBox({required this.id, required this.x, required this.y, required this.w, required this.h});
  factory _PdfRedactionBox.fromJson(Map<String, dynamic> json) => _$PdfRedactionBoxFromJson(json);

@override final  String id;
@override final  double x;
@override final  double y;
@override final  double w;
@override final  double h;

/// Create a copy of PdfRedactionBox
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfRedactionBoxCopyWith<_PdfRedactionBox> get copyWith => __$PdfRedactionBoxCopyWithImpl<_PdfRedactionBox>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfRedactionBoxToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfRedactionBox&&(identical(other.id, id) || other.id == id)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.w, w) || other.w == w)&&(identical(other.h, h) || other.h == h));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,x,y,w,h);
}

@override
String toString() {
    return 'PdfRedactionBox(id: $id, x: $x, y: $y, w: $w, h: $h)';
}


}

/// @nodoc
abstract mixin class _$PdfRedactionBoxCopyWith<$Res> implements $PdfRedactionBoxCopyWith<$Res> {
  factory _$PdfRedactionBoxCopyWith(_PdfRedactionBox value, $Res Function(_PdfRedactionBox) _then) = __$PdfRedactionBoxCopyWithImpl;
@override @useResult
$Res call({
 String id, double x, double y, double w, double h
});




}
/// @nodoc
class __$PdfRedactionBoxCopyWithImpl<$Res>
    implements _$PdfRedactionBoxCopyWith<$Res> {
  __$PdfRedactionBoxCopyWithImpl(this._self, this._then);

  final _PdfRedactionBox _self;
  final $Res Function(_PdfRedactionBox) _then;

/// Create a copy of PdfRedactionBox
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? x = null,Object? y = null,Object? w = null,Object? h = null,}) {
  return _then(_PdfRedactionBox(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,w: null == w ? _self.w : w // ignore: cast_nullable_to_non_nullable
as double,h: null == h ? _self.h : h // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PdfPageContent {

 int get pageNumber; String get headerLeft; String get headerRight; String? get footerText; double? get pageWidth; double? get pageHeight; String? get pageImageDataUrl; List<PdfTextItem>? get textItems; List<PdfRedactionBox>? get redactionBoxes; List<String>? get externalUrls; List<PdfPageSection> get sections;
/// Create a copy of PdfPageContent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfPageContentCopyWith<PdfPageContent> get copyWith => _$PdfPageContentCopyWithImpl<PdfPageContent>(this as PdfPageContent, _$identity);

  /// Serializes this PdfPageContent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfPageContent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfPageContent&&(identical(other.pageNumber, _this.pageNumber) || other.pageNumber == _this.pageNumber)&&(identical(other.headerLeft, _this.headerLeft) || other.headerLeft == _this.headerLeft)&&(identical(other.headerRight, _this.headerRight) || other.headerRight == _this.headerRight)&&(identical(other.footerText, _this.footerText) || other.footerText == _this.footerText)&&(identical(other.pageWidth, _this.pageWidth) || other.pageWidth == _this.pageWidth)&&(identical(other.pageHeight, _this.pageHeight) || other.pageHeight == _this.pageHeight)&&(identical(other.pageImageDataUrl, _this.pageImageDataUrl) || other.pageImageDataUrl == _this.pageImageDataUrl)&&const DeepCollectionEquality().equals(other.textItems, _this.textItems)&&const DeepCollectionEquality().equals(other.redactionBoxes, _this.redactionBoxes)&&const DeepCollectionEquality().equals(other.externalUrls, _this.externalUrls)&&const DeepCollectionEquality().equals(other.sections, _this.sections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfPageContent;
  return Object.hash(runtimeType,_this.pageNumber,_this.headerLeft,_this.headerRight,_this.footerText,_this.pageWidth,_this.pageHeight,_this.pageImageDataUrl,const DeepCollectionEquality().hash(_this.textItems),const DeepCollectionEquality().hash(_this.redactionBoxes),const DeepCollectionEquality().hash(_this.externalUrls),const DeepCollectionEquality().hash(_this.sections));
}

@override
String toString() {
  final _this = this as PdfPageContent;
  return 'PdfPageContent(pageNumber: ${_this.pageNumber}, headerLeft: ${_this.headerLeft}, headerRight: ${_this.headerRight}, footerText: ${_this.footerText}, pageWidth: ${_this.pageWidth}, pageHeight: ${_this.pageHeight}, pageImageDataUrl: ${_this.pageImageDataUrl}, textItems: ${_this.textItems}, redactionBoxes: ${_this.redactionBoxes}, externalUrls: ${_this.externalUrls}, sections: ${_this.sections})';
}


}

/// @nodoc
abstract mixin class $PdfPageContentCopyWith<$Res>  {
  factory $PdfPageContentCopyWith(PdfPageContent value, $Res Function(PdfPageContent) _then) = _$PdfPageContentCopyWithImpl;
@useResult
$Res call({
 int pageNumber, String headerLeft, String headerRight, String? footerText, double? pageWidth, double? pageHeight, String? pageImageDataUrl, List<PdfTextItem>? textItems, List<PdfRedactionBox>? redactionBoxes, List<String>? externalUrls, List<PdfPageSection> sections
});




}
/// @nodoc
class _$PdfPageContentCopyWithImpl<$Res>
    implements $PdfPageContentCopyWith<$Res> {
  _$PdfPageContentCopyWithImpl(this._self, this._then);

  final PdfPageContent _self;
  final $Res Function(PdfPageContent) _then;

/// Create a copy of PdfPageContent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pageNumber = null,Object? headerLeft = null,Object? headerRight = null,Object? footerText = freezed,Object? pageWidth = freezed,Object? pageHeight = freezed,Object? pageImageDataUrl = freezed,Object? textItems = freezed,Object? redactionBoxes = freezed,Object? externalUrls = freezed,Object? sections = null,}) {
  return _then(PdfPageContent(
pageNumber: null == pageNumber ? _self.pageNumber : pageNumber // ignore: cast_nullable_to_non_nullable
as int,headerLeft: null == headerLeft ? _self.headerLeft : headerLeft // ignore: cast_nullable_to_non_nullable
as String,headerRight: null == headerRight ? _self.headerRight : headerRight // ignore: cast_nullable_to_non_nullable
as String,footerText: freezed == footerText ? _self.footerText : footerText // ignore: cast_nullable_to_non_nullable
as String?,pageWidth: freezed == pageWidth ? _self.pageWidth : pageWidth // ignore: cast_nullable_to_non_nullable
as double?,pageHeight: freezed == pageHeight ? _self.pageHeight : pageHeight // ignore: cast_nullable_to_non_nullable
as double?,pageImageDataUrl: freezed == pageImageDataUrl ? _self.pageImageDataUrl : pageImageDataUrl // ignore: cast_nullable_to_non_nullable
as String?,textItems: freezed == textItems ? _self.textItems : textItems // ignore: cast_nullable_to_non_nullable
as List<PdfTextItem>?,redactionBoxes: freezed == redactionBoxes ? _self.redactionBoxes : redactionBoxes // ignore: cast_nullable_to_non_nullable
as List<PdfRedactionBox>?,externalUrls: freezed == externalUrls ? _self.externalUrls : externalUrls // ignore: cast_nullable_to_non_nullable
as List<String>?,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<PdfPageSection>,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfPageContent].
extension PdfPageContentPatterns on PdfPageContent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfPageContent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfPageContent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfPageContent value)  $default,){
final _that = this;
switch (_that) {
case _PdfPageContent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfPageContent value)?  $default,){
final _that = this;
switch (_that) {
case _PdfPageContent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pageNumber,  String headerLeft,  String headerRight,  String? footerText,  double? pageWidth,  double? pageHeight,  String? pageImageDataUrl,  List<PdfTextItem>? textItems,  List<PdfRedactionBox>? redactionBoxes,  List<String>? externalUrls,  List<PdfPageSection> sections)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfPageContent() when $default != null:
return $default(_that.pageNumber,_that.headerLeft,_that.headerRight,_that.footerText,_that.pageWidth,_that.pageHeight,_that.pageImageDataUrl,_that.textItems,_that.redactionBoxes,_that.externalUrls,_that.sections);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pageNumber,  String headerLeft,  String headerRight,  String? footerText,  double? pageWidth,  double? pageHeight,  String? pageImageDataUrl,  List<PdfTextItem>? textItems,  List<PdfRedactionBox>? redactionBoxes,  List<String>? externalUrls,  List<PdfPageSection> sections)  $default,) {final _that = this;
switch (_that) {
case _PdfPageContent():
return $default(_that.pageNumber,_that.headerLeft,_that.headerRight,_that.footerText,_that.pageWidth,_that.pageHeight,_that.pageImageDataUrl,_that.textItems,_that.redactionBoxes,_that.externalUrls,_that.sections);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pageNumber,  String headerLeft,  String headerRight,  String? footerText,  double? pageWidth,  double? pageHeight,  String? pageImageDataUrl,  List<PdfTextItem>? textItems,  List<PdfRedactionBox>? redactionBoxes,  List<String>? externalUrls,  List<PdfPageSection> sections)?  $default,) {final _that = this;
switch (_that) {
case _PdfPageContent() when $default != null:
return $default(_that.pageNumber,_that.headerLeft,_that.headerRight,_that.footerText,_that.pageWidth,_that.pageHeight,_that.pageImageDataUrl,_that.textItems,_that.redactionBoxes,_that.externalUrls,_that.sections);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfPageContent implements PdfPageContent {
  const _PdfPageContent({required this.pageNumber, required this.headerLeft, required this.headerRight, this.footerText, this.pageWidth, this.pageHeight, this.pageImageDataUrl,  List<PdfTextItem>? textItems,  List<PdfRedactionBox>? redactionBoxes,  List<String>? externalUrls, required  List<PdfPageSection> sections}): _textItems = textItems,_redactionBoxes = redactionBoxes,_externalUrls = externalUrls,_sections = sections;
  factory _PdfPageContent.fromJson(Map<String, dynamic> json) => _$PdfPageContentFromJson(json);

@override final  int pageNumber;
@override final  String headerLeft;
@override final  String headerRight;
@override final  String? footerText;
@override final  double? pageWidth;
@override final  double? pageHeight;
@override final  String? pageImageDataUrl;
 final  List<PdfTextItem>? _textItems;
@override List<PdfTextItem>? get textItems {
  final value = _textItems;
  if (value == null) return null;
  if (_textItems is EqualUnmodifiableListView) return _textItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PdfRedactionBox>? _redactionBoxes;
@override List<PdfRedactionBox>? get redactionBoxes {
  final value = _redactionBoxes;
  if (value == null) return null;
  if (_redactionBoxes is EqualUnmodifiableListView) return _redactionBoxes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _externalUrls;
@override List<String>? get externalUrls {
  final value = _externalUrls;
  if (value == null) return null;
  if (_externalUrls is EqualUnmodifiableListView) return _externalUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PdfPageSection> _sections;
@override List<PdfPageSection> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}


/// Create a copy of PdfPageContent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfPageContentCopyWith<_PdfPageContent> get copyWith => __$PdfPageContentCopyWithImpl<_PdfPageContent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfPageContentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfPageContent&&(identical(other.pageNumber, pageNumber) || other.pageNumber == pageNumber)&&(identical(other.headerLeft, headerLeft) || other.headerLeft == headerLeft)&&(identical(other.headerRight, headerRight) || other.headerRight == headerRight)&&(identical(other.footerText, footerText) || other.footerText == footerText)&&(identical(other.pageWidth, pageWidth) || other.pageWidth == pageWidth)&&(identical(other.pageHeight, pageHeight) || other.pageHeight == pageHeight)&&(identical(other.pageImageDataUrl, pageImageDataUrl) || other.pageImageDataUrl == pageImageDataUrl)&&const DeepCollectionEquality().equals(other.textItems, _textItems)&&const DeepCollectionEquality().equals(other.redactionBoxes, _redactionBoxes)&&const DeepCollectionEquality().equals(other.externalUrls, _externalUrls)&&const DeepCollectionEquality().equals(other.sections, _sections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pageNumber,headerLeft,headerRight,footerText,pageWidth,pageHeight,pageImageDataUrl,const DeepCollectionEquality().hash(_textItems),const DeepCollectionEquality().hash(_redactionBoxes),const DeepCollectionEquality().hash(_externalUrls),const DeepCollectionEquality().hash(_sections));
}

@override
String toString() {
    return 'PdfPageContent(pageNumber: $pageNumber, headerLeft: $headerLeft, headerRight: $headerRight, footerText: $footerText, pageWidth: $pageWidth, pageHeight: $pageHeight, pageImageDataUrl: $pageImageDataUrl, textItems: $textItems, redactionBoxes: $redactionBoxes, externalUrls: $externalUrls, sections: $sections)';
}


}

/// @nodoc
abstract mixin class _$PdfPageContentCopyWith<$Res> implements $PdfPageContentCopyWith<$Res> {
  factory _$PdfPageContentCopyWith(_PdfPageContent value, $Res Function(_PdfPageContent) _then) = __$PdfPageContentCopyWithImpl;
@override @useResult
$Res call({
 int pageNumber, String headerLeft, String headerRight, String? footerText, double? pageWidth, double? pageHeight, String? pageImageDataUrl, List<PdfTextItem>? textItems, List<PdfRedactionBox>? redactionBoxes, List<String>? externalUrls, List<PdfPageSection> sections
});




}
/// @nodoc
class __$PdfPageContentCopyWithImpl<$Res>
    implements _$PdfPageContentCopyWith<$Res> {
  __$PdfPageContentCopyWithImpl(this._self, this._then);

  final _PdfPageContent _self;
  final $Res Function(_PdfPageContent) _then;

/// Create a copy of PdfPageContent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pageNumber = null,Object? headerLeft = null,Object? headerRight = null,Object? footerText = freezed,Object? pageWidth = freezed,Object? pageHeight = freezed,Object? pageImageDataUrl = freezed,Object? textItems = freezed,Object? redactionBoxes = freezed,Object? externalUrls = freezed,Object? sections = null,}) {
  return _then(_PdfPageContent(
pageNumber: null == pageNumber ? _self.pageNumber : pageNumber // ignore: cast_nullable_to_non_nullable
as int,headerLeft: null == headerLeft ? _self.headerLeft : headerLeft // ignore: cast_nullable_to_non_nullable
as String,headerRight: null == headerRight ? _self.headerRight : headerRight // ignore: cast_nullable_to_non_nullable
as String,footerText: freezed == footerText ? _self.footerText : footerText // ignore: cast_nullable_to_non_nullable
as String?,pageWidth: freezed == pageWidth ? _self.pageWidth : pageWidth // ignore: cast_nullable_to_non_nullable
as double?,pageHeight: freezed == pageHeight ? _self.pageHeight : pageHeight // ignore: cast_nullable_to_non_nullable
as double?,pageImageDataUrl: freezed == pageImageDataUrl ? _self.pageImageDataUrl : pageImageDataUrl // ignore: cast_nullable_to_non_nullable
as String?,textItems: freezed == textItems ? _self._textItems : textItems // ignore: cast_nullable_to_non_nullable
as List<PdfTextItem>?,redactionBoxes: freezed == redactionBoxes ? _self._redactionBoxes : redactionBoxes // ignore: cast_nullable_to_non_nullable
as List<PdfRedactionBox>?,externalUrls: freezed == externalUrls ? _self._externalUrls : externalUrls // ignore: cast_nullable_to_non_nullable
as List<String>?,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<PdfPageSection>,
  ));
}


}


/// @nodoc
mixin _$PdfSecurityReport {

 RiskLevel get riskLevel; PdfOpenMode get openMode; String get sha256; List<String> get findings; List<String> get removedItems; bool get hasDigitalSignature; bool get isEncrypted; List<String> get externalUrls;
/// Create a copy of PdfSecurityReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfSecurityReportCopyWith<PdfSecurityReport> get copyWith => _$PdfSecurityReportCopyWithImpl<PdfSecurityReport>(this as PdfSecurityReport, _$identity);

  /// Serializes this PdfSecurityReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfSecurityReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfSecurityReport&&(identical(other.riskLevel, _this.riskLevel) || other.riskLevel == _this.riskLevel)&&(identical(other.openMode, _this.openMode) || other.openMode == _this.openMode)&&(identical(other.sha256, _this.sha256) || other.sha256 == _this.sha256)&&const DeepCollectionEquality().equals(other.findings, _this.findings)&&const DeepCollectionEquality().equals(other.removedItems, _this.removedItems)&&(identical(other.hasDigitalSignature, _this.hasDigitalSignature) || other.hasDigitalSignature == _this.hasDigitalSignature)&&(identical(other.isEncrypted, _this.isEncrypted) || other.isEncrypted == _this.isEncrypted)&&const DeepCollectionEquality().equals(other.externalUrls, _this.externalUrls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfSecurityReport;
  return Object.hash(runtimeType,_this.riskLevel,_this.openMode,_this.sha256,const DeepCollectionEquality().hash(_this.findings),const DeepCollectionEquality().hash(_this.removedItems),_this.hasDigitalSignature,_this.isEncrypted,const DeepCollectionEquality().hash(_this.externalUrls));
}

@override
String toString() {
  final _this = this as PdfSecurityReport;
  return 'PdfSecurityReport(riskLevel: ${_this.riskLevel}, openMode: ${_this.openMode}, sha256: ${_this.sha256}, findings: ${_this.findings}, removedItems: ${_this.removedItems}, hasDigitalSignature: ${_this.hasDigitalSignature}, isEncrypted: ${_this.isEncrypted}, externalUrls: ${_this.externalUrls})';
}


}

/// @nodoc
abstract mixin class $PdfSecurityReportCopyWith<$Res>  {
  factory $PdfSecurityReportCopyWith(PdfSecurityReport value, $Res Function(PdfSecurityReport) _then) = _$PdfSecurityReportCopyWithImpl;
@useResult
$Res call({
 RiskLevel riskLevel, PdfOpenMode openMode, String sha256, List<String> findings, List<String> removedItems, bool hasDigitalSignature, bool isEncrypted, List<String> externalUrls
});




}
/// @nodoc
class _$PdfSecurityReportCopyWithImpl<$Res>
    implements $PdfSecurityReportCopyWith<$Res> {
  _$PdfSecurityReportCopyWithImpl(this._self, this._then);

  final PdfSecurityReport _self;
  final $Res Function(PdfSecurityReport) _then;

/// Create a copy of PdfSecurityReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? riskLevel = null,Object? openMode = null,Object? sha256 = null,Object? findings = null,Object? removedItems = null,Object? hasDigitalSignature = null,Object? isEncrypted = null,Object? externalUrls = null,}) {
  return _then(PdfSecurityReport(
riskLevel: null == riskLevel ? _self.riskLevel : riskLevel // ignore: cast_nullable_to_non_nullable
as RiskLevel,openMode: null == openMode ? _self.openMode : openMode // ignore: cast_nullable_to_non_nullable
as PdfOpenMode,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,findings: null == findings ? _self.findings : findings // ignore: cast_nullable_to_non_nullable
as List<String>,removedItems: null == removedItems ? _self.removedItems : removedItems // ignore: cast_nullable_to_non_nullable
as List<String>,hasDigitalSignature: null == hasDigitalSignature ? _self.hasDigitalSignature : hasDigitalSignature // ignore: cast_nullable_to_non_nullable
as bool,isEncrypted: null == isEncrypted ? _self.isEncrypted : isEncrypted // ignore: cast_nullable_to_non_nullable
as bool,externalUrls: null == externalUrls ? _self.externalUrls : externalUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PdfSecurityReport].
extension PdfSecurityReportPatterns on PdfSecurityReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfSecurityReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfSecurityReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfSecurityReport value)  $default,){
final _that = this;
switch (_that) {
case _PdfSecurityReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfSecurityReport value)?  $default,){
final _that = this;
switch (_that) {
case _PdfSecurityReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RiskLevel riskLevel,  PdfOpenMode openMode,  String sha256,  List<String> findings,  List<String> removedItems,  bool hasDigitalSignature,  bool isEncrypted,  List<String> externalUrls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfSecurityReport() when $default != null:
return $default(_that.riskLevel,_that.openMode,_that.sha256,_that.findings,_that.removedItems,_that.hasDigitalSignature,_that.isEncrypted,_that.externalUrls);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RiskLevel riskLevel,  PdfOpenMode openMode,  String sha256,  List<String> findings,  List<String> removedItems,  bool hasDigitalSignature,  bool isEncrypted,  List<String> externalUrls)  $default,) {final _that = this;
switch (_that) {
case _PdfSecurityReport():
return $default(_that.riskLevel,_that.openMode,_that.sha256,_that.findings,_that.removedItems,_that.hasDigitalSignature,_that.isEncrypted,_that.externalUrls);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RiskLevel riskLevel,  PdfOpenMode openMode,  String sha256,  List<String> findings,  List<String> removedItems,  bool hasDigitalSignature,  bool isEncrypted,  List<String> externalUrls)?  $default,) {final _that = this;
switch (_that) {
case _PdfSecurityReport() when $default != null:
return $default(_that.riskLevel,_that.openMode,_that.sha256,_that.findings,_that.removedItems,_that.hasDigitalSignature,_that.isEncrypted,_that.externalUrls);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfSecurityReport implements PdfSecurityReport {
  const _PdfSecurityReport({required this.riskLevel, required this.openMode, required this.sha256, required  List<String> findings, required  List<String> removedItems, required this.hasDigitalSignature, required this.isEncrypted, required  List<String> externalUrls}): _findings = findings,_removedItems = removedItems,_externalUrls = externalUrls;
  factory _PdfSecurityReport.fromJson(Map<String, dynamic> json) => _$PdfSecurityReportFromJson(json);

@override final  RiskLevel riskLevel;
@override final  PdfOpenMode openMode;
@override final  String sha256;
 final  List<String> _findings;
@override List<String> get findings {
  if (_findings is EqualUnmodifiableListView) return _findings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_findings);
}

 final  List<String> _removedItems;
@override List<String> get removedItems {
  if (_removedItems is EqualUnmodifiableListView) return _removedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_removedItems);
}

@override final  bool hasDigitalSignature;
@override final  bool isEncrypted;
 final  List<String> _externalUrls;
@override List<String> get externalUrls {
  if (_externalUrls is EqualUnmodifiableListView) return _externalUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_externalUrls);
}


/// Create a copy of PdfSecurityReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfSecurityReportCopyWith<_PdfSecurityReport> get copyWith => __$PdfSecurityReportCopyWithImpl<_PdfSecurityReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfSecurityReportToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfSecurityReport&&(identical(other.riskLevel, riskLevel) || other.riskLevel == riskLevel)&&(identical(other.openMode, openMode) || other.openMode == openMode)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&const DeepCollectionEquality().equals(other.findings, _findings)&&const DeepCollectionEquality().equals(other.removedItems, _removedItems)&&(identical(other.hasDigitalSignature, hasDigitalSignature) || other.hasDigitalSignature == hasDigitalSignature)&&(identical(other.isEncrypted, isEncrypted) || other.isEncrypted == isEncrypted)&&const DeepCollectionEquality().equals(other.externalUrls, _externalUrls));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,riskLevel,openMode,sha256,const DeepCollectionEquality().hash(_findings),const DeepCollectionEquality().hash(_removedItems),hasDigitalSignature,isEncrypted,const DeepCollectionEquality().hash(_externalUrls));
}

@override
String toString() {
    return 'PdfSecurityReport(riskLevel: $riskLevel, openMode: $openMode, sha256: $sha256, findings: $findings, removedItems: $removedItems, hasDigitalSignature: $hasDigitalSignature, isEncrypted: $isEncrypted, externalUrls: $externalUrls)';
}


}

/// @nodoc
abstract mixin class _$PdfSecurityReportCopyWith<$Res> implements $PdfSecurityReportCopyWith<$Res> {
  factory _$PdfSecurityReportCopyWith(_PdfSecurityReport value, $Res Function(_PdfSecurityReport) _then) = __$PdfSecurityReportCopyWithImpl;
@override @useResult
$Res call({
 RiskLevel riskLevel, PdfOpenMode openMode, String sha256, List<String> findings, List<String> removedItems, bool hasDigitalSignature, bool isEncrypted, List<String> externalUrls
});




}
/// @nodoc
class __$PdfSecurityReportCopyWithImpl<$Res>
    implements _$PdfSecurityReportCopyWith<$Res> {
  __$PdfSecurityReportCopyWithImpl(this._self, this._then);

  final _PdfSecurityReport _self;
  final $Res Function(_PdfSecurityReport) _then;

/// Create a copy of PdfSecurityReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? riskLevel = null,Object? openMode = null,Object? sha256 = null,Object? findings = null,Object? removedItems = null,Object? hasDigitalSignature = null,Object? isEncrypted = null,Object? externalUrls = null,}) {
  return _then(_PdfSecurityReport(
riskLevel: null == riskLevel ? _self.riskLevel : riskLevel // ignore: cast_nullable_to_non_nullable
as RiskLevel,openMode: null == openMode ? _self.openMode : openMode // ignore: cast_nullable_to_non_nullable
as PdfOpenMode,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,findings: null == findings ? _self._findings : findings // ignore: cast_nullable_to_non_nullable
as List<String>,removedItems: null == removedItems ? _self._removedItems : removedItems // ignore: cast_nullable_to_non_nullable
as List<String>,hasDigitalSignature: null == hasDigitalSignature ? _self.hasDigitalSignature : hasDigitalSignature // ignore: cast_nullable_to_non_nullable
as bool,isEncrypted: null == isEncrypted ? _self.isEncrypted : isEncrypted // ignore: cast_nullable_to_non_nullable
as bool,externalUrls: null == externalUrls ? _self._externalUrls : externalUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$PdfData {

 int get totalPages; int get currentPage; bool get signed; bool get needsCounterSign; String? get counterSignerAssigned; List<PdfPageContent> get pages; List<PdfAnnotationNote> get notes; List<PdfStroke> get strokes; List<PdfTextBox> get textBoxes; List<PdfStamp> get stamps; List<PdfShapeOverlay>? get shapes; List<PdfImageOverlay>? get images; List<PdfLinkAnnotation>? get links; List<PdfSignaturePlacement> get signatures;/// key: "page-sectionIdx" -> highlight colors
 Map<String, List<String>> get highlights; int? get pendingRedactions; bool? get redactionsApplied; bool? get hasBeenScanned; PdfSecurityReport? get securityReport;
/// Create a copy of PdfData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PdfDataCopyWith<PdfData> get copyWith => _$PdfDataCopyWithImpl<PdfData>(this as PdfData, _$identity);

  /// Serializes this PdfData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PdfData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PdfData&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.signed, _this.signed) || other.signed == _this.signed)&&(identical(other.needsCounterSign, _this.needsCounterSign) || other.needsCounterSign == _this.needsCounterSign)&&(identical(other.counterSignerAssigned, _this.counterSignerAssigned) || other.counterSignerAssigned == _this.counterSignerAssigned)&&const DeepCollectionEquality().equals(other.pages, _this.pages)&&const DeepCollectionEquality().equals(other.notes, _this.notes)&&const DeepCollectionEquality().equals(other.strokes, _this.strokes)&&const DeepCollectionEquality().equals(other.textBoxes, _this.textBoxes)&&const DeepCollectionEquality().equals(other.stamps, _this.stamps)&&const DeepCollectionEquality().equals(other.shapes, _this.shapes)&&const DeepCollectionEquality().equals(other.images, _this.images)&&const DeepCollectionEquality().equals(other.links, _this.links)&&const DeepCollectionEquality().equals(other.signatures, _this.signatures)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&(identical(other.pendingRedactions, _this.pendingRedactions) || other.pendingRedactions == _this.pendingRedactions)&&(identical(other.redactionsApplied, _this.redactionsApplied) || other.redactionsApplied == _this.redactionsApplied)&&(identical(other.hasBeenScanned, _this.hasBeenScanned) || other.hasBeenScanned == _this.hasBeenScanned)&&(identical(other.securityReport, _this.securityReport) || other.securityReport == _this.securityReport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PdfData;
  return Object.hashAll([runtimeType,_this.totalPages,_this.currentPage,_this.signed,_this.needsCounterSign,_this.counterSignerAssigned,const DeepCollectionEquality().hash(_this.pages),const DeepCollectionEquality().hash(_this.notes),const DeepCollectionEquality().hash(_this.strokes),const DeepCollectionEquality().hash(_this.textBoxes),const DeepCollectionEquality().hash(_this.stamps),const DeepCollectionEquality().hash(_this.shapes),const DeepCollectionEquality().hash(_this.images),const DeepCollectionEquality().hash(_this.links),const DeepCollectionEquality().hash(_this.signatures),const DeepCollectionEquality().hash(_this.highlights),_this.pendingRedactions,_this.redactionsApplied,_this.hasBeenScanned,_this.securityReport]);
}

@override
String toString() {
  final _this = this as PdfData;
  return 'PdfData(totalPages: ${_this.totalPages}, currentPage: ${_this.currentPage}, signed: ${_this.signed}, needsCounterSign: ${_this.needsCounterSign}, counterSignerAssigned: ${_this.counterSignerAssigned}, pages: ${_this.pages}, notes: ${_this.notes}, strokes: ${_this.strokes}, textBoxes: ${_this.textBoxes}, stamps: ${_this.stamps}, shapes: ${_this.shapes}, images: ${_this.images}, links: ${_this.links}, signatures: ${_this.signatures}, highlights: ${_this.highlights}, pendingRedactions: ${_this.pendingRedactions}, redactionsApplied: ${_this.redactionsApplied}, hasBeenScanned: ${_this.hasBeenScanned}, securityReport: ${_this.securityReport})';
}


}

/// @nodoc
abstract mixin class $PdfDataCopyWith<$Res>  {
  factory $PdfDataCopyWith(PdfData value, $Res Function(PdfData) _then) = _$PdfDataCopyWithImpl;
@useResult
$Res call({
 int totalPages, int currentPage, bool signed, bool needsCounterSign, String? counterSignerAssigned, List<PdfPageContent> pages, List<PdfAnnotationNote> notes, List<PdfStroke> strokes, List<PdfTextBox> textBoxes, List<PdfStamp> stamps, List<PdfShapeOverlay>? shapes, List<PdfImageOverlay>? images, List<PdfLinkAnnotation>? links, List<PdfSignaturePlacement> signatures, Map<String, List<String>> highlights, int? pendingRedactions, bool? redactionsApplied, bool? hasBeenScanned, PdfSecurityReport? securityReport
});


$PdfSecurityReportCopyWith<$Res>? get securityReport;

}
/// @nodoc
class _$PdfDataCopyWithImpl<$Res>
    implements $PdfDataCopyWith<$Res> {
  _$PdfDataCopyWithImpl(this._self, this._then);

  final PdfData _self;
  final $Res Function(PdfData) _then;

/// Create a copy of PdfData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalPages = null,Object? currentPage = null,Object? signed = null,Object? needsCounterSign = null,Object? counterSignerAssigned = freezed,Object? pages = null,Object? notes = null,Object? strokes = null,Object? textBoxes = null,Object? stamps = null,Object? shapes = freezed,Object? images = freezed,Object? links = freezed,Object? signatures = null,Object? highlights = null,Object? pendingRedactions = freezed,Object? redactionsApplied = freezed,Object? hasBeenScanned = freezed,Object? securityReport = freezed,}) {
  return _then(PdfData(
totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,signed: null == signed ? _self.signed : signed // ignore: cast_nullable_to_non_nullable
as bool,needsCounterSign: null == needsCounterSign ? _self.needsCounterSign : needsCounterSign // ignore: cast_nullable_to_non_nullable
as bool,counterSignerAssigned: freezed == counterSignerAssigned ? _self.counterSignerAssigned : counterSignerAssigned // ignore: cast_nullable_to_non_nullable
as String?,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<PdfPageContent>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<PdfAnnotationNote>,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<PdfStroke>,textBoxes: null == textBoxes ? _self.textBoxes : textBoxes // ignore: cast_nullable_to_non_nullable
as List<PdfTextBox>,stamps: null == stamps ? _self.stamps : stamps // ignore: cast_nullable_to_non_nullable
as List<PdfStamp>,shapes: freezed == shapes ? _self.shapes : shapes // ignore: cast_nullable_to_non_nullable
as List<PdfShapeOverlay>?,images: freezed == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<PdfImageOverlay>?,links: freezed == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as List<PdfLinkAnnotation>?,signatures: null == signatures ? _self.signatures : signatures // ignore: cast_nullable_to_non_nullable
as List<PdfSignaturePlacement>,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,pendingRedactions: freezed == pendingRedactions ? _self.pendingRedactions : pendingRedactions // ignore: cast_nullable_to_non_nullable
as int?,redactionsApplied: freezed == redactionsApplied ? _self.redactionsApplied : redactionsApplied // ignore: cast_nullable_to_non_nullable
as bool?,hasBeenScanned: freezed == hasBeenScanned ? _self.hasBeenScanned : hasBeenScanned // ignore: cast_nullable_to_non_nullable
as bool?,securityReport: freezed == securityReport ? _self.securityReport : securityReport // ignore: cast_nullable_to_non_nullable
as PdfSecurityReport?,
  ));
}
/// Create a copy of PdfData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PdfSecurityReportCopyWith<$Res>? get securityReport {
    if (_self.securityReport == null) {
    return null;
  }

  return $PdfSecurityReportCopyWith<$Res>(_self.securityReport!, (value) {
    return _then(_self.copyWith(securityReport: value));
  });
}
}


/// Adds pattern-matching-related methods to [PdfData].
extension PdfDataPatterns on PdfData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PdfData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PdfData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PdfData value)  $default,){
final _that = this;
switch (_that) {
case _PdfData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PdfData value)?  $default,){
final _that = this;
switch (_that) {
case _PdfData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalPages,  int currentPage,  bool signed,  bool needsCounterSign,  String? counterSignerAssigned,  List<PdfPageContent> pages,  List<PdfAnnotationNote> notes,  List<PdfStroke> strokes,  List<PdfTextBox> textBoxes,  List<PdfStamp> stamps,  List<PdfShapeOverlay>? shapes,  List<PdfImageOverlay>? images,  List<PdfLinkAnnotation>? links,  List<PdfSignaturePlacement> signatures,  Map<String, List<String>> highlights,  int? pendingRedactions,  bool? redactionsApplied,  bool? hasBeenScanned,  PdfSecurityReport? securityReport)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PdfData() when $default != null:
return $default(_that.totalPages,_that.currentPage,_that.signed,_that.needsCounterSign,_that.counterSignerAssigned,_that.pages,_that.notes,_that.strokes,_that.textBoxes,_that.stamps,_that.shapes,_that.images,_that.links,_that.signatures,_that.highlights,_that.pendingRedactions,_that.redactionsApplied,_that.hasBeenScanned,_that.securityReport);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalPages,  int currentPage,  bool signed,  bool needsCounterSign,  String? counterSignerAssigned,  List<PdfPageContent> pages,  List<PdfAnnotationNote> notes,  List<PdfStroke> strokes,  List<PdfTextBox> textBoxes,  List<PdfStamp> stamps,  List<PdfShapeOverlay>? shapes,  List<PdfImageOverlay>? images,  List<PdfLinkAnnotation>? links,  List<PdfSignaturePlacement> signatures,  Map<String, List<String>> highlights,  int? pendingRedactions,  bool? redactionsApplied,  bool? hasBeenScanned,  PdfSecurityReport? securityReport)  $default,) {final _that = this;
switch (_that) {
case _PdfData():
return $default(_that.totalPages,_that.currentPage,_that.signed,_that.needsCounterSign,_that.counterSignerAssigned,_that.pages,_that.notes,_that.strokes,_that.textBoxes,_that.stamps,_that.shapes,_that.images,_that.links,_that.signatures,_that.highlights,_that.pendingRedactions,_that.redactionsApplied,_that.hasBeenScanned,_that.securityReport);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalPages,  int currentPage,  bool signed,  bool needsCounterSign,  String? counterSignerAssigned,  List<PdfPageContent> pages,  List<PdfAnnotationNote> notes,  List<PdfStroke> strokes,  List<PdfTextBox> textBoxes,  List<PdfStamp> stamps,  List<PdfShapeOverlay>? shapes,  List<PdfImageOverlay>? images,  List<PdfLinkAnnotation>? links,  List<PdfSignaturePlacement> signatures,  Map<String, List<String>> highlights,  int? pendingRedactions,  bool? redactionsApplied,  bool? hasBeenScanned,  PdfSecurityReport? securityReport)?  $default,) {final _that = this;
switch (_that) {
case _PdfData() when $default != null:
return $default(_that.totalPages,_that.currentPage,_that.signed,_that.needsCounterSign,_that.counterSignerAssigned,_that.pages,_that.notes,_that.strokes,_that.textBoxes,_that.stamps,_that.shapes,_that.images,_that.links,_that.signatures,_that.highlights,_that.pendingRedactions,_that.redactionsApplied,_that.hasBeenScanned,_that.securityReport);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PdfData implements PdfData {
  const _PdfData({required this.totalPages, required this.currentPage, required this.signed, required this.needsCounterSign, this.counterSignerAssigned, required  List<PdfPageContent> pages,  List<PdfAnnotationNote> notes = const [],  List<PdfStroke> strokes = const [],  List<PdfTextBox> textBoxes = const [],  List<PdfStamp> stamps = const [],  List<PdfShapeOverlay>? shapes,  List<PdfImageOverlay>? images,  List<PdfLinkAnnotation>? links,  List<PdfSignaturePlacement> signatures = const [],  Map<String, List<String>> highlights = const {}, this.pendingRedactions, this.redactionsApplied, this.hasBeenScanned, this.securityReport}): _pages = pages,_notes = notes,_strokes = strokes,_textBoxes = textBoxes,_stamps = stamps,_shapes = shapes,_images = images,_links = links,_signatures = signatures,_highlights = highlights;
  factory _PdfData.fromJson(Map<String, dynamic> json) => _$PdfDataFromJson(json);

@override final  int totalPages;
@override final  int currentPage;
@override final  bool signed;
@override final  bool needsCounterSign;
@override final  String? counterSignerAssigned;
 final  List<PdfPageContent> _pages;
@override List<PdfPageContent> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}

 final  List<PdfAnnotationNote> _notes;
@override@JsonKey() List<PdfAnnotationNote> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}

 final  List<PdfStroke> _strokes;
@override@JsonKey() List<PdfStroke> get strokes {
  if (_strokes is EqualUnmodifiableListView) return _strokes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strokes);
}

 final  List<PdfTextBox> _textBoxes;
@override@JsonKey() List<PdfTextBox> get textBoxes {
  if (_textBoxes is EqualUnmodifiableListView) return _textBoxes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_textBoxes);
}

 final  List<PdfStamp> _stamps;
@override@JsonKey() List<PdfStamp> get stamps {
  if (_stamps is EqualUnmodifiableListView) return _stamps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stamps);
}

 final  List<PdfShapeOverlay>? _shapes;
@override List<PdfShapeOverlay>? get shapes {
  final value = _shapes;
  if (value == null) return null;
  if (_shapes is EqualUnmodifiableListView) return _shapes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PdfImageOverlay>? _images;
@override List<PdfImageOverlay>? get images {
  final value = _images;
  if (value == null) return null;
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PdfLinkAnnotation>? _links;
@override List<PdfLinkAnnotation>? get links {
  final value = _links;
  if (value == null) return null;
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PdfSignaturePlacement> _signatures;
@override@JsonKey() List<PdfSignaturePlacement> get signatures {
  if (_signatures is EqualUnmodifiableListView) return _signatures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_signatures);
}

/// key: "page-sectionIdx" -> highlight colors
 final  Map<String, List<String>> _highlights;
/// key: "page-sectionIdx" -> highlight colors
@override@JsonKey() Map<String, List<String>> get highlights {
  if (_highlights is EqualUnmodifiableMapView) return _highlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_highlights);
}

@override final  int? pendingRedactions;
@override final  bool? redactionsApplied;
@override final  bool? hasBeenScanned;
@override final  PdfSecurityReport? securityReport;

/// Create a copy of PdfData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PdfDataCopyWith<_PdfData> get copyWith => __$PdfDataCopyWithImpl<_PdfData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PdfDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PdfData&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.signed, signed) || other.signed == signed)&&(identical(other.needsCounterSign, needsCounterSign) || other.needsCounterSign == needsCounterSign)&&(identical(other.counterSignerAssigned, counterSignerAssigned) || other.counterSignerAssigned == counterSignerAssigned)&&const DeepCollectionEquality().equals(other.pages, _pages)&&const DeepCollectionEquality().equals(other.notes, _notes)&&const DeepCollectionEquality().equals(other.strokes, _strokes)&&const DeepCollectionEquality().equals(other.textBoxes, _textBoxes)&&const DeepCollectionEquality().equals(other.stamps, _stamps)&&const DeepCollectionEquality().equals(other.shapes, _shapes)&&const DeepCollectionEquality().equals(other.images, _images)&&const DeepCollectionEquality().equals(other.links, _links)&&const DeepCollectionEquality().equals(other.signatures, _signatures)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&(identical(other.pendingRedactions, pendingRedactions) || other.pendingRedactions == pendingRedactions)&&(identical(other.redactionsApplied, redactionsApplied) || other.redactionsApplied == redactionsApplied)&&(identical(other.hasBeenScanned, hasBeenScanned) || other.hasBeenScanned == hasBeenScanned)&&(identical(other.securityReport, securityReport) || other.securityReport == securityReport));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,totalPages,currentPage,signed,needsCounterSign,counterSignerAssigned,const DeepCollectionEquality().hash(_pages),const DeepCollectionEquality().hash(_notes),const DeepCollectionEquality().hash(_strokes),const DeepCollectionEquality().hash(_textBoxes),const DeepCollectionEquality().hash(_stamps),const DeepCollectionEquality().hash(_shapes),const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_links),const DeepCollectionEquality().hash(_signatures),const DeepCollectionEquality().hash(_highlights),pendingRedactions,redactionsApplied,hasBeenScanned,securityReport]);
}

@override
String toString() {
    return 'PdfData(totalPages: $totalPages, currentPage: $currentPage, signed: $signed, needsCounterSign: $needsCounterSign, counterSignerAssigned: $counterSignerAssigned, pages: $pages, notes: $notes, strokes: $strokes, textBoxes: $textBoxes, stamps: $stamps, shapes: $shapes, images: $images, links: $links, signatures: $signatures, highlights: $highlights, pendingRedactions: $pendingRedactions, redactionsApplied: $redactionsApplied, hasBeenScanned: $hasBeenScanned, securityReport: $securityReport)';
}


}

/// @nodoc
abstract mixin class _$PdfDataCopyWith<$Res> implements $PdfDataCopyWith<$Res> {
  factory _$PdfDataCopyWith(_PdfData value, $Res Function(_PdfData) _then) = __$PdfDataCopyWithImpl;
@override @useResult
$Res call({
 int totalPages, int currentPage, bool signed, bool needsCounterSign, String? counterSignerAssigned, List<PdfPageContent> pages, List<PdfAnnotationNote> notes, List<PdfStroke> strokes, List<PdfTextBox> textBoxes, List<PdfStamp> stamps, List<PdfShapeOverlay>? shapes, List<PdfImageOverlay>? images, List<PdfLinkAnnotation>? links, List<PdfSignaturePlacement> signatures, Map<String, List<String>> highlights, int? pendingRedactions, bool? redactionsApplied, bool? hasBeenScanned, PdfSecurityReport? securityReport
});


@override $PdfSecurityReportCopyWith<$Res>? get securityReport;

}
/// @nodoc
class __$PdfDataCopyWithImpl<$Res>
    implements _$PdfDataCopyWith<$Res> {
  __$PdfDataCopyWithImpl(this._self, this._then);

  final _PdfData _self;
  final $Res Function(_PdfData) _then;

/// Create a copy of PdfData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalPages = null,Object? currentPage = null,Object? signed = null,Object? needsCounterSign = null,Object? counterSignerAssigned = freezed,Object? pages = null,Object? notes = null,Object? strokes = null,Object? textBoxes = null,Object? stamps = null,Object? shapes = freezed,Object? images = freezed,Object? links = freezed,Object? signatures = null,Object? highlights = null,Object? pendingRedactions = freezed,Object? redactionsApplied = freezed,Object? hasBeenScanned = freezed,Object? securityReport = freezed,}) {
  return _then(_PdfData(
totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,signed: null == signed ? _self.signed : signed // ignore: cast_nullable_to_non_nullable
as bool,needsCounterSign: null == needsCounterSign ? _self.needsCounterSign : needsCounterSign // ignore: cast_nullable_to_non_nullable
as bool,counterSignerAssigned: freezed == counterSignerAssigned ? _self.counterSignerAssigned : counterSignerAssigned // ignore: cast_nullable_to_non_nullable
as String?,pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<PdfPageContent>,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<PdfAnnotationNote>,strokes: null == strokes ? _self._strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<PdfStroke>,textBoxes: null == textBoxes ? _self._textBoxes : textBoxes // ignore: cast_nullable_to_non_nullable
as List<PdfTextBox>,stamps: null == stamps ? _self._stamps : stamps // ignore: cast_nullable_to_non_nullable
as List<PdfStamp>,shapes: freezed == shapes ? _self._shapes : shapes // ignore: cast_nullable_to_non_nullable
as List<PdfShapeOverlay>?,images: freezed == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<PdfImageOverlay>?,links: freezed == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<PdfLinkAnnotation>?,signatures: null == signatures ? _self._signatures : signatures // ignore: cast_nullable_to_non_nullable
as List<PdfSignaturePlacement>,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,pendingRedactions: freezed == pendingRedactions ? _self.pendingRedactions : pendingRedactions // ignore: cast_nullable_to_non_nullable
as int?,redactionsApplied: freezed == redactionsApplied ? _self.redactionsApplied : redactionsApplied // ignore: cast_nullable_to_non_nullable
as bool?,hasBeenScanned: freezed == hasBeenScanned ? _self.hasBeenScanned : hasBeenScanned // ignore: cast_nullable_to_non_nullable
as bool?,securityReport: freezed == securityReport ? _self.securityReport : securityReport // ignore: cast_nullable_to_non_nullable
as PdfSecurityReport?,
  ));
}

/// Create a copy of PdfData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PdfSecurityReportCopyWith<$Res>? get securityReport {
    if (_self.securityReport == null) {
    return null;
  }

  return $PdfSecurityReportCopyWith<$Res>(_self.securityReport!, (value) {
    return _then(_self.copyWith(securityReport: value));
  });
}
}

// dart format on
