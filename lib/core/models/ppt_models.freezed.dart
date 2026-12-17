// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ppt_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SlideMetric {

 String get label; String get value; String get delta; bool? get accent; double? get scale;
/// Create a copy of SlideMetric
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SlideMetricCopyWith<SlideMetric> get copyWith => _$SlideMetricCopyWithImpl<SlideMetric>(this as SlideMetric, _$identity);

  /// Serializes this SlideMetric to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SlideMetric;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SlideMetric&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.delta, _this.delta) || other.delta == _this.delta)&&(identical(other.accent, _this.accent) || other.accent == _this.accent)&&(identical(other.scale, _this.scale) || other.scale == _this.scale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SlideMetric;
  return Object.hash(runtimeType,_this.label,_this.value,_this.delta,_this.accent,_this.scale);
}

@override
String toString() {
  final _this = this as SlideMetric;
  return 'SlideMetric(label: ${_this.label}, value: ${_this.value}, delta: ${_this.delta}, accent: ${_this.accent}, scale: ${_this.scale})';
}


}

/// @nodoc
abstract mixin class $SlideMetricCopyWith<$Res>  {
  factory $SlideMetricCopyWith(SlideMetric value, $Res Function(SlideMetric) _then) = _$SlideMetricCopyWithImpl;
@useResult
$Res call({
 String label, String value, String delta, bool? accent, double? scale
});




}
/// @nodoc
class _$SlideMetricCopyWithImpl<$Res>
    implements $SlideMetricCopyWith<$Res> {
  _$SlideMetricCopyWithImpl(this._self, this._then);

  final SlideMetric _self;
  final $Res Function(SlideMetric) _then;

/// Create a copy of SlideMetric
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,Object? delta = null,Object? accent = freezed,Object? scale = freezed,}) {
  return _then(SlideMetric(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,delta: null == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as String,accent: freezed == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as bool?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [SlideMetric].
extension SlideMetricPatterns on SlideMetric {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SlideMetric value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SlideMetric() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SlideMetric value)  $default,){
final _that = this;
switch (_that) {
case _SlideMetric():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SlideMetric value)?  $default,){
final _that = this;
switch (_that) {
case _SlideMetric() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String value,  String delta,  bool? accent,  double? scale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SlideMetric() when $default != null:
return $default(_that.label,_that.value,_that.delta,_that.accent,_that.scale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String value,  String delta,  bool? accent,  double? scale)  $default,) {final _that = this;
switch (_that) {
case _SlideMetric():
return $default(_that.label,_that.value,_that.delta,_that.accent,_that.scale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String value,  String delta,  bool? accent,  double? scale)?  $default,) {final _that = this;
switch (_that) {
case _SlideMetric() when $default != null:
return $default(_that.label,_that.value,_that.delta,_that.accent,_that.scale);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SlideMetric implements SlideMetric {
  const _SlideMetric({required this.label, required this.value, required this.delta, this.accent, this.scale});
  factory _SlideMetric.fromJson(Map<String, dynamic> json) => _$SlideMetricFromJson(json);

@override final  String label;
@override final  String value;
@override final  String delta;
@override final  bool? accent;
@override final  double? scale;

/// Create a copy of SlideMetric
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SlideMetricCopyWith<_SlideMetric> get copyWith => __$SlideMetricCopyWithImpl<_SlideMetric>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SlideMetricToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SlideMetric&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.delta, delta) || other.delta == delta)&&(identical(other.accent, accent) || other.accent == accent)&&(identical(other.scale, scale) || other.scale == scale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,value,delta,accent,scale);
}

@override
String toString() {
    return 'SlideMetric(label: $label, value: $value, delta: $delta, accent: $accent, scale: $scale)';
}


}

/// @nodoc
abstract mixin class _$SlideMetricCopyWith<$Res> implements $SlideMetricCopyWith<$Res> {
  factory _$SlideMetricCopyWith(_SlideMetric value, $Res Function(_SlideMetric) _then) = __$SlideMetricCopyWithImpl;
@override @useResult
$Res call({
 String label, String value, String delta, bool? accent, double? scale
});




}
/// @nodoc
class __$SlideMetricCopyWithImpl<$Res>
    implements _$SlideMetricCopyWith<$Res> {
  __$SlideMetricCopyWithImpl(this._self, this._then);

  final _SlideMetric _self;
  final $Res Function(_SlideMetric) _then;

/// Create a copy of SlideMetric
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? value = null,Object? delta = null,Object? accent = freezed,Object? scale = freezed,}) {
  return _then(_SlideMetric(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,delta: null == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as String,accent: freezed == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as bool?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$SlideOverlayElement {

 String get id; SlideOverlayKind get kind; double get x; double get y; double get widthPct; double? get heightPct; double? get scale; double? get rotationDeg; String get color; String? get fillColor; String? get text; String? get imageDataUrl;
/// Create a copy of SlideOverlayElement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SlideOverlayElementCopyWith<SlideOverlayElement> get copyWith => _$SlideOverlayElementCopyWithImpl<SlideOverlayElement>(this as SlideOverlayElement, _$identity);

  /// Serializes this SlideOverlayElement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SlideOverlayElement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SlideOverlayElement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.widthPct, _this.widthPct) || other.widthPct == _this.widthPct)&&(identical(other.heightPct, _this.heightPct) || other.heightPct == _this.heightPct)&&(identical(other.scale, _this.scale) || other.scale == _this.scale)&&(identical(other.rotationDeg, _this.rotationDeg) || other.rotationDeg == _this.rotationDeg)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.fillColor, _this.fillColor) || other.fillColor == _this.fillColor)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.imageDataUrl, _this.imageDataUrl) || other.imageDataUrl == _this.imageDataUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SlideOverlayElement;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.x,_this.y,_this.widthPct,_this.heightPct,_this.scale,_this.rotationDeg,_this.color,_this.fillColor,_this.text,_this.imageDataUrl);
}

@override
String toString() {
  final _this = this as SlideOverlayElement;
  return 'SlideOverlayElement(id: ${_this.id}, kind: ${_this.kind}, x: ${_this.x}, y: ${_this.y}, widthPct: ${_this.widthPct}, heightPct: ${_this.heightPct}, scale: ${_this.scale}, rotationDeg: ${_this.rotationDeg}, color: ${_this.color}, fillColor: ${_this.fillColor}, text: ${_this.text}, imageDataUrl: ${_this.imageDataUrl})';
}


}

/// @nodoc
abstract mixin class $SlideOverlayElementCopyWith<$Res>  {
  factory $SlideOverlayElementCopyWith(SlideOverlayElement value, $Res Function(SlideOverlayElement) _then) = _$SlideOverlayElementCopyWithImpl;
@useResult
$Res call({
 String id, SlideOverlayKind kind, double x, double y, double widthPct, double? heightPct, double? scale, double? rotationDeg, String color, String? fillColor, String? text, String? imageDataUrl
});




}
/// @nodoc
class _$SlideOverlayElementCopyWithImpl<$Res>
    implements $SlideOverlayElementCopyWith<$Res> {
  _$SlideOverlayElementCopyWithImpl(this._self, this._then);

  final SlideOverlayElement _self;
  final $Res Function(SlideOverlayElement) _then;

/// Create a copy of SlideOverlayElement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? x = null,Object? y = null,Object? widthPct = null,Object? heightPct = freezed,Object? scale = freezed,Object? rotationDeg = freezed,Object? color = null,Object? fillColor = freezed,Object? text = freezed,Object? imageDataUrl = freezed,}) {
  return _then(SlideOverlayElement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SlideOverlayKind,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,widthPct: null == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double,heightPct: freezed == heightPct ? _self.heightPct : heightPct // ignore: cast_nullable_to_non_nullable
as double?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,fillColor: freezed == fillColor ? _self.fillColor : fillColor // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,imageDataUrl: freezed == imageDataUrl ? _self.imageDataUrl : imageDataUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SlideOverlayElement].
extension SlideOverlayElementPatterns on SlideOverlayElement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SlideOverlayElement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SlideOverlayElement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SlideOverlayElement value)  $default,){
final _that = this;
switch (_that) {
case _SlideOverlayElement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SlideOverlayElement value)?  $default,){
final _that = this;
switch (_that) {
case _SlideOverlayElement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  SlideOverlayKind kind,  double x,  double y,  double widthPct,  double? heightPct,  double? scale,  double? rotationDeg,  String color,  String? fillColor,  String? text,  String? imageDataUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SlideOverlayElement() when $default != null:
return $default(_that.id,_that.kind,_that.x,_that.y,_that.widthPct,_that.heightPct,_that.scale,_that.rotationDeg,_that.color,_that.fillColor,_that.text,_that.imageDataUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  SlideOverlayKind kind,  double x,  double y,  double widthPct,  double? heightPct,  double? scale,  double? rotationDeg,  String color,  String? fillColor,  String? text,  String? imageDataUrl)  $default,) {final _that = this;
switch (_that) {
case _SlideOverlayElement():
return $default(_that.id,_that.kind,_that.x,_that.y,_that.widthPct,_that.heightPct,_that.scale,_that.rotationDeg,_that.color,_that.fillColor,_that.text,_that.imageDataUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  SlideOverlayKind kind,  double x,  double y,  double widthPct,  double? heightPct,  double? scale,  double? rotationDeg,  String color,  String? fillColor,  String? text,  String? imageDataUrl)?  $default,) {final _that = this;
switch (_that) {
case _SlideOverlayElement() when $default != null:
return $default(_that.id,_that.kind,_that.x,_that.y,_that.widthPct,_that.heightPct,_that.scale,_that.rotationDeg,_that.color,_that.fillColor,_that.text,_that.imageDataUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SlideOverlayElement implements SlideOverlayElement {
  const _SlideOverlayElement({required this.id, required this.kind, required this.x, required this.y, required this.widthPct, this.heightPct, this.scale, this.rotationDeg, required this.color, this.fillColor, this.text, this.imageDataUrl});
  factory _SlideOverlayElement.fromJson(Map<String, dynamic> json) => _$SlideOverlayElementFromJson(json);

@override final  String id;
@override final  SlideOverlayKind kind;
@override final  double x;
@override final  double y;
@override final  double widthPct;
@override final  double? heightPct;
@override final  double? scale;
@override final  double? rotationDeg;
@override final  String color;
@override final  String? fillColor;
@override final  String? text;
@override final  String? imageDataUrl;

/// Create a copy of SlideOverlayElement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SlideOverlayElementCopyWith<_SlideOverlayElement> get copyWith => __$SlideOverlayElementCopyWithImpl<_SlideOverlayElement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SlideOverlayElementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SlideOverlayElement&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.widthPct, widthPct) || other.widthPct == widthPct)&&(identical(other.heightPct, heightPct) || other.heightPct == heightPct)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.rotationDeg, rotationDeg) || other.rotationDeg == rotationDeg)&&(identical(other.color, color) || other.color == color)&&(identical(other.fillColor, fillColor) || other.fillColor == fillColor)&&(identical(other.text, text) || other.text == text)&&(identical(other.imageDataUrl, imageDataUrl) || other.imageDataUrl == imageDataUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,x,y,widthPct,heightPct,scale,rotationDeg,color,fillColor,text,imageDataUrl);
}

@override
String toString() {
    return 'SlideOverlayElement(id: $id, kind: $kind, x: $x, y: $y, widthPct: $widthPct, heightPct: $heightPct, scale: $scale, rotationDeg: $rotationDeg, color: $color, fillColor: $fillColor, text: $text, imageDataUrl: $imageDataUrl)';
}


}

/// @nodoc
abstract mixin class _$SlideOverlayElementCopyWith<$Res> implements $SlideOverlayElementCopyWith<$Res> {
  factory _$SlideOverlayElementCopyWith(_SlideOverlayElement value, $Res Function(_SlideOverlayElement) _then) = __$SlideOverlayElementCopyWithImpl;
@override @useResult
$Res call({
 String id, SlideOverlayKind kind, double x, double y, double widthPct, double? heightPct, double? scale, double? rotationDeg, String color, String? fillColor, String? text, String? imageDataUrl
});




}
/// @nodoc
class __$SlideOverlayElementCopyWithImpl<$Res>
    implements _$SlideOverlayElementCopyWith<$Res> {
  __$SlideOverlayElementCopyWithImpl(this._self, this._then);

  final _SlideOverlayElement _self;
  final $Res Function(_SlideOverlayElement) _then;

/// Create a copy of SlideOverlayElement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? x = null,Object? y = null,Object? widthPct = null,Object? heightPct = freezed,Object? scale = freezed,Object? rotationDeg = freezed,Object? color = null,Object? fillColor = freezed,Object? text = freezed,Object? imageDataUrl = freezed,}) {
  return _then(_SlideOverlayElement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SlideOverlayKind,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,widthPct: null == widthPct ? _self.widthPct : widthPct // ignore: cast_nullable_to_non_nullable
as double,heightPct: freezed == heightPct ? _self.heightPct : heightPct // ignore: cast_nullable_to_non_nullable
as double?,scale: freezed == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double?,rotationDeg: freezed == rotationDeg ? _self.rotationDeg : rotationDeg // ignore: cast_nullable_to_non_nullable
as double?,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,fillColor: freezed == fillColor ? _self.fillColor : fillColor // ignore: cast_nullable_to_non_nullable
as String?,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,imageDataUrl: freezed == imageDataUrl ? _self.imageDataUrl : imageDataUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PresentationSlide {

 String get id; int get slideNumber; SlideLayoutKind? get layout; String get kicker; String get title; String? get subtitle; List<String>? get bullets; List<String>? get secondaryBullets; List<SlideMetric>? get metrics; List<SlideOverlayElement>? get shapes; String get footerLeft; String get footerRight; String get speakerNotes; SlideThemeVariant get themeVariant; double? get titleScale; double? get bodyScale;
/// Create a copy of PresentationSlide
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PresentationSlideCopyWith<PresentationSlide> get copyWith => _$PresentationSlideCopyWithImpl<PresentationSlide>(this as PresentationSlide, _$identity);

  /// Serializes this PresentationSlide to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PresentationSlide;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PresentationSlide&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slideNumber, _this.slideNumber) || other.slideNumber == _this.slideNumber)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.kicker, _this.kicker) || other.kicker == _this.kicker)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&const DeepCollectionEquality().equals(other.bullets, _this.bullets)&&const DeepCollectionEquality().equals(other.secondaryBullets, _this.secondaryBullets)&&const DeepCollectionEquality().equals(other.metrics, _this.metrics)&&const DeepCollectionEquality().equals(other.shapes, _this.shapes)&&(identical(other.footerLeft, _this.footerLeft) || other.footerLeft == _this.footerLeft)&&(identical(other.footerRight, _this.footerRight) || other.footerRight == _this.footerRight)&&(identical(other.speakerNotes, _this.speakerNotes) || other.speakerNotes == _this.speakerNotes)&&(identical(other.themeVariant, _this.themeVariant) || other.themeVariant == _this.themeVariant)&&(identical(other.titleScale, _this.titleScale) || other.titleScale == _this.titleScale)&&(identical(other.bodyScale, _this.bodyScale) || other.bodyScale == _this.bodyScale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PresentationSlide;
  return Object.hash(runtimeType,_this.id,_this.slideNumber,_this.layout,_this.kicker,_this.title,_this.subtitle,const DeepCollectionEquality().hash(_this.bullets),const DeepCollectionEquality().hash(_this.secondaryBullets),const DeepCollectionEquality().hash(_this.metrics),const DeepCollectionEquality().hash(_this.shapes),_this.footerLeft,_this.footerRight,_this.speakerNotes,_this.themeVariant,_this.titleScale,_this.bodyScale);
}

@override
String toString() {
  final _this = this as PresentationSlide;
  return 'PresentationSlide(id: ${_this.id}, slideNumber: ${_this.slideNumber}, layout: ${_this.layout}, kicker: ${_this.kicker}, title: ${_this.title}, subtitle: ${_this.subtitle}, bullets: ${_this.bullets}, secondaryBullets: ${_this.secondaryBullets}, metrics: ${_this.metrics}, shapes: ${_this.shapes}, footerLeft: ${_this.footerLeft}, footerRight: ${_this.footerRight}, speakerNotes: ${_this.speakerNotes}, themeVariant: ${_this.themeVariant}, titleScale: ${_this.titleScale}, bodyScale: ${_this.bodyScale})';
}


}

/// @nodoc
abstract mixin class $PresentationSlideCopyWith<$Res>  {
  factory $PresentationSlideCopyWith(PresentationSlide value, $Res Function(PresentationSlide) _then) = _$PresentationSlideCopyWithImpl;
@useResult
$Res call({
 String id, int slideNumber, SlideLayoutKind? layout, String kicker, String title, String? subtitle, List<String>? bullets, List<String>? secondaryBullets, List<SlideMetric>? metrics, List<SlideOverlayElement>? shapes, String footerLeft, String footerRight, String speakerNotes, SlideThemeVariant themeVariant, double? titleScale, double? bodyScale
});




}
/// @nodoc
class _$PresentationSlideCopyWithImpl<$Res>
    implements $PresentationSlideCopyWith<$Res> {
  _$PresentationSlideCopyWithImpl(this._self, this._then);

  final PresentationSlide _self;
  final $Res Function(PresentationSlide) _then;

/// Create a copy of PresentationSlide
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slideNumber = null,Object? layout = freezed,Object? kicker = null,Object? title = null,Object? subtitle = freezed,Object? bullets = freezed,Object? secondaryBullets = freezed,Object? metrics = freezed,Object? shapes = freezed,Object? footerLeft = null,Object? footerRight = null,Object? speakerNotes = null,Object? themeVariant = null,Object? titleScale = freezed,Object? bodyScale = freezed,}) {
  return _then(PresentationSlide(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slideNumber: null == slideNumber ? _self.slideNumber : slideNumber // ignore: cast_nullable_to_non_nullable
as int,layout: freezed == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as SlideLayoutKind?,kicker: null == kicker ? _self.kicker : kicker // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,bullets: freezed == bullets ? _self.bullets : bullets // ignore: cast_nullable_to_non_nullable
as List<String>?,secondaryBullets: freezed == secondaryBullets ? _self.secondaryBullets : secondaryBullets // ignore: cast_nullable_to_non_nullable
as List<String>?,metrics: freezed == metrics ? _self.metrics : metrics // ignore: cast_nullable_to_non_nullable
as List<SlideMetric>?,shapes: freezed == shapes ? _self.shapes : shapes // ignore: cast_nullable_to_non_nullable
as List<SlideOverlayElement>?,footerLeft: null == footerLeft ? _self.footerLeft : footerLeft // ignore: cast_nullable_to_non_nullable
as String,footerRight: null == footerRight ? _self.footerRight : footerRight // ignore: cast_nullable_to_non_nullable
as String,speakerNotes: null == speakerNotes ? _self.speakerNotes : speakerNotes // ignore: cast_nullable_to_non_nullable
as String,themeVariant: null == themeVariant ? _self.themeVariant : themeVariant // ignore: cast_nullable_to_non_nullable
as SlideThemeVariant,titleScale: freezed == titleScale ? _self.titleScale : titleScale // ignore: cast_nullable_to_non_nullable
as double?,bodyScale: freezed == bodyScale ? _self.bodyScale : bodyScale // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PresentationSlide].
extension PresentationSlidePatterns on PresentationSlide {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PresentationSlide value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PresentationSlide() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PresentationSlide value)  $default,){
final _that = this;
switch (_that) {
case _PresentationSlide():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PresentationSlide value)?  $default,){
final _that = this;
switch (_that) {
case _PresentationSlide() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int slideNumber,  SlideLayoutKind? layout,  String kicker,  String title,  String? subtitle,  List<String>? bullets,  List<String>? secondaryBullets,  List<SlideMetric>? metrics,  List<SlideOverlayElement>? shapes,  String footerLeft,  String footerRight,  String speakerNotes,  SlideThemeVariant themeVariant,  double? titleScale,  double? bodyScale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PresentationSlide() when $default != null:
return $default(_that.id,_that.slideNumber,_that.layout,_that.kicker,_that.title,_that.subtitle,_that.bullets,_that.secondaryBullets,_that.metrics,_that.shapes,_that.footerLeft,_that.footerRight,_that.speakerNotes,_that.themeVariant,_that.titleScale,_that.bodyScale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int slideNumber,  SlideLayoutKind? layout,  String kicker,  String title,  String? subtitle,  List<String>? bullets,  List<String>? secondaryBullets,  List<SlideMetric>? metrics,  List<SlideOverlayElement>? shapes,  String footerLeft,  String footerRight,  String speakerNotes,  SlideThemeVariant themeVariant,  double? titleScale,  double? bodyScale)  $default,) {final _that = this;
switch (_that) {
case _PresentationSlide():
return $default(_that.id,_that.slideNumber,_that.layout,_that.kicker,_that.title,_that.subtitle,_that.bullets,_that.secondaryBullets,_that.metrics,_that.shapes,_that.footerLeft,_that.footerRight,_that.speakerNotes,_that.themeVariant,_that.titleScale,_that.bodyScale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int slideNumber,  SlideLayoutKind? layout,  String kicker,  String title,  String? subtitle,  List<String>? bullets,  List<String>? secondaryBullets,  List<SlideMetric>? metrics,  List<SlideOverlayElement>? shapes,  String footerLeft,  String footerRight,  String speakerNotes,  SlideThemeVariant themeVariant,  double? titleScale,  double? bodyScale)?  $default,) {final _that = this;
switch (_that) {
case _PresentationSlide() when $default != null:
return $default(_that.id,_that.slideNumber,_that.layout,_that.kicker,_that.title,_that.subtitle,_that.bullets,_that.secondaryBullets,_that.metrics,_that.shapes,_that.footerLeft,_that.footerRight,_that.speakerNotes,_that.themeVariant,_that.titleScale,_that.bodyScale);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PresentationSlide implements PresentationSlide {
  const _PresentationSlide({required this.id, required this.slideNumber, this.layout, required this.kicker, required this.title, this.subtitle,  List<String>? bullets,  List<String>? secondaryBullets,  List<SlideMetric>? metrics,  List<SlideOverlayElement>? shapes, required this.footerLeft, required this.footerRight, required this.speakerNotes, required this.themeVariant, this.titleScale, this.bodyScale}): _bullets = bullets,_secondaryBullets = secondaryBullets,_metrics = metrics,_shapes = shapes;
  factory _PresentationSlide.fromJson(Map<String, dynamic> json) => _$PresentationSlideFromJson(json);

@override final  String id;
@override final  int slideNumber;
@override final  SlideLayoutKind? layout;
@override final  String kicker;
@override final  String title;
@override final  String? subtitle;
 final  List<String>? _bullets;
@override List<String>? get bullets {
  final value = _bullets;
  if (value == null) return null;
  if (_bullets is EqualUnmodifiableListView) return _bullets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _secondaryBullets;
@override List<String>? get secondaryBullets {
  final value = _secondaryBullets;
  if (value == null) return null;
  if (_secondaryBullets is EqualUnmodifiableListView) return _secondaryBullets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<SlideMetric>? _metrics;
@override List<SlideMetric>? get metrics {
  final value = _metrics;
  if (value == null) return null;
  if (_metrics is EqualUnmodifiableListView) return _metrics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<SlideOverlayElement>? _shapes;
@override List<SlideOverlayElement>? get shapes {
  final value = _shapes;
  if (value == null) return null;
  if (_shapes is EqualUnmodifiableListView) return _shapes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String footerLeft;
@override final  String footerRight;
@override final  String speakerNotes;
@override final  SlideThemeVariant themeVariant;
@override final  double? titleScale;
@override final  double? bodyScale;

/// Create a copy of PresentationSlide
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PresentationSlideCopyWith<_PresentationSlide> get copyWith => __$PresentationSlideCopyWithImpl<_PresentationSlide>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PresentationSlideToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PresentationSlide&&(identical(other.id, id) || other.id == id)&&(identical(other.slideNumber, slideNumber) || other.slideNumber == slideNumber)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.kicker, kicker) || other.kicker == kicker)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&const DeepCollectionEquality().equals(other.bullets, _bullets)&&const DeepCollectionEquality().equals(other.secondaryBullets, _secondaryBullets)&&const DeepCollectionEquality().equals(other.metrics, _metrics)&&const DeepCollectionEquality().equals(other.shapes, _shapes)&&(identical(other.footerLeft, footerLeft) || other.footerLeft == footerLeft)&&(identical(other.footerRight, footerRight) || other.footerRight == footerRight)&&(identical(other.speakerNotes, speakerNotes) || other.speakerNotes == speakerNotes)&&(identical(other.themeVariant, themeVariant) || other.themeVariant == themeVariant)&&(identical(other.titleScale, titleScale) || other.titleScale == titleScale)&&(identical(other.bodyScale, bodyScale) || other.bodyScale == bodyScale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slideNumber,layout,kicker,title,subtitle,const DeepCollectionEquality().hash(_bullets),const DeepCollectionEquality().hash(_secondaryBullets),const DeepCollectionEquality().hash(_metrics),const DeepCollectionEquality().hash(_shapes),footerLeft,footerRight,speakerNotes,themeVariant,titleScale,bodyScale);
}

@override
String toString() {
    return 'PresentationSlide(id: $id, slideNumber: $slideNumber, layout: $layout, kicker: $kicker, title: $title, subtitle: $subtitle, bullets: $bullets, secondaryBullets: $secondaryBullets, metrics: $metrics, shapes: $shapes, footerLeft: $footerLeft, footerRight: $footerRight, speakerNotes: $speakerNotes, themeVariant: $themeVariant, titleScale: $titleScale, bodyScale: $bodyScale)';
}


}

/// @nodoc
abstract mixin class _$PresentationSlideCopyWith<$Res> implements $PresentationSlideCopyWith<$Res> {
  factory _$PresentationSlideCopyWith(_PresentationSlide value, $Res Function(_PresentationSlide) _then) = __$PresentationSlideCopyWithImpl;
@override @useResult
$Res call({
 String id, int slideNumber, SlideLayoutKind? layout, String kicker, String title, String? subtitle, List<String>? bullets, List<String>? secondaryBullets, List<SlideMetric>? metrics, List<SlideOverlayElement>? shapes, String footerLeft, String footerRight, String speakerNotes, SlideThemeVariant themeVariant, double? titleScale, double? bodyScale
});




}
/// @nodoc
class __$PresentationSlideCopyWithImpl<$Res>
    implements _$PresentationSlideCopyWith<$Res> {
  __$PresentationSlideCopyWithImpl(this._self, this._then);

  final _PresentationSlide _self;
  final $Res Function(_PresentationSlide) _then;

/// Create a copy of PresentationSlide
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slideNumber = null,Object? layout = freezed,Object? kicker = null,Object? title = null,Object? subtitle = freezed,Object? bullets = freezed,Object? secondaryBullets = freezed,Object? metrics = freezed,Object? shapes = freezed,Object? footerLeft = null,Object? footerRight = null,Object? speakerNotes = null,Object? themeVariant = null,Object? titleScale = freezed,Object? bodyScale = freezed,}) {
  return _then(_PresentationSlide(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slideNumber: null == slideNumber ? _self.slideNumber : slideNumber // ignore: cast_nullable_to_non_nullable
as int,layout: freezed == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as SlideLayoutKind?,kicker: null == kicker ? _self.kicker : kicker // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,bullets: freezed == bullets ? _self._bullets : bullets // ignore: cast_nullable_to_non_nullable
as List<String>?,secondaryBullets: freezed == secondaryBullets ? _self._secondaryBullets : secondaryBullets // ignore: cast_nullable_to_non_nullable
as List<String>?,metrics: freezed == metrics ? _self._metrics : metrics // ignore: cast_nullable_to_non_nullable
as List<SlideMetric>?,shapes: freezed == shapes ? _self._shapes : shapes // ignore: cast_nullable_to_non_nullable
as List<SlideOverlayElement>?,footerLeft: null == footerLeft ? _self.footerLeft : footerLeft // ignore: cast_nullable_to_non_nullable
as String,footerRight: null == footerRight ? _self.footerRight : footerRight // ignore: cast_nullable_to_non_nullable
as String,speakerNotes: null == speakerNotes ? _self.speakerNotes : speakerNotes // ignore: cast_nullable_to_non_nullable
as String,themeVariant: null == themeVariant ? _self.themeVariant : themeVariant // ignore: cast_nullable_to_non_nullable
as SlideThemeVariant,titleScale: freezed == titleScale ? _self.titleScale : titleScale // ignore: cast_nullable_to_non_nullable
as double?,bodyScale: freezed == bodyScale ? _self.bodyScale : bodyScale // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$InkStroke {

 String get color; List<PdfPoint> get points;
/// Create a copy of InkStroke
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InkStrokeCopyWith<InkStroke> get copyWith => _$InkStrokeCopyWithImpl<InkStroke>(this as InkStroke, _$identity);

  /// Serializes this InkStroke to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InkStroke;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InkStroke&&(identical(other.color, _this.color) || other.color == _this.color)&&const DeepCollectionEquality().equals(other.points, _this.points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InkStroke;
  return Object.hash(runtimeType,_this.color,const DeepCollectionEquality().hash(_this.points));
}

@override
String toString() {
  final _this = this as InkStroke;
  return 'InkStroke(color: ${_this.color}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $InkStrokeCopyWith<$Res>  {
  factory $InkStrokeCopyWith(InkStroke value, $Res Function(InkStroke) _then) = _$InkStrokeCopyWithImpl;
@useResult
$Res call({
 String color, List<PdfPoint> points
});




}
/// @nodoc
class _$InkStrokeCopyWithImpl<$Res>
    implements $InkStrokeCopyWith<$Res> {
  _$InkStrokeCopyWithImpl(this._self, this._then);

  final InkStroke _self;
  final $Res Function(InkStroke) _then;

/// Create a copy of InkStroke
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? color = null,Object? points = null,}) {
  return _then(InkStroke(
color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<PdfPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [InkStroke].
extension InkStrokePatterns on InkStroke {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InkStroke value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InkStroke() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InkStroke value)  $default,){
final _that = this;
switch (_that) {
case _InkStroke():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InkStroke value)?  $default,){
final _that = this;
switch (_that) {
case _InkStroke() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String color,  List<PdfPoint> points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InkStroke() when $default != null:
return $default(_that.color,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String color,  List<PdfPoint> points)  $default,) {final _that = this;
switch (_that) {
case _InkStroke():
return $default(_that.color,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String color,  List<PdfPoint> points)?  $default,) {final _that = this;
switch (_that) {
case _InkStroke() when $default != null:
return $default(_that.color,_that.points);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InkStroke implements InkStroke {
  const _InkStroke({required this.color, required  List<PdfPoint> points}): _points = points;
  factory _InkStroke.fromJson(Map<String, dynamic> json) => _$InkStrokeFromJson(json);

@override final  String color;
 final  List<PdfPoint> _points;
@override List<PdfPoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}


/// Create a copy of InkStroke
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InkStrokeCopyWith<_InkStroke> get copyWith => __$InkStrokeCopyWithImpl<_InkStroke>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InkStrokeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InkStroke&&(identical(other.color, color) || other.color == color)&&const DeepCollectionEquality().equals(other.points, _points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,color,const DeepCollectionEquality().hash(_points));
}

@override
String toString() {
    return 'InkStroke(color: $color, points: $points)';
}


}

/// @nodoc
abstract mixin class _$InkStrokeCopyWith<$Res> implements $InkStrokeCopyWith<$Res> {
  factory _$InkStrokeCopyWith(_InkStroke value, $Res Function(_InkStroke) _then) = __$InkStrokeCopyWithImpl;
@override @useResult
$Res call({
 String color, List<PdfPoint> points
});




}
/// @nodoc
class __$InkStrokeCopyWithImpl<$Res>
    implements _$InkStrokeCopyWith<$Res> {
  __$InkStrokeCopyWithImpl(this._self, this._then);

  final _InkStroke _self;
  final $Res Function(_InkStroke) _then;

/// Create a copy of InkStroke
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? color = null,Object? points = null,}) {
  return _then(_InkStroke(
color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<PdfPoint>,
  ));
}


}


/// @nodoc
mixin _$PptData {

 String get themeName; String get aspectRatio; int get currentSlide; List<PresentationSlide> get slides;/// key: slide index (JSON numbers stringify to "0", "1", …)
 Map<String, List<InkStroke>> get inkStrokes;
/// Create a copy of PptData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PptDataCopyWith<PptData> get copyWith => _$PptDataCopyWithImpl<PptData>(this as PptData, _$identity);

  /// Serializes this PptData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PptData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PptData&&(identical(other.themeName, _this.themeName) || other.themeName == _this.themeName)&&(identical(other.aspectRatio, _this.aspectRatio) || other.aspectRatio == _this.aspectRatio)&&(identical(other.currentSlide, _this.currentSlide) || other.currentSlide == _this.currentSlide)&&const DeepCollectionEquality().equals(other.slides, _this.slides)&&const DeepCollectionEquality().equals(other.inkStrokes, _this.inkStrokes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PptData;
  return Object.hash(runtimeType,_this.themeName,_this.aspectRatio,_this.currentSlide,const DeepCollectionEquality().hash(_this.slides),const DeepCollectionEquality().hash(_this.inkStrokes));
}

@override
String toString() {
  final _this = this as PptData;
  return 'PptData(themeName: ${_this.themeName}, aspectRatio: ${_this.aspectRatio}, currentSlide: ${_this.currentSlide}, slides: ${_this.slides}, inkStrokes: ${_this.inkStrokes})';
}


}

/// @nodoc
abstract mixin class $PptDataCopyWith<$Res>  {
  factory $PptDataCopyWith(PptData value, $Res Function(PptData) _then) = _$PptDataCopyWithImpl;
@useResult
$Res call({
 String themeName, String aspectRatio, int currentSlide, List<PresentationSlide> slides, Map<String, List<InkStroke>> inkStrokes
});




}
/// @nodoc
class _$PptDataCopyWithImpl<$Res>
    implements $PptDataCopyWith<$Res> {
  _$PptDataCopyWithImpl(this._self, this._then);

  final PptData _self;
  final $Res Function(PptData) _then;

/// Create a copy of PptData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeName = null,Object? aspectRatio = null,Object? currentSlide = null,Object? slides = null,Object? inkStrokes = null,}) {
  return _then(PptData(
themeName: null == themeName ? _self.themeName : themeName // ignore: cast_nullable_to_non_nullable
as String,aspectRatio: null == aspectRatio ? _self.aspectRatio : aspectRatio // ignore: cast_nullable_to_non_nullable
as String,currentSlide: null == currentSlide ? _self.currentSlide : currentSlide // ignore: cast_nullable_to_non_nullable
as int,slides: null == slides ? _self.slides : slides // ignore: cast_nullable_to_non_nullable
as List<PresentationSlide>,inkStrokes: null == inkStrokes ? _self.inkStrokes : inkStrokes // ignore: cast_nullable_to_non_nullable
as Map<String, List<InkStroke>>,
  ));
}

}


/// Adds pattern-matching-related methods to [PptData].
extension PptDataPatterns on PptData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PptData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PptData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PptData value)  $default,){
final _that = this;
switch (_that) {
case _PptData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PptData value)?  $default,){
final _that = this;
switch (_that) {
case _PptData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String themeName,  String aspectRatio,  int currentSlide,  List<PresentationSlide> slides,  Map<String, List<InkStroke>> inkStrokes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PptData() when $default != null:
return $default(_that.themeName,_that.aspectRatio,_that.currentSlide,_that.slides,_that.inkStrokes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String themeName,  String aspectRatio,  int currentSlide,  List<PresentationSlide> slides,  Map<String, List<InkStroke>> inkStrokes)  $default,) {final _that = this;
switch (_that) {
case _PptData():
return $default(_that.themeName,_that.aspectRatio,_that.currentSlide,_that.slides,_that.inkStrokes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String themeName,  String aspectRatio,  int currentSlide,  List<PresentationSlide> slides,  Map<String, List<InkStroke>> inkStrokes)?  $default,) {final _that = this;
switch (_that) {
case _PptData() when $default != null:
return $default(_that.themeName,_that.aspectRatio,_that.currentSlide,_that.slides,_that.inkStrokes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PptData implements PptData {
  const _PptData({required this.themeName, required this.aspectRatio, required this.currentSlide,  List<PresentationSlide> slides = const [],  Map<String, List<InkStroke>> inkStrokes = const {}}): _slides = slides,_inkStrokes = inkStrokes;
  factory _PptData.fromJson(Map<String, dynamic> json) => _$PptDataFromJson(json);

@override final  String themeName;
@override final  String aspectRatio;
@override final  int currentSlide;
 final  List<PresentationSlide> _slides;
@override@JsonKey() List<PresentationSlide> get slides {
  if (_slides is EqualUnmodifiableListView) return _slides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_slides);
}

/// key: slide index (JSON numbers stringify to "0", "1", …)
 final  Map<String, List<InkStroke>> _inkStrokes;
/// key: slide index (JSON numbers stringify to "0", "1", …)
@override@JsonKey() Map<String, List<InkStroke>> get inkStrokes {
  if (_inkStrokes is EqualUnmodifiableMapView) return _inkStrokes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_inkStrokes);
}


/// Create a copy of PptData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PptDataCopyWith<_PptData> get copyWith => __$PptDataCopyWithImpl<_PptData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PptDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PptData&&(identical(other.themeName, themeName) || other.themeName == themeName)&&(identical(other.aspectRatio, aspectRatio) || other.aspectRatio == aspectRatio)&&(identical(other.currentSlide, currentSlide) || other.currentSlide == currentSlide)&&const DeepCollectionEquality().equals(other.slides, _slides)&&const DeepCollectionEquality().equals(other.inkStrokes, _inkStrokes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,themeName,aspectRatio,currentSlide,const DeepCollectionEquality().hash(_slides),const DeepCollectionEquality().hash(_inkStrokes));
}

@override
String toString() {
    return 'PptData(themeName: $themeName, aspectRatio: $aspectRatio, currentSlide: $currentSlide, slides: $slides, inkStrokes: $inkStrokes)';
}


}

/// @nodoc
abstract mixin class _$PptDataCopyWith<$Res> implements $PptDataCopyWith<$Res> {
  factory _$PptDataCopyWith(_PptData value, $Res Function(_PptData) _then) = __$PptDataCopyWithImpl;
@override @useResult
$Res call({
 String themeName, String aspectRatio, int currentSlide, List<PresentationSlide> slides, Map<String, List<InkStroke>> inkStrokes
});




}
/// @nodoc
class __$PptDataCopyWithImpl<$Res>
    implements _$PptDataCopyWith<$Res> {
  __$PptDataCopyWithImpl(this._self, this._then);

  final _PptData _self;
  final $Res Function(_PptData) _then;

/// Create a copy of PptData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeName = null,Object? aspectRatio = null,Object? currentSlide = null,Object? slides = null,Object? inkStrokes = null,}) {
  return _then(_PptData(
themeName: null == themeName ? _self.themeName : themeName // ignore: cast_nullable_to_non_nullable
as String,aspectRatio: null == aspectRatio ? _self.aspectRatio : aspectRatio // ignore: cast_nullable_to_non_nullable
as String,currentSlide: null == currentSlide ? _self.currentSlide : currentSlide // ignore: cast_nullable_to_non_nullable
as int,slides: null == slides ? _self._slides : slides // ignore: cast_nullable_to_non_nullable
as List<PresentationSlide>,inkStrokes: null == inkStrokes ? _self._inkStrokes : inkStrokes // ignore: cast_nullable_to_non_nullable
as Map<String, List<InkStroke>>,
  ));
}


}

// dart format on
