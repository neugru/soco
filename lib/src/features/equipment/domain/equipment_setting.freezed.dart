// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'equipment_setting.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EquipmentSetting {

 String get id; String get equipmentId; String get name; SettingValueType get valueType; DateTime get createdAt; DateTime get updatedAt; String? get userId; String? get unit; List<String> get options; String? get defaultValue; int get sortOrder; DateTime? get deletedAt;
/// Create a copy of EquipmentSetting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquipmentSettingCopyWith<EquipmentSetting> get copyWith => _$EquipmentSettingCopyWithImpl<EquipmentSetting>(this as EquipmentSetting, _$identity);

  /// Serializes this EquipmentSetting to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EquipmentSetting;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquipmentSetting&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.equipmentId, _this.equipmentId) || other.equipmentId == _this.equipmentId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.valueType, _this.valueType) || other.valueType == _this.valueType)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.defaultValue, _this.defaultValue) || other.defaultValue == _this.defaultValue)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EquipmentSetting;
  return Object.hash(runtimeType,_this.id,_this.equipmentId,_this.name,_this.valueType,_this.createdAt,_this.updatedAt,_this.userId,_this.unit,const DeepCollectionEquality().hash(_this.options),_this.defaultValue,_this.sortOrder,_this.deletedAt);
}

