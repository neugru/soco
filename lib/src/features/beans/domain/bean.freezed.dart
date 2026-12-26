// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bean.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Bean {

 String get id; String get roaster; String get name; DateTime get createdAt; DateTime get updatedAt; String? get userId; String? get origin; String? get process; String? get roastLevel; DateTime? get roastDate; double? get weightG; String? get notes; bool get archived; DateTime? get deletedAt;
/// Create a copy of Bean
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BeanCopyWith<Bean> get copyWith => _$BeanCopyWithImpl<Bean>(this as Bean, _$identity);

  /// Serializes this Bean to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Bean;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Bean&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.roaster, _this.roaster) || other.roaster == _this.roaster)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.process, _this.process) || other.process == _this.process)&&(identical(other.roastLevel, _this.roastLevel) || other.roastLevel == _this.roastLevel)&&(identical(other.roastDate, _this.roastDate) || other.roastDate == _this.roastDate)&&(identical(other.weightG, _this.weightG) || other.weightG == _this.weightG)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.archived, _this.archived) || other.archived == _this.archived)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Bean;
  return Object.hash(runtimeType,_this.id,_this.roaster,_this.name,_this.createdAt,_this.updatedAt,_this.userId,_this.origin,_this.process,_this.roastLevel,_this.roastDate,_this.weightG,_this.notes,_this.archived,_this.deletedAt);
}

