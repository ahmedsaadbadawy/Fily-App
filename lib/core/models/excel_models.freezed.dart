// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'excel_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExcelSheet {

 String get name; List<String> get columns;/// raw values or formulas like `=SUM(B2:B5)`
 List<List<String>> get rows;
/// Create a copy of ExcelSheet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExcelSheetCopyWith<ExcelSheet> get copyWith => _$ExcelSheetCopyWithImpl<ExcelSheet>(this as ExcelSheet, _$identity);

  /// Serializes this ExcelSheet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExcelSheet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExcelSheet&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&const DeepCollectionEquality().equals(other.rows, _this.rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExcelSheet;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.columns),const DeepCollectionEquality().hash(_this.rows));
}

@override
String toString() {
  final _this = this as ExcelSheet;
  return 'ExcelSheet(name: ${_this.name}, columns: ${_this.columns}, rows: ${_this.rows})';
}


}

/// @nodoc
abstract mixin class $ExcelSheetCopyWith<$Res>  {
  factory $ExcelSheetCopyWith(ExcelSheet value, $Res Function(ExcelSheet) _then) = _$ExcelSheetCopyWithImpl;
@useResult
$Res call({
 String name, List<String> columns, List<List<String>> rows
});




}
/// @nodoc
class _$ExcelSheetCopyWithImpl<$Res>
    implements $ExcelSheetCopyWith<$Res> {
  _$ExcelSheetCopyWithImpl(this._self, this._then);

  final ExcelSheet _self;
  final $Res Function(ExcelSheet) _then;

/// Create a copy of ExcelSheet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? columns = null,Object? rows = null,}) {
  return _then(ExcelSheet(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<String>,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExcelSheet].
extension ExcelSheetPatterns on ExcelSheet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExcelSheet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExcelSheet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExcelSheet value)  $default,){
final _that = this;
switch (_that) {
case _ExcelSheet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExcelSheet value)?  $default,){
final _that = this;
switch (_that) {
case _ExcelSheet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<String> columns,  List<List<String>> rows)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExcelSheet() when $default != null:
return $default(_that.name,_that.columns,_that.rows);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<String> columns,  List<List<String>> rows)  $default,) {final _that = this;
switch (_that) {
case _ExcelSheet():
return $default(_that.name,_that.columns,_that.rows);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<String> columns,  List<List<String>> rows)?  $default,) {final _that = this;
switch (_that) {
case _ExcelSheet() when $default != null:
return $default(_that.name,_that.columns,_that.rows);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExcelSheet implements ExcelSheet {
  const _ExcelSheet({required this.name,  List<String> columns = const [],  List<List<String>> rows = const []}): _columns = columns,_rows = rows;
  factory _ExcelSheet.fromJson(Map<String, dynamic> json) => _$ExcelSheetFromJson(json);

@override final  String name;
 final  List<String> _columns;
@override@JsonKey() List<String> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}

/// raw values or formulas like `=SUM(B2:B5)`
 final  List<List<String>> _rows;
/// raw values or formulas like `=SUM(B2:B5)`
@override@JsonKey() List<List<String>> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}


/// Create a copy of ExcelSheet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExcelSheetCopyWith<_ExcelSheet> get copyWith => __$ExcelSheetCopyWithImpl<_ExcelSheet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExcelSheetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExcelSheet&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.columns, _columns)&&const DeepCollectionEquality().equals(other.rows, _rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_columns),const DeepCollectionEquality().hash(_rows));
}

@override
String toString() {
    return 'ExcelSheet(name: $name, columns: $columns, rows: $rows)';
}


}

/// @nodoc
abstract mixin class _$ExcelSheetCopyWith<$Res> implements $ExcelSheetCopyWith<$Res> {
  factory _$ExcelSheetCopyWith(_ExcelSheet value, $Res Function(_ExcelSheet) _then) = __$ExcelSheetCopyWithImpl;
@override @useResult
$Res call({
 String name, List<String> columns, List<List<String>> rows
});




}
/// @nodoc
class __$ExcelSheetCopyWithImpl<$Res>
    implements _$ExcelSheetCopyWith<$Res> {
  __$ExcelSheetCopyWithImpl(this._self, this._then);

  final _ExcelSheet _self;
  final $Res Function(_ExcelSheet) _then;

/// Create a copy of ExcelSheet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? columns = null,Object? rows = null,}) {
  return _then(_ExcelSheet(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<String>,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<String>>,
  ));
}


}