@override
String toString() {
  final _this = this as EquipmentSetting;
  return 'EquipmentSetting(id: ${_this.id}, equipmentId: ${_this.equipmentId}, name: ${_this.name}, valueType: ${_this.valueType}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, userId: ${_this.userId}, unit: ${_this.unit}, options: ${_this.options}, defaultValue: ${_this.defaultValue}, sortOrder: ${_this.sortOrder}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $EquipmentSettingCopyWith<$Res>  {
  factory $EquipmentSettingCopyWith(EquipmentSetting value, $Res Function(EquipmentSetting) _then) = _$EquipmentSettingCopyWithImpl;
@useResult
$Res call({
 String id, String equipmentId, String name, SettingValueType valueType, DateTime createdAt, DateTime updatedAt, String? userId, String? unit, List<String> options, String? defaultValue, int sortOrder, DateTime? deletedAt
});




}
/// @nodoc
class _$EquipmentSettingCopyWithImpl<$Res>
    implements $EquipmentSettingCopyWith<$Res> {
  _$EquipmentSettingCopyWithImpl(this._self, this._then);

  final EquipmentSetting _self;
  final $Res Function(EquipmentSetting) _then;

/// Create a copy of EquipmentSetting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? equipmentId = null,Object? name = null,Object? valueType = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? unit = freezed,Object? options = null,Object? defaultValue = freezed,Object? sortOrder = null,Object? deletedAt = freezed,}) {
  return _then(EquipmentSetting(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,equipmentId: null == equipmentId ? _self.equipmentId : equipmentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,valueType: null == valueType ? _self.valueType : valueType // ignore: cast_nullable_to_non_nullable
as SettingValueType,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,defaultValue: freezed == defaultValue ? _self.defaultValue : defaultValue // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [EquipmentSetting].
extension EquipmentSettingPatterns on EquipmentSetting {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquipmentSetting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquipmentSetting() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquipmentSetting value)  $default,){
final _that = this;
switch (_that) {
case _EquipmentSetting():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquipmentSetting value)?  $default,){
final _that = this;
switch (_that) {
case _EquipmentSetting() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String equipmentId,  String name,  SettingValueType valueType,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? unit,  List<String> options,  String? defaultValue,  int sortOrder,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquipmentSetting() when $default != null:
return $default(_that.id,_that.equipmentId,_that.name,_that.valueType,_that.createdAt,_that.updatedAt,_that.userId,_that.unit,_that.options,_that.defaultValue,_that.sortOrder,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String equipmentId,  String name,  SettingValueType valueType,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? unit,  List<String> options,  String? defaultValue,  int sortOrder,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _EquipmentSetting():
return $default(_that.id,_that.equipmentId,_that.name,_that.valueType,_that.createdAt,_that.updatedAt,_that.userId,_that.unit,_that.options,_that.defaultValue,_that.sortOrder,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String equipmentId,  String name,  SettingValueType valueType,  DateTime createdAt,  DateTime updatedAt,  String? userId,  String? unit,  List<String> options,  String? defaultValue,  int sortOrder,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _EquipmentSetting() when $default != null:
return $default(_that.id,_that.equipmentId,_that.name,_that.valueType,_that.createdAt,_that.updatedAt,_that.userId,_that.unit,_that.options,_that.defaultValue,_that.sortOrder,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EquipmentSetting extends EquipmentSetting {
  const _EquipmentSetting({required this.id, required this.equipmentId, required this.name, required this.valueType, required this.createdAt, required this.updatedAt, this.userId, this.unit,  List<String> options = const <String>[], this.defaultValue, this.sortOrder = 0, this.deletedAt}): _options = options,super._();
  factory _EquipmentSetting.fromJson(Map<String, dynamic> json) => _$EquipmentSettingFromJson(json);

@override final  String id;
@override final  String equipmentId;
@override final  String name;
@override final  SettingValueType valueType;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? userId;
@override final  String? unit;
 final  List<String> _options;
@override@JsonKey() List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  String? defaultValue;
@override@JsonKey() final  int sortOrder;
@override final  DateTime? deletedAt;

/// Create a copy of EquipmentSetting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquipmentSettingCopyWith<_EquipmentSetting> get copyWith => __$EquipmentSettingCopyWithImpl<_EquipmentSetting>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EquipmentSettingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquipmentSetting&&(identical(other.id, id) || other.id == id)&&(identical(other.equipmentId, equipmentId) || other.equipmentId == equipmentId)&&(identical(other.name, name) || other.name == name)&&(identical(other.valueType, valueType) || other.valueType == valueType)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.unit, unit) || other.unit == unit)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.defaultValue, defaultValue) || other.defaultValue == defaultValue)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,equipmentId,name,valueType,createdAt,updatedAt,userId,unit,const DeepCollectionEquality().hash(_options),defaultValue,sortOrder,deletedAt);
}

@override
String toString() {
    return 'EquipmentSetting(id: $id, equipmentId: $equipmentId, name: $name, valueType: $valueType, createdAt: $createdAt, updatedAt: $updatedAt, userId: $userId, unit: $unit, options: $options, defaultValue: $defaultValue, sortOrder: $sortOrder, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$EquipmentSettingCopyWith<$Res> implements $EquipmentSettingCopyWith<$Res> {
  factory _$EquipmentSettingCopyWith(_EquipmentSetting value, $Res Function(_EquipmentSetting) _then) = __$EquipmentSettingCopyWithImpl;
@override @useResult
$Res call({
 String id, String equipmentId, String name, SettingValueType valueType, DateTime createdAt, DateTime updatedAt, String? userId, String? unit, List<String> options, String? defaultValue, int sortOrder, DateTime? deletedAt
});




}
/// @nodoc
class __$EquipmentSettingCopyWithImpl<$Res>
    implements _$EquipmentSettingCopyWith<$Res> {
  __$EquipmentSettingCopyWithImpl(this._self, this._then);

  final _EquipmentSetting _self;
  final $Res Function(_EquipmentSetting) _then;

/// Create a copy of EquipmentSetting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? equipmentId = null,Object? name = null,Object? valueType = null,Object? createdAt = null,Object? updatedAt = null,Object? userId = freezed,Object? unit = freezed,Object? options = null,Object? defaultValue = freezed,Object? sortOrder = null,Object? deletedAt = freezed,}) {
  return _then(_EquipmentSetting(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,equipmentId: null == equipmentId ? _self.equipmentId : equipmentId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,valueType: null == valueType ? _self.valueType : valueType // ignore: cast_nullable_to_non_nullable
as SettingValueType,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,defaultValue: freezed == defaultValue ? _self.defaultValue : defaultValue // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
