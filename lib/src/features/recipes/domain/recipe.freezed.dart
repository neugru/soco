// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Recipe {

 String get id; String get title; DateTime get createdAt; DateTime get updatedAt; String? get userId; String? get beanId; double? get doseG; double? get yieldG; int? get targetTimeS; bool get favorite; String? get notes; DateTime? get deletedAt;
/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeCopyWith<Recipe> get copyWith => _$RecipeCopyWithImpl<Recipe>(this as Recipe, _$identity);

  /// Serializes this Recipe to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Recipe;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recipe&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.beanId, _this.beanId) || other.beanId == _this.beanId)&&(identical(other.doseG, _this.doseG) || other.doseG == _this.doseG)&&(identical(other.yieldG, _this.yieldG) || other.yieldG == _this.yieldG)&&(identical(other.targetTimeS, _this.targetTimeS) || other.targetTimeS == _this.targetTimeS)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Recipe;
  return Object.hash(runtimeType,_this.id,_this.title,_this.createdAt,_this.updatedAt,_this.userId,_this.beanId,_this.doseG,_this.yieldG,_this.targetTimeS,_this.favorite,_this.notes,_this.deletedAt);
}

@override
String toString() {
  final _this = this as Recipe;
  return 'Recipe(id: ${_this.id}, title: ${_this.title}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, userId: ${_this.userId}, beanId: ${_this.beanId}, doseG: ${_this.doseG}, yieldG: ${_this.yieldG}, targetTimeS: ${_this.targetTimeS}, favorite: ${_this.favorite}, notes: ${_this.notes}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $RecipeCopyWith<$Res>  {
  factory $RecipeCopyWith(Recipe value, $Res Function(Recipe) _then) = _$RecipeCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime createdAt, DateTime updatedAt, String? userId, String? beanId, double? doseG, double? yieldG, int? targetTimeS, bool favorite, String? notes, DateTime? deletedAt
});




}
/// @nodoc
class _$RecipeCopyWithImpl<$Res>
    implements $RecipeCopyWith<$Res> {
  _$RecipeCopyWithImpl(this._self, this._then);

  final Recipe _self;
  final $Res Function(Recipe) _then;

/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? beanId = freezed,Object? doseG = freezed,Object? yieldG = freezed,Object? targetTimeS = freezed,Object? favorite = null,Object? notes = freezed,Object? deletedAt = freezed,}) {
  return _then(Recipe(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,beanId: freezed == beanId ? _self.beanId : beanId // ignore: cast_nullable_to_non_nullable
as String?,doseG: freezed == doseG ? _self.doseG : doseG // ignore: cast_nullable_to_non_nullable
as double?,yieldG: freezed == yieldG ? _self.yieldG : yieldG // ignore: cast_nullable_to_non_nullable
as double?,targetTimeS: freezed == targetTimeS ? _self.targetTimeS : targetTimeS // ignore: cast_nullable_to_non_nullable
as int?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Recipe].
extension RecipePatterns on Recipe {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Recipe value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Recipe() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Recipe value)  $default,){
final _that = this;
switch (_that) {
case _Recipe():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Recipe value)?  $default,){
final _that = this;
switch (_that) {
case _Recipe() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? beanId,  double? doseG,  double? yieldG,  int? targetTimeS,  bool favorite,  String? notes,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Recipe() when $default != null:
return $default(_that.id,_that.title,_that.createdAt,_that.updatedAt,_that.userId,_that.beanId,_that.doseG,_that.yieldG,_that.targetTimeS,_that.favorite,_that.notes,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? beanId,  double? doseG,  double? yieldG,  int? targetTimeS,  bool favorite,  String? notes,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _Recipe():
return $default(_that.id,_that.title,_that.createdAt,_that.updatedAt,_that.userId,_that.beanId,_that.doseG,_that.yieldG,_that.targetTimeS,_that.favorite,_that.notes,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? beanId,  double? doseG,  double? yieldG,  int? targetTimeS,  bool favorite,  String? notes,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _Recipe() when $default != null:
return $default(_that.id,_that.title,_that.createdAt,_that.updatedAt,_that.userId,_that.beanId,_that.doseG,_that.yieldG,_that.targetTimeS,_that.favorite,_that.notes,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Recipe extends Recipe {
  const _Recipe({required this.id, required this.title, required this.createdAt, required this.updatedAt, this.userId, this.beanId, this.doseG, this.yieldG, this.targetTimeS, this.favorite = false, this.notes, this.deletedAt}): super._();
  factory _Recipe.fromJson(Map<String, dynamic> json) => _$RecipeFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? userId;
@override final  String? beanId;
@override final  double? doseG;
@override final  double? yieldG;
@override final  int? targetTimeS;
@override@JsonKey() final  bool favorite;
@override final  String? notes;
@override final  DateTime? deletedAt;

/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeCopyWith<_Recipe> get copyWith => __$RecipeCopyWithImpl<_Recipe>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Recipe&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.beanId, beanId) || other.beanId == beanId)&&(identical(other.doseG, doseG) || other.doseG == doseG)&&(identical(other.yieldG, yieldG) || other.yieldG == yieldG)&&(identical(other.targetTimeS, targetTimeS) || other.targetTimeS == targetTimeS)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,createdAt,updatedAt,userId,beanId,doseG,yieldG,targetTimeS,favorite,notes,deletedAt);
}

@override
String toString() {
    return 'Recipe(id: $id, title: $title, createdAt: $createdAt, updatedAt: $updatedAt, userId: $userId, beanId: $beanId, doseG: $doseG, yieldG: $yieldG, targetTimeS: $targetTimeS, favorite: $favorite, notes: $notes, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$RecipeCopyWith<$Res> implements $RecipeCopyWith<$Res> {
  factory _$RecipeCopyWith(_Recipe value, $Res Function(_Recipe) _then) = __$RecipeCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, DateTime updatedAt, String? userId, String? beanId, double? doseG, double? yieldG, int? targetTimeS, bool favorite, String? notes, DateTime? deletedAt
});




}
/// @nodoc
class __$RecipeCopyWithImpl<$Res>
    implements _$RecipeCopyWith<$Res> {
  __$RecipeCopyWithImpl(this._self, this._then);

  final _Recipe _self;
  final $Res Function(_Recipe) _then;

/// Create a copy of Recipe
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? beanId = freezed,Object? doseG = freezed,Object? yieldG = freezed,Object? targetTimeS = freezed,Object? favorite = null,Object? notes = freezed,Object? deletedAt = freezed,}) {
  return _then(_Recipe(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,beanId: freezed == beanId ? _self.beanId : beanId // ignore: cast_nullable_to_non_nullable
as String?,doseG: freezed == doseG ? _self.doseG : doseG // ignore: cast_nullable_to_non_nullable
as double?,yieldG: freezed == yieldG ? _self.yieldG : yieldG // ignore: cast_nullable_to_non_nullable
as double?,targetTimeS: freezed == targetTimeS ? _self.targetTimeS : targetTimeS // ignore: cast_nullable_to_non_nullable
as int?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
