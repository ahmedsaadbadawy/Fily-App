// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fily_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PriorityAction {

 String get title; String get subtitle; String get ctaLabel;
/// Create a copy of PriorityAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriorityActionCopyWith<PriorityAction> get copyWith => _$PriorityActionCopyWithImpl<PriorityAction>(this as PriorityAction, _$identity);

  /// Serializes this PriorityAction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PriorityAction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriorityAction&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.ctaLabel, _this.ctaLabel) || other.ctaLabel == _this.ctaLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PriorityAction;
  return Object.hash(runtimeType,_this.title,_this.subtitle,_this.ctaLabel);
}

@override
String toString() {
  final _this = this as PriorityAction;
  return 'PriorityAction(title: ${_this.title}, subtitle: ${_this.subtitle}, ctaLabel: ${_this.ctaLabel})';
}


}

/// @nodoc
abstract mixin class $PriorityActionCopyWith<$Res>  {
  factory $PriorityActionCopyWith(PriorityAction value, $Res Function(PriorityAction) _then) = _$PriorityActionCopyWithImpl;
@useResult
$Res call({
 String title, String subtitle, String ctaLabel
});




}
/// @nodoc
class _$PriorityActionCopyWithImpl<$Res>
    implements $PriorityActionCopyWith<$Res> {
  _$PriorityActionCopyWithImpl(this._self, this._then);

  final PriorityAction _self;
  final $Res Function(PriorityAction) _then;

/// Create a copy of PriorityAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? subtitle = null,Object? ctaLabel = null,}) {
  return _then(PriorityAction(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,ctaLabel: null == ctaLabel ? _self.ctaLabel : ctaLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PriorityAction].
extension PriorityActionPatterns on PriorityAction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriorityAction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriorityAction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriorityAction value)  $default,){
final _that = this;
switch (_that) {
case _PriorityAction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriorityAction value)?  $default,){
final _that = this;
switch (_that) {
case _PriorityAction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String subtitle,  String ctaLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriorityAction() when $default != null:
return $default(_that.title,_that.subtitle,_that.ctaLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String subtitle,  String ctaLabel)  $default,) {final _that = this;
switch (_that) {
case _PriorityAction():
return $default(_that.title,_that.subtitle,_that.ctaLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String subtitle,  String ctaLabel)?  $default,) {final _that = this;
switch (_that) {
case _PriorityAction() when $default != null:
return $default(_that.title,_that.subtitle,_that.ctaLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PriorityAction implements PriorityAction {
  const _PriorityAction({required this.title, required this.subtitle, required this.ctaLabel});
  factory _PriorityAction.fromJson(Map<String, dynamic> json) => _$PriorityActionFromJson(json);

@override final  String title;
@override final  String subtitle;
@override final  String ctaLabel;

/// Create a copy of PriorityAction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriorityActionCopyWith<_PriorityAction> get copyWith => __$PriorityActionCopyWithImpl<_PriorityAction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PriorityActionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriorityAction&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.ctaLabel, ctaLabel) || other.ctaLabel == ctaLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,subtitle,ctaLabel);
}

@override
String toString() {
    return 'PriorityAction(title: $title, subtitle: $subtitle, ctaLabel: $ctaLabel)';
}


}

/// @nodoc
abstract mixin class _$PriorityActionCopyWith<$Res> implements $PriorityActionCopyWith<$Res> {
  factory _$PriorityActionCopyWith(_PriorityAction value, $Res Function(_PriorityAction) _then) = __$PriorityActionCopyWithImpl;
@override @useResult
$Res call({
 String title, String subtitle, String ctaLabel
});




}
/// @nodoc
class __$PriorityActionCopyWithImpl<$Res>
    implements _$PriorityActionCopyWith<$Res> {
  __$PriorityActionCopyWithImpl(this._self, this._then);

  final _PriorityAction _self;
  final $Res Function(_PriorityAction) _then;

/// Create a copy of PriorityAction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? subtitle = null,Object? ctaLabel = null,}) {
  return _then(_PriorityAction(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,ctaLabel: null == ctaLabel ? _self.ctaLabel : ctaLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FilyDocument {

 String get id; String get name; DocFormat get format; String get sizeLabel; String get editedLabel; String get metaExtra; bool get pinned; DriveSource get drive; String? get sha256; PriorityAction? get priorityAction; PdfData? get pdfData; WordData? get wordData; ExcelData? get excelData; PptData? get pptData;
/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilyDocumentCopyWith<FilyDocument> get copyWith => _$FilyDocumentCopyWithImpl<FilyDocument>(this as FilyDocument, _$identity);

  /// Serializes this FilyDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FilyDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilyDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.sizeLabel, _this.sizeLabel) || other.sizeLabel == _this.sizeLabel)&&(identical(other.editedLabel, _this.editedLabel) || other.editedLabel == _this.editedLabel)&&(identical(other.metaExtra, _this.metaExtra) || other.metaExtra == _this.metaExtra)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned)&&(identical(other.drive, _this.drive) || other.drive == _this.drive)&&(identical(other.sha256, _this.sha256) || other.sha256 == _this.sha256)&&(identical(other.priorityAction, _this.priorityAction) || other.priorityAction == _this.priorityAction)&&(identical(other.pdfData, _this.pdfData) || other.pdfData == _this.pdfData)&&(identical(other.wordData, _this.wordData) || other.wordData == _this.wordData)&&(identical(other.excelData, _this.excelData) || other.excelData == _this.excelData)&&(identical(other.pptData, _this.pptData) || other.pptData == _this.pptData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FilyDocument;
  return Object.hash(runtimeType,_this.id,_this.name,_this.format,_this.sizeLabel,_this.editedLabel,_this.metaExtra,_this.pinned,_this.drive,_this.sha256,_this.priorityAction,_this.pdfData,_this.wordData,_this.excelData,_this.pptData);
}

@override
String toString() {
  final _this = this as FilyDocument;
  return 'FilyDocument(id: ${_this.id}, name: ${_this.name}, format: ${_this.format}, sizeLabel: ${_this.sizeLabel}, editedLabel: ${_this.editedLabel}, metaExtra: ${_this.metaExtra}, pinned: ${_this.pinned}, drive: ${_this.drive}, sha256: ${_this.sha256}, priorityAction: ${_this.priorityAction}, pdfData: ${_this.pdfData}, wordData: ${_this.wordData}, excelData: ${_this.excelData}, pptData: ${_this.pptData})';
}


}

/// @nodoc
abstract mixin class $FilyDocumentCopyWith<$Res>  {
  factory $FilyDocumentCopyWith(FilyDocument value, $Res Function(FilyDocument) _then) = _$FilyDocumentCopyWithImpl;
@useResult
$Res call({
 String id, String name, DocFormat format, String sizeLabel, String editedLabel, String metaExtra, bool pinned, DriveSource drive, String? sha256, PriorityAction? priorityAction, PdfData? pdfData, WordData? wordData, ExcelData? excelData, PptData? pptData
});


$PriorityActionCopyWith<$Res>? get priorityAction;$PdfDataCopyWith<$Res>? get pdfData;$WordDataCopyWith<$Res>? get wordData;$ExcelDataCopyWith<$Res>? get excelData;$PptDataCopyWith<$Res>? get pptData;

}
/// @nodoc
class _$FilyDocumentCopyWithImpl<$Res>
    implements $FilyDocumentCopyWith<$Res> {
  _$FilyDocumentCopyWithImpl(this._self, this._then);

  final FilyDocument _self;
  final $Res Function(FilyDocument) _then;

/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? format = null,Object? sizeLabel = null,Object? editedLabel = null,Object? metaExtra = null,Object? pinned = null,Object? drive = null,Object? sha256 = freezed,Object? priorityAction = freezed,Object? pdfData = freezed,Object? wordData = freezed,Object? excelData = freezed,Object? pptData = freezed,}) {
  return _then(FilyDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocFormat,sizeLabel: null == sizeLabel ? _self.sizeLabel : sizeLabel // ignore: cast_nullable_to_non_nullable
as String,editedLabel: null == editedLabel ? _self.editedLabel : editedLabel // ignore: cast_nullable_to_non_nullable
as String,metaExtra: null == metaExtra ? _self.metaExtra : metaExtra // ignore: cast_nullable_to_non_nullable
as String,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,drive: null == drive ? _self.drive : drive // ignore: cast_nullable_to_non_nullable
as DriveSource,sha256: freezed == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String?,priorityAction: freezed == priorityAction ? _self.priorityAction : priorityAction // ignore: cast_nullable_to_non_nullable
as PriorityAction?,pdfData: freezed == pdfData ? _self.pdfData : pdfData // ignore: cast_nullable_to_non_nullable
as PdfData?,wordData: freezed == wordData ? _self.wordData : wordData // ignore: cast_nullable_to_non_nullable
as WordData?,excelData: freezed == excelData ? _self.excelData : excelData // ignore: cast_nullable_to_non_nullable
as ExcelData?,pptData: freezed == pptData ? _self.pptData : pptData // ignore: cast_nullable_to_non_nullable
as PptData?,
  ));
}
/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriorityActionCopyWith<$Res>? get priorityAction {
    if (_self.priorityAction == null) {
    return null;
  }

  return $PriorityActionCopyWith<$Res>(_self.priorityAction!, (value) {
    return _then(_self.copyWith(priorityAction: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PdfDataCopyWith<$Res>? get pdfData {
    if (_self.pdfData == null) {
    return null;
  }

  return $PdfDataCopyWith<$Res>(_self.pdfData!, (value) {
    return _then(_self.copyWith(pdfData: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WordDataCopyWith<$Res>? get wordData {
    if (_self.wordData == null) {
    return null;
  }

  return $WordDataCopyWith<$Res>(_self.wordData!, (value) {
    return _then(_self.copyWith(wordData: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExcelDataCopyWith<$Res>? get excelData {
    if (_self.excelData == null) {
    return null;
  }

  return $ExcelDataCopyWith<$Res>(_self.excelData!, (value) {
    return _then(_self.copyWith(excelData: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PptDataCopyWith<$Res>? get pptData {
    if (_self.pptData == null) {
    return null;
  }

  return $PptDataCopyWith<$Res>(_self.pptData!, (value) {
    return _then(_self.copyWith(pptData: value));
  });
}
}


/// Adds pattern-matching-related methods to [FilyDocument].
extension FilyDocumentPatterns on FilyDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FilyDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FilyDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FilyDocument value)  $default,){
final _that = this;
switch (_that) {
case _FilyDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FilyDocument value)?  $default,){
final _that = this;
switch (_that) {
case _FilyDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DocFormat format,  String sizeLabel,  String editedLabel,  String metaExtra,  bool pinned,  DriveSource drive,  String? sha256,  PriorityAction? priorityAction,  PdfData? pdfData,  WordData? wordData,  ExcelData? excelData,  PptData? pptData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FilyDocument() when $default != null:
return $default(_that.id,_that.name,_that.format,_that.sizeLabel,_that.editedLabel,_that.metaExtra,_that.pinned,_that.drive,_that.sha256,_that.priorityAction,_that.pdfData,_that.wordData,_that.excelData,_that.pptData);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DocFormat format,  String sizeLabel,  String editedLabel,  String metaExtra,  bool pinned,  DriveSource drive,  String? sha256,  PriorityAction? priorityAction,  PdfData? pdfData,  WordData? wordData,  ExcelData? excelData,  PptData? pptData)  $default,) {final _that = this;
switch (_that) {
case _FilyDocument():
return $default(_that.id,_that.name,_that.format,_that.sizeLabel,_that.editedLabel,_that.metaExtra,_that.pinned,_that.drive,_that.sha256,_that.priorityAction,_that.pdfData,_that.wordData,_that.excelData,_that.pptData);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DocFormat format,  String sizeLabel,  String editedLabel,  String metaExtra,  bool pinned,  DriveSource drive,  String? sha256,  PriorityAction? priorityAction,  PdfData? pdfData,  WordData? wordData,  ExcelData? excelData,  PptData? pptData)?  $default,) {final _that = this;
switch (_that) {
case _FilyDocument() when $default != null:
return $default(_that.id,_that.name,_that.format,_that.sizeLabel,_that.editedLabel,_that.metaExtra,_that.pinned,_that.drive,_that.sha256,_that.priorityAction,_that.pdfData,_that.wordData,_that.excelData,_that.pptData);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FilyDocument implements FilyDocument {
  const _FilyDocument({required this.id, required this.name, required this.format, required this.sizeLabel, required this.editedLabel, required this.metaExtra, this.pinned = false, required this.drive, this.sha256, this.priorityAction, this.pdfData, this.wordData, this.excelData, this.pptData});
  factory _FilyDocument.fromJson(Map<String, dynamic> json) => _$FilyDocumentFromJson(json);

@override final  String id;
@override final  String name;
@override final  DocFormat format;
@override final  String sizeLabel;
@override final  String editedLabel;
@override final  String metaExtra;
@override@JsonKey() final  bool pinned;
@override final  DriveSource drive;
@override final  String? sha256;
@override final  PriorityAction? priorityAction;
@override final  PdfData? pdfData;
@override final  WordData? wordData;
@override final  ExcelData? excelData;
@override final  PptData? pptData;

/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilyDocumentCopyWith<_FilyDocument> get copyWith => __$FilyDocumentCopyWithImpl<_FilyDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FilyDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilyDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.format, format) || other.format == format)&&(identical(other.sizeLabel, sizeLabel) || other.sizeLabel == sizeLabel)&&(identical(other.editedLabel, editedLabel) || other.editedLabel == editedLabel)&&(identical(other.metaExtra, metaExtra) || other.metaExtra == metaExtra)&&(identical(other.pinned, pinned) || other.pinned == pinned)&&(identical(other.drive, drive) || other.drive == drive)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&(identical(other.priorityAction, priorityAction) || other.priorityAction == priorityAction)&&(identical(other.pdfData, pdfData) || other.pdfData == pdfData)&&(identical(other.wordData, wordData) || other.wordData == wordData)&&(identical(other.excelData, excelData) || other.excelData == excelData)&&(identical(other.pptData, pptData) || other.pptData == pptData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,format,sizeLabel,editedLabel,metaExtra,pinned,drive,sha256,priorityAction,pdfData,wordData,excelData,pptData);
}

@override
String toString() {
    return 'FilyDocument(id: $id, name: $name, format: $format, sizeLabel: $sizeLabel, editedLabel: $editedLabel, metaExtra: $metaExtra, pinned: $pinned, drive: $drive, sha256: $sha256, priorityAction: $priorityAction, pdfData: $pdfData, wordData: $wordData, excelData: $excelData, pptData: $pptData)';
}


}

/// @nodoc
abstract mixin class _$FilyDocumentCopyWith<$Res> implements $FilyDocumentCopyWith<$Res> {
  factory _$FilyDocumentCopyWith(_FilyDocument value, $Res Function(_FilyDocument) _then) = __$FilyDocumentCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DocFormat format, String sizeLabel, String editedLabel, String metaExtra, bool pinned, DriveSource drive, String? sha256, PriorityAction? priorityAction, PdfData? pdfData, WordData? wordData, ExcelData? excelData, PptData? pptData
});


@override $PriorityActionCopyWith<$Res>? get priorityAction;@override $PdfDataCopyWith<$Res>? get pdfData;@override $WordDataCopyWith<$Res>? get wordData;@override $ExcelDataCopyWith<$Res>? get excelData;@override $PptDataCopyWith<$Res>? get pptData;

}
/// @nodoc
class __$FilyDocumentCopyWithImpl<$Res>
    implements _$FilyDocumentCopyWith<$Res> {
  __$FilyDocumentCopyWithImpl(this._self, this._then);

  final _FilyDocument _self;
  final $Res Function(_FilyDocument) _then;

/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? format = null,Object? sizeLabel = null,Object? editedLabel = null,Object? metaExtra = null,Object? pinned = null,Object? drive = null,Object? sha256 = freezed,Object? priorityAction = freezed,Object? pdfData = freezed,Object? wordData = freezed,Object? excelData = freezed,Object? pptData = freezed,}) {
  return _then(_FilyDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocFormat,sizeLabel: null == sizeLabel ? _self.sizeLabel : sizeLabel // ignore: cast_nullable_to_non_nullable
as String,editedLabel: null == editedLabel ? _self.editedLabel : editedLabel // ignore: cast_nullable_to_non_nullable
as String,metaExtra: null == metaExtra ? _self.metaExtra : metaExtra // ignore: cast_nullable_to_non_nullable
as String,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,drive: null == drive ? _self.drive : drive // ignore: cast_nullable_to_non_nullable
as DriveSource,sha256: freezed == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String?,priorityAction: freezed == priorityAction ? _self.priorityAction : priorityAction // ignore: cast_nullable_to_non_nullable
as PriorityAction?,pdfData: freezed == pdfData ? _self.pdfData : pdfData // ignore: cast_nullable_to_non_nullable
as PdfData?,wordData: freezed == wordData ? _self.wordData : wordData // ignore: cast_nullable_to_non_nullable
as WordData?,excelData: freezed == excelData ? _self.excelData : excelData // ignore: cast_nullable_to_non_nullable
as ExcelData?,pptData: freezed == pptData ? _self.pptData : pptData // ignore: cast_nullable_to_non_nullable
as PptData?,
  ));
}

/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriorityActionCopyWith<$Res>? get priorityAction {
    if (_self.priorityAction == null) {
    return null;
  }

  return $PriorityActionCopyWith<$Res>(_self.priorityAction!, (value) {
    return _then(_self.copyWith(priorityAction: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PdfDataCopyWith<$Res>? get pdfData {
    if (_self.pdfData == null) {
    return null;
  }

  return $PdfDataCopyWith<$Res>(_self.pdfData!, (value) {
    return _then(_self.copyWith(pdfData: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WordDataCopyWith<$Res>? get wordData {
    if (_self.wordData == null) {
    return null;
  }

  return $WordDataCopyWith<$Res>(_self.wordData!, (value) {
    return _then(_self.copyWith(wordData: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExcelDataCopyWith<$Res>? get excelData {
    if (_self.excelData == null) {
    return null;
  }

  return $ExcelDataCopyWith<$Res>(_self.excelData!, (value) {
    return _then(_self.copyWith(excelData: value));
  });
}/// Create a copy of FilyDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PptDataCopyWith<$Res>? get pptData {
    if (_self.pptData == null) {
    return null;
  }

  return $PptDataCopyWith<$Res>(_self.pptData!, (value) {
    return _then(_self.copyWith(pptData: value));
  });
}
}

// dart format on