/// @nodoc
mixin _$ExcelData {

 String get activeSheet; List<String> get columns;/// raw values or formulas like `=SUM(B2:B5)`
 List<List<String>> get rows; List<ExcelSheet>? get sheets; int? get chartColumnIdx; int? get chartLabelColIdx;
/// Create a copy of ExcelData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExcelDataCopyWith<ExcelData> get copyWith => _$ExcelDataCopyWithImpl<ExcelData>(this as ExcelData, _$identity);

  /// Serializes this ExcelData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExcelData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExcelData&&(identical(other.activeSheet, _this.activeSheet) || other.activeSheet == _this.activeSheet)&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&const DeepCollectionEquality().equals(other.sheets, _this.sheets)&&(identical(other.chartColumnIdx, _this.chartColumnIdx) || other.chartColumnIdx == _this.chartColumnIdx)&&(identical(other.chartLabelColIdx, _this.chartLabelColIdx) || other.chartLabelColIdx == _this.chartLabelColIdx));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExcelData;
  return Object.hash(runtimeType,_this.activeSheet,const DeepCollectionEquality().hash(_this.columns),const DeepCollectionEquality().hash(_this.rows),const DeepCollectionEquality().hash(_this.sheets),_this.chartColumnIdx,_this.chartLabelColIdx);
}

@override
String toString() {
  final _this = this as ExcelData;
  return 'ExcelData(activeSheet: ${_this.activeSheet}, columns: ${_this.columns}, rows: ${_this.rows}, sheets: ${_this.sheets}, chartColumnIdx: ${_this.chartColumnIdx}, chartLabelColIdx: ${_this.chartLabelColIdx})';
}


}

