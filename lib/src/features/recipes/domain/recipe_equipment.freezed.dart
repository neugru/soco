// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_equipment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecipeEquipment {

 String get id; String get recipeId; String get equipmentId; DateTime get createdAt; DateTime get updatedAt; String? get userId; int get sortOrder; DateTime? get deletedAt;
/// Create a copy of RecipeEquipment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeEquipmentCopyWith<RecipeEquipment> get copyWith => _$RecipeEquipmentCopyWithImpl<RecipeEquipment>(this as RecipeEquipment, _$identity);

  /// Serializes this RecipeEquipment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecipeEquipment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeEquipment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.equipmentId, _this.equipmentId) || other.equipmentId == _this.equipmentId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecipeEquipment;
  return Object.hash(runtimeType,_this.id,_this.recipeId,_this.equipmentId,_this.createdAt,_this.updatedAt,_this.userId,_this.sortOrder,_this.deletedAt);
}

@override
String toString() {
  final _this = this as RecipeEquipment;
  return 'RecipeEquipment(id: ${_this.id}, recipeId: ${_this.recipeId}, equipmentId: ${_this.equipmentId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, userId: ${_this.userId}, sortOrder: ${_this.sortOrder}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $RecipeEquipmentCopyWith<$Res>  {
  factory $RecipeEquipmentCopyWith(RecipeEquipment value, $Res Function(RecipeEquipment) _then) = _$RecipeEquipmentCopyWithImpl;
@useResult
$Res call({
 String id, String recipeId, String equipmentId, DateTime createdAt, DateTime updatedAt, String? userId, int sortOrder, DateTime? deletedAt
});




}
/// @nodoc
class _$RecipeEquipmentCopyWithImpl<$Res>
    implements $RecipeEquipmentCopyWith<$Res> {
  _$RecipeEquipmentCopyWithImpl(this._self, this._then);

  final RecipeEquipment _self;
  final $Res Function(RecipeEquipment) _then;

/// Create a copy of RecipeEquipment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recipeId = null,Object? equipmentId = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? sortOrder = null,Object? deletedAt = freezed,}) {
  return _then(RecipeEquipment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipeId: null == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String,equipmentId: null == equipmentId ? _self.equipmentId : equipmentId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeEquipment].
extension RecipeEquipmentPatterns on RecipeEquipment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeEquipment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeEquipment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeEquipment value)  $default,){
final _that = this;
switch (_that) {
case _RecipeEquipment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeEquipment value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeEquipment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String recipeId,  String equipmentId,  DateTime createdAt,  DateTime updatedAt,  String? userId,  int sortOrder,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeEquipment() when $default != null:
return $default(_that.id,_that.recipeId,_that.equipmentId,_that.createdAt,_that.updatedAt,_that.userId,_that.sortOrder,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String recipeId,  String equipmentId,  DateTime createdAt,  DateTime updatedAt,  String? userId,  int sortOrder,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _RecipeEquipment():
return $default(_that.id,_that.recipeId,_that.equipmentId,_that.createdAt,_that.updatedAt,_that.userId,_that.sortOrder,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String recipeId,  String equipmentId,  DateTime createdAt,  DateTime updatedAt,  String? userId,  int sortOrder,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _RecipeEquipment() when $default != null:
return $default(_that.id,_that.recipeId,_that.equipmentId,_that.createdAt,_that.updatedAt,_that.userId,_that.sortOrder,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecipeEquipment extends RecipeEquipment {
  const _RecipeEquipment({required this.id, required this.recipeId, required this.equipmentId, required this.createdAt, required this.updatedAt, this.userId, this.sortOrder = 0, this.deletedAt}): super._();
  factory _RecipeEquipment.fromJson(Map<String, dynamic> json) => _$RecipeEquipmentFromJson(json);

@override final  String id;
@override final  String recipeId;
@override final  String equipmentId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? userId;
@override@JsonKey() final  int sortOrder;
@override final  DateTime? deletedAt;

/// Create a copy of RecipeEquipment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeEquipmentCopyWith<_RecipeEquipment> get copyWith => __$RecipeEquipmentCopyWithImpl<_RecipeEquipment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeEquipmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeEquipment&&(identical(other.id, id) || other.id == id)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.equipmentId, equipmentId) || other.equipmentId == equipmentId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,recipeId,equipmentId,createdAt,updatedAt,userId,sortOrder,deletedAt);
}

@override
String toString() {
    return 'RecipeEquipment(id: $id, recipeId: $recipeId, equipmentId: $equipmentId, createdAt: $createdAt, updatedAt: $updatedAt, userId: $userId, sortOrder: $sortOrder, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$RecipeEquipmentCopyWith<$Res> implements $RecipeEquipmentCopyWith<$Res> {
  factory _$RecipeEquipmentCopyWith(_RecipeEquipment value, $Res Function(_RecipeEquipment) _then) = __$RecipeEquipmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String recipeId, String equipmentId, DateTime createdAt, DateTime updatedAt, String? userId, int sortOrder, DateTime? deletedAt
});




}
/// @nodoc
class __$RecipeEquipmentCopyWithImpl<$Res>
    implements _$RecipeEquipmentCopyWith<$Res> {
  __$RecipeEquipmentCopyWithImpl(this._self, this._then);

  final _RecipeEquipment _self;
  final $Res Function(_RecipeEquipment) _then;

/// Create a copy of RecipeEquipment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recipeId = null,Object? equipmentId = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? sortOrder = null,Object? deletedAt = freezed,}) {
  return _then(_RecipeEquipment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipeId: null == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String,equipmentId: null == equipmentId ? _self.equipmentId : equipmentId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
