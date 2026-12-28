// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_setting_value.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecipeSettingValue {

 String get id; String get recipeId; String get equipmentId; String get settingId; String get value; DateTime get createdAt; DateTime get updatedAt; String? get userId; String? get settingNameSnapshot; String? get unitSnapshot; DateTime? get deletedAt;
/// Create a copy of RecipeSettingValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeSettingValueCopyWith<RecipeSettingValue> get copyWith => _$RecipeSettingValueCopyWithImpl<RecipeSettingValue>(this as RecipeSettingValue, _$identity);

  /// Serializes this RecipeSettingValue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecipeSettingValue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeSettingValue&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.equipmentId, _this.equipmentId) || other.equipmentId == _this.equipmentId)&&(identical(other.settingId, _this.settingId) || other.settingId == _this.settingId)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.settingNameSnapshot, _this.settingNameSnapshot) || other.settingNameSnapshot == _this.settingNameSnapshot)&&(identical(other.unitSnapshot, _this.unitSnapshot) || other.unitSnapshot == _this.unitSnapshot)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecipeSettingValue;
  return Object.hash(runtimeType,_this.id,_this.recipeId,_this.equipmentId,_this.settingId,_this.value,_this.createdAt,_this.updatedAt,_this.userId,_this.settingNameSnapshot,_this.unitSnapshot,_this.deletedAt);
}