/// @nodoc
abstract mixin class $ExcelDataCopyWith<$Res>  {
  factory $ExcelDataCopyWith(ExcelData value, $Res Function(ExcelData) _then) = _$ExcelDataCopyWithImpl;
@useResult
$Res call({
 String activeSheet, List<String> columns, List<List<String>> rows, List<ExcelSheet>? sheets, int? chartColumnIdx, int? chartLabelColIdx
});




}
/// @nodoc
class _$ExcelDataCopyWithImpl<$Res>
    implements $ExcelDataCopyWith<$Res> {
  _$ExcelDataCopyWithImpl(this._self, this._then);

  final ExcelData _self;
  final $Res Function(ExcelData) _then;

/// Create a copy of ExcelData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activeSheet = null,Object? columns = null,Object? rows = null,Object? sheets = freezed,Object? chartColumnIdx = freezed,Object? chartLabelColIdx = freezed,}) {
  return _then(ExcelData(
activeSheet: null == activeSheet ? _self.activeSheet : activeSheet // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<String>,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<String>>,sheets: freezed == sheets ? _self.sheets : sheets // ignore: cast_nullable_to_non_nullable
as List<ExcelSheet>?,chartColumnIdx: freezed == chartColumnIdx ? _self.chartColumnIdx : chartColumnIdx // ignore: cast_nullable_to_non_nullable
as int?,chartLabelColIdx: freezed == chartLabelColIdx ? _self.chartLabelColIdx : chartLabelColIdx // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExcelData].
extension ExcelDataPatterns on ExcelData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExcelData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExcelData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExcelData value)  $default,){
final _that = this;
switch (_that) {
case _ExcelData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExcelData value)?  $default,){
final _that = this;
switch (_that) {
case _ExcelData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String activeSheet,  List<String> columns,  List<List<String>> rows,  List<ExcelSheet>? sheets,  int? chartColumnIdx,  int? chartLabelColIdx)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExcelData() when $default != null:
return $default(_that.activeSheet,_that.columns,_that.rows,_that.sheets,_that.chartColumnIdx,_that.chartLabelColIdx);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String activeSheet,  List<String> columns,  List<List<String>> rows,  List<ExcelSheet>? sheets,  int? chartColumnIdx,  int? chartLabelColIdx)  $default,) {final _that = this;
switch (_that) {
case _ExcelData():
return $default(_that.activeSheet,_that.columns,_that.rows,_that.sheets,_that.chartColumnIdx,_that.chartLabelColIdx);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String activeSheet,  List<String> columns,  List<List<String>> rows,  List<ExcelSheet>? sheets,  int? chartColumnIdx,  int? chartLabelColIdx)?  $default,) {final _that = this;
switch (_that) {
case _ExcelData() when $default != null:
return $default(_that.activeSheet,_that.columns,_that.rows,_that.sheets,_that.chartColumnIdx,_that.chartLabelColIdx);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExcelData implements ExcelData {
  const _ExcelData({required this.activeSheet,  List<String> columns = const [],  List<List<String>> rows = const [],  List<ExcelSheet>? sheets, this.chartColumnIdx, this.chartLabelColIdx}): _columns = columns,_rows = rows,_sheets = sheets;
  factory _ExcelData.fromJson(Map<String, dynamic> json) => _$ExcelDataFromJson(json);

@override final  String activeSheet;
 final  List<String> _columns;
@override@JsonKey() List<String> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}

/// raw values or formulas like `=SUM(B2:B5)`
 final  List<List<String>> _rows;
/// raw values or formulas like `=SUM(B2:B5)`
@override@JsonKey() List<List<String>> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

 final  List<ExcelSheet>? _sheets;
@override List<ExcelSheet>? get sheets {
  final value = _sheets;
  if (value == null) return null;
  if (_sheets is EqualUnmodifiableListView) return _sheets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? chartColumnIdx;
@override final  int? chartLabelColIdx;

/// Create a copy of ExcelData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExcelDataCopyWith<_ExcelData> get copyWith => __$ExcelDataCopyWithImpl<_ExcelData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExcelDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExcelData&&(identical(other.activeSheet, activeSheet) || other.activeSheet == activeSheet)&&const DeepCollectionEquality().equals(other.columns, _columns)&&const DeepCollectionEquality().equals(other.rows, _rows)&&const DeepCollectionEquality().equals(other.sheets, _sheets)&&(identical(other.chartColumnIdx, chartColumnIdx) || other.chartColumnIdx == chartColumnIdx)&&(identical(other.chartLabelColIdx, chartLabelColIdx) || other.chartLabelColIdx == chartLabelColIdx));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,activeSheet,const DeepCollectionEquality().hash(_columns),const DeepCollectionEquality().hash(_rows),const DeepCollectionEquality().hash(_sheets),chartColumnIdx,chartLabelColIdx);
}

@override
String toString() {
    return 'ExcelData(activeSheet: $activeSheet, columns: $columns, rows: $rows, sheets: $sheets, chartColumnIdx: $chartColumnIdx, chartLabelColIdx: $chartLabelColIdx)';
}


}

/// @nodoc
abstract mixin class _$ExcelDataCopyWith<$Res> implements $ExcelDataCopyWith<$Res> {
  factory _$ExcelDataCopyWith(_ExcelData value, $Res Function(_ExcelData) _then) = __$ExcelDataCopyWithImpl;
@override @useResult
$Res call({
 String activeSheet, List<String> columns, List<List<String>> rows, List<ExcelSheet>? sheets, int? chartColumnIdx, int? chartLabelColIdx
});




}
/// @nodoc
class __$ExcelDataCopyWithImpl<$Res>
    implements _$ExcelDataCopyWith<$Res> {
  __$ExcelDataCopyWithImpl(this._self, this._then);

  final _ExcelData _self;
  final $Res Function(_ExcelData) _then;

/// Create a copy of ExcelData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activeSheet = null,Object? columns = null,Object? rows = null,Object? sheets = freezed,Object? chartColumnIdx = freezed,Object? chartLabelColIdx = freezed,}) {
  return _then(_ExcelData(
activeSheet: null == activeSheet ? _self.activeSheet : activeSheet // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<String>,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<String>>,sheets: freezed == sheets ? _self._sheets : sheets // ignore: cast_nullable_to_non_nullable
as List<ExcelSheet>?,chartColumnIdx: freezed == chartColumnIdx ? _self.chartColumnIdx : chartColumnIdx // ignore: cast_nullable_to_non_nullable
as int?,chartLabelColIdx: freezed == chartLabelColIdx ? _self.chartLabelColIdx : chartLabelColIdx // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
