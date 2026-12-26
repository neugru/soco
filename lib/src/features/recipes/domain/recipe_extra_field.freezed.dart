// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_extra_field.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecipeExtraField {

 String get id; String get recipeId; String get label; String get value; DateTime get createdAt; DateTime get updatedAt; String? get userId; int get sortOrder; DateTime? get deletedAt;
/// Create a copy of RecipeExtraField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeExtraFieldCopyWith<RecipeExtraField> get copyWith => _$RecipeExtraFieldCopyWithImpl<RecipeExtraField>(this as RecipeExtraField, _$identity);

  /// Serializes this RecipeExtraField to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecipeExtraField;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeExtraField&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecipeExtraField;
  return Object.hash(runtimeType,_this.id,_this.recipeId,_this.label,_this.value,_this.createdAt,_this.updatedAt,_this.userId,_this.sortOrder,_this.deletedAt);
}

@override
String toString() {
  final _this = this as RecipeExtraField;
  return 'RecipeExtraField(id: ${_this.id}, recipeId: ${_this.recipeId}, label: ${_this.label}, value: ${_this.value}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, userId: ${_this.userId}, sortOrder: ${_this.sortOrder}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $RecipeExtraFieldCopyWith<$Res>  {
  factory $RecipeExtraFieldCopyWith(RecipeExtraField value, $Res Function(RecipeExtraField) _then) = _$RecipeExtraFieldCopyWithImpl;
@useResult
$Res call({
 String id, String recipeId, String label, String value, DateTime createdAt, DateTime updatedAt, String? userId, int sortOrder, DateTime? deletedAt
});




}
/// @nodoc
class _$RecipeExtraFieldCopyWithImpl<$Res>
    implements $RecipeExtraFieldCopyWith<$Res> {
  _$RecipeExtraFieldCopyWithImpl(this._self, this._then);

  final RecipeExtraField _self;
  final $Res Function(RecipeExtraField) _then;

/// Create a copy of RecipeExtraField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recipeId = null,Object? label = null,Object? value = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? sortOrder = null,Object? deletedAt = freezed,}) {
  return _then(RecipeExtraField(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipeId: null == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeExtraField].
extension RecipeExtraFieldPatterns on RecipeExtraField {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeExtraField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeExtraField() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeExtraField value)  $default,){
final _that = this;
switch (_that) {
case _RecipeExtraField():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeExtraField value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeExtraField() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String recipeId,  String label,  String value,  DateTime createdAt,  DateTime updatedAt,  String? userId,  int sortOrder,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeExtraField() when $default != null:
return $default(_that.id,_that.recipeId,_that.label,_that.value,_that.createdAt,_that.updatedAt,_that.userId,_that.sortOrder,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String recipeId,  String label,  String value,  DateTime createdAt,  DateTime updatedAt,  String? userId,  int sortOrder,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _RecipeExtraField():
return $default(_that.id,_that.recipeId,_that.label,_that.value,_that.createdAt,_that.updatedAt,_that.userId,_that.sortOrder,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String recipeId,  String label,  String value,  DateTime createdAt,  DateTime updatedAt,  String? userId,  int sortOrder,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _RecipeExtraField() when $default != null:
return $default(_that.id,_that.recipeId,_that.label,_that.value,_that.createdAt,_that.updatedAt,_that.userId,_that.sortOrder,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecipeExtraField extends RecipeExtraField {
  const _RecipeExtraField({required this.id, required this.recipeId, required this.label, required this.value, required this.createdAt, required this.updatedAt, this.userId, this.sortOrder = 0, this.deletedAt}): super._();
  factory _RecipeExtraField.fromJson(Map<String, dynamic> json) => _$RecipeExtraFieldFromJson(json);

@override final  String id;
@override final  String recipeId;
@override final  String label;
@override final  String value;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? userId;
@override@JsonKey() final  int sortOrder;
@override final  DateTime? deletedAt;

/// Create a copy of RecipeExtraField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeExtraFieldCopyWith<_RecipeExtraField> get copyWith => __$RecipeExtraFieldCopyWithImpl<_RecipeExtraField>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeExtraFieldToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeExtraField&&(identical(other.id, id) || other.id == id)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,recipeId,label,value,createdAt,updatedAt,userId,sortOrder,deletedAt);
}

@override
String toString() {
    return 'RecipeExtraField(id: $id, recipeId: $recipeId, label: $label, value: $value, createdAt: $createdAt, updatedAt: $updatedAt, userId: $userId, sortOrder: $sortOrder, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$RecipeExtraFieldCopyWith<$Res> implements $RecipeExtraFieldCopyWith<$Res> {
  factory _$RecipeExtraFieldCopyWith(_RecipeExtraField value, $Res Function(_RecipeExtraField) _then) = __$RecipeExtraFieldCopyWithImpl;
@override @useResult
$Res call({
 String id, String recipeId, String label, String value, DateTime createdAt, DateTime updatedAt, String? userId, int sortOrder, DateTime? deletedAt
});




}
/// @nodoc
class __$RecipeExtraFieldCopyWithImpl<$Res>
    implements _$RecipeExtraFieldCopyWith<$Res> {
  __$RecipeExtraFieldCopyWithImpl(this._self, this._then);

  final _RecipeExtraField _self;
  final $Res Function(_RecipeExtraField) _then;

/// Create a copy of RecipeExtraField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recipeId = null,Object? label = null,Object? value = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? sortOrder = null,Object? deletedAt = freezed,}) {
  return _then(_RecipeExtraField(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipeId: null == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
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