@override
String toString() {
  final _this = this as RecipeSettingValue;
  return 'RecipeSettingValue(id: ${_this.id}, recipeId: ${_this.recipeId}, equipmentId: ${_this.equipmentId}, settingId: ${_this.settingId}, value: ${_this.value}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, userId: ${_this.userId}, settingNameSnapshot: ${_this.settingNameSnapshot}, unitSnapshot: ${_this.unitSnapshot}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $RecipeSettingValueCopyWith<$Res>  {
  factory $RecipeSettingValueCopyWith(RecipeSettingValue value, $Res Function(RecipeSettingValue) _then) = _$RecipeSettingValueCopyWithImpl;
@useResult
$Res call({
 String id, String recipeId, String equipmentId, String settingId, String value, DateTime createdAt, DateTime updatedAt, String? userId, String? settingNameSnapshot, String? unitSnapshot, DateTime? deletedAt
});




}
/// @nodoc
class _$RecipeSettingValueCopyWithImpl<$Res>
    implements $RecipeSettingValueCopyWith<$Res> {
  _$RecipeSettingValueCopyWithImpl(this._self, this._then);

  final RecipeSettingValue _self;
  final $Res Function(RecipeSettingValue) _then;

/// Create a copy of RecipeSettingValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recipeId = null,Object? equipmentId = null,Object? settingId = null,Object? value = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? settingNameSnapshot = freezed,Object? unitSnapshot = freezed,Object? deletedAt = freezed,}) {
  return _then(RecipeSettingValue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipeId: null == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String,equipmentId: null == equipmentId ? _self.equipmentId : equipmentId // ignore: cast_nullable_to_non_nullable
as String,settingId: null == settingId ? _self.settingId : settingId // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,settingNameSnapshot: freezed == settingNameSnapshot ? _self.settingNameSnapshot : settingNameSnapshot // ignore: cast_nullable_to_non_nullable
as String?,unitSnapshot: freezed == unitSnapshot ? _self.unitSnapshot : unitSnapshot // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeSettingValue].
extension RecipeSettingValuePatterns on RecipeSettingValue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeSettingValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeSettingValue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeSettingValue value)  $default,){
final _that = this;
switch (_that) {
case _RecipeSettingValue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeSettingValue value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeSettingValue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String recipeId,  String equipmentId,  String settingId,  String value,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? settingNameSnapshot,  String? unitSnapshot,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeSettingValue() when $default != null:
return $default(_that.id,_that.recipeId,_that.equipmentId,_that.settingId,_that.value,_that.createdAt,_that.updatedAt,_that.userId,_that.settingNameSnapshot,_that.unitSnapshot,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String recipeId,  String equipmentId,  String settingId,  String value,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? settingNameSnapshot,  String? unitSnapshot,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _RecipeSettingValue():
return $default(_that.id,_that.recipeId,_that.equipmentId,_that.settingId,_that.value,_that.createdAt,_that.updatedAt,_that.userId,_that.settingNameSnapshot,_that.unitSnapshot,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String recipeId,  String equipmentId,  String settingId,  String value,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? settingNameSnapshot,  String? unitSnapshot,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _RecipeSettingValue() when $default != null:
return $default(_that.id,_that.recipeId,_that.equipmentId,_that.settingId,_that.value,_that.createdAt,_that.updatedAt,_that.userId,_that.settingNameSnapshot,_that.unitSnapshot,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecipeSettingValue extends RecipeSettingValue {
  const _RecipeSettingValue({required this.id, required this.recipeId, required this.equipmentId, required this.settingId, required this.value, required this.createdAt, required this.updatedAt, this.userId, this.settingNameSnapshot, this.unitSnapshot, this.deletedAt}): super._();
  factory _RecipeSettingValue.fromJson(Map<String, dynamic> json) => _$RecipeSettingValueFromJson(json);

@override final  String id;
@override final  String recipeId;
@override final  String equipmentId;
@override final  String settingId;
@override final  String value;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? userId;
@override final  String? settingNameSnapshot;
@override final  String? unitSnapshot;
@override final  DateTime? deletedAt;

/// Create a copy of RecipeSettingValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeSettingValueCopyWith<_RecipeSettingValue> get copyWith => __$RecipeSettingValueCopyWithImpl<_RecipeSettingValue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeSettingValueToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeSettingValue&&(identical(other.id, id) || other.id == id)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.equipmentId, equipmentId) || other.equipmentId == equipmentId)&&(identical(other.settingId, settingId) || other.settingId == settingId)&&(identical(other.value, value) || other.value == value)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.settingNameSnapshot, settingNameSnapshot) || other.settingNameSnapshot == settingNameSnapshot)&&(identical(other.unitSnapshot, unitSnapshot) || other.unitSnapshot == unitSnapshot)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,recipeId,equipmentId,settingId,value,createdAt,updatedAt,userId,settingNameSnapshot,unitSnapshot,deletedAt);
}

@override
String toString() {
    return 'RecipeSettingValue(id: $id, recipeId: $recipeId, equipmentId: $equipmentId, settingId: $settingId, value: $value, createdAt: $createdAt, updatedAt: $updatedAt, userId: $userId, settingNameSnapshot: $settingNameSnapshot, unitSnapshot: $unitSnapshot, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$RecipeSettingValueCopyWith<$Res> implements $RecipeSettingValueCopyWith<$Res> {
  factory _$RecipeSettingValueCopyWith(_RecipeSettingValue value, $Res Function(_RecipeSettingValue) _then) = __$RecipeSettingValueCopyWithImpl;
@override @useResult
$Res call({
 String id, String recipeId, String equipmentId, String settingId, String value, DateTime createdAt, DateTime updatedAt, String? userId, String? settingNameSnapshot, String? unitSnapshot, DateTime? deletedAt
});




}
/// @nodoc
class __$RecipeSettingValueCopyWithImpl<$Res>
    implements _$RecipeSettingValueCopyWith<$Res> {
  __$RecipeSettingValueCopyWithImpl(this._self, this._then);

  final _RecipeSettingValue _self;
  final $Res Function(_RecipeSettingValue) _then;

/// Create a copy of RecipeSettingValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recipeId = null,Object? equipmentId = null,Object? settingId = null,Object? value = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? settingNameSnapshot = freezed,Object? unitSnapshot = freezed,Object? deletedAt = freezed,}) {
  return _then(_RecipeSettingValue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipeId: null == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String,equipmentId: null == equipmentId ? _self.equipmentId : equipmentId // ignore: cast_nullable_to_non_nullable
as String,settingId: null == settingId ? _self.settingId : settingId // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,settingNameSnapshot: freezed == settingNameSnapshot ? _self.settingNameSnapshot : settingNameSnapshot // ignore: cast_nullable_to_non_nullable
as String?,unitSnapshot: freezed == unitSnapshot ? _self.unitSnapshot : unitSnapshot // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