@override
String toString() {
  final _this = this as Bean;
  return 'Bean(id: ${_this.id}, roaster: ${_this.roaster}, name: ${_this.name}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, userId: ${_this.userId}, origin: ${_this.origin}, process: ${_this.process}, roastLevel: ${_this.roastLevel}, roastDate: ${_this.roastDate}, weightG: ${_this.weightG}, notes: ${_this.notes}, archived: ${_this.archived}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $BeanCopyWith<$Res>  {
  factory $BeanCopyWith(Bean value, $Res Function(Bean) _then) = _$BeanCopyWithImpl;
@useResult
$Res call({
 String id, String roaster, String name, DateTime createdAt, DateTime updatedAt, String? userId, String? origin, String? process, String? roastLevel, DateTime? roastDate, double? weightG, String? notes, bool archived, DateTime? deletedAt
});




}
/// @nodoc
class _$BeanCopyWithImpl<$Res>
    implements $BeanCopyWith<$Res> {
  _$BeanCopyWithImpl(this._self, this._then);

  final Bean _self;
  final $Res Function(Bean) _then;

/// Create a copy of Bean
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? roaster = null,Object? name = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? origin = freezed,Object? process = freezed,Object? roastLevel = freezed,Object? roastDate = freezed,Object? weightG = freezed,Object? notes = freezed,Object? archived = null,Object? deletedAt = freezed,}) {
  return _then(Bean(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,roaster: null == roaster ? _self.roaster : roaster // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,process: freezed == process ? _self.process : process // ignore: cast_nullable_to_non_nullable
as String?,roastLevel: freezed == roastLevel ? _self.roastLevel : roastLevel // ignore: cast_nullable_to_non_nullable
as String?,roastDate: freezed == roastDate ? _self.roastDate : roastDate // ignore: cast_nullable_to_non_nullable
as DateTime?,weightG: freezed == weightG ? _self.weightG : weightG // ignore: cast_nullable_to_non_nullable
as double?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Bean].
extension BeanPatterns on Bean {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Bean value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Bean() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Bean value)  $default,){
final _that = this;
switch (_that) {
case _Bean():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Bean value)?  $default,){
final _that = this;
switch (_that) {
case _Bean() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String roaster,  String name,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? origin,  String? process,  String? roastLevel,  DateTime? roastDate,  double? weightG,  String? notes,  bool archived,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Bean() when $default != null:
return $default(_that.id,_that.roaster,_that.name,_that.createdAt,_that.updatedAt,_that.userId,_that.origin,_that.process,_that.roastLevel,_that.roastDate,_that.weightG,_that.notes,_that.archived,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String roaster,  String name,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? origin,  String? process,  String? roastLevel,  DateTime? roastDate,  double? weightG,  String? notes,  bool archived,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _Bean():
return $default(_that.id,_that.roaster,_that.name,_that.createdAt,_that.updatedAt,_that.userId,_that.origin,_that.process,_that.roastLevel,_that.roastDate,_that.weightG,_that.notes,_that.archived,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String roaster,  String name,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? origin,  String? process,  String? roastLevel,  DateTime? roastDate,  double? weightG,  String? notes,  bool archived,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _Bean() when $default != null:
return $default(_that.id,_that.roaster,_that.name,_that.createdAt,_that.updatedAt,_that.userId,_that.origin,_that.process,_that.roastLevel,_that.roastDate,_that.weightG,_that.notes,_that.archived,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Bean extends Bean {
  const _Bean({required this.id, required this.roaster, required this.name, required this.createdAt, required this.updatedAt, this.userId, this.origin, this.process, this.roastLevel, this.roastDate, this.weightG, this.notes, this.archived = false, this.deletedAt}): super._();
  factory _Bean.fromJson(Map<String, dynamic> json) => _$BeanFromJson(json);

@override final  String id;
@override final  String roaster;
@override final  String name;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? userId;
@override final  String? origin;
@override final  String? process;
@override final  String? roastLevel;
@override final  DateTime? roastDate;
@override final  double? weightG;
@override final  String? notes;
@override@JsonKey() final  bool archived;
@override final  DateTime? deletedAt;

/// Create a copy of Bean
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BeanCopyWith<_Bean> get copyWith => __$BeanCopyWithImpl<_Bean>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BeanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bean&&(identical(other.id, id) || other.id == id)&&(identical(other.roaster, roaster) || other.roaster == roaster)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.process, process) || other.process == process)&&(identical(other.roastLevel, roastLevel) || other.roastLevel == roastLevel)&&(identical(other.roastDate, roastDate) || other.roastDate == roastDate)&&(identical(other.weightG, weightG) || other.weightG == weightG)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,roaster,name,createdAt,updatedAt,userId,origin,process,roastLevel,roastDate,weightG,notes,archived,deletedAt);
}

@override
String toString() {
    return 'Bean(id: $id, roaster: $roaster, name: $name, createdAt: $createdAt, updatedAt: $updatedAt, userId: $userId, origin: $origin, process: $process, roastLevel: $roastLevel, roastDate: $roastDate, weightG: $weightG, notes: $notes, archived: $archived, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$BeanCopyWith<$Res> implements $BeanCopyWith<$Res> {
  factory _$BeanCopyWith(_Bean value, $Res Function(_Bean) _then) = __$BeanCopyWithImpl;
@override @useResult
$Res call({
 String id, String roaster, String name, DateTime createdAt, DateTime updatedAt, String? userId, String? origin, String? process, String? roastLevel, DateTime? roastDate, double? weightG, String? notes, bool archived, DateTime? deletedAt
});




}
/// @nodoc
class __$BeanCopyWithImpl<$Res>
    implements _$BeanCopyWith<$Res> {
  __$BeanCopyWithImpl(this._self, this._then);

  final _Bean _self;
  final $Res Function(_Bean) _then;

/// Create a copy of Bean
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? roaster = null,Object? name = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? origin = freezed,Object? process = freezed,Object? roastLevel = freezed,Object? roastDate = freezed,Object? weightG = freezed,Object? notes = freezed,Object? archived = null,Object? deletedAt = freezed,}) {
  return _then(_Bean(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,roaster: null == roaster ? _self.roaster : roaster // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,process: freezed == process ? _self.process : process // ignore: cast_nullable_to_non_nullable
as String?,roastLevel: freezed == roastLevel ? _self.roastLevel : roastLevel // ignore: cast_nullable_to_non_nullable
as String?,roastDate: freezed == roastDate ? _self.roastDate : roastDate // ignore: cast_nullable_to_non_nullable
as DateTime?,weightG: freezed == weightG ? _self.weightG : weightG // ignore: cast_nullable_to_non_nullable
as double?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
