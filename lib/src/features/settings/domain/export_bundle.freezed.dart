// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_bundle.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExportBundle {

 int get schemaVersion; DateTime get exportedAt; List<Equipment> get equipment; List<EquipmentSetting> get equipmentSettings; List<Bean> get beans; List<Recipe> get recipes; List<RecipeEquipment> get recipeEquipment; List<RecipeSettingValue> get recipeSettingValues; List<RecipeExtraField> get recipeExtraFields;
/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportBundleCopyWith<ExportBundle> get copyWith => _$ExportBundleCopyWithImpl<ExportBundle>(this as ExportBundle, _$identity);

  /// Serializes this ExportBundle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExportBundle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportBundle&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.exportedAt, _this.exportedAt) || other.exportedAt == _this.exportedAt)&&const DeepCollectionEquality().equals(other.equipment, _this.equipment)&&const DeepCollectionEquality().equals(other.equipmentSettings, _this.equipmentSettings)&&const DeepCollectionEquality().equals(other.beans, _this.beans)&&const DeepCollectionEquality().equals(other.recipes, _this.recipes)&&const DeepCollectionEquality().equals(other.recipeEquipment, _this.recipeEquipment)&&const DeepCollectionEquality().equals(other.recipeSettingValues, _this.recipeSettingValues)&&const DeepCollectionEquality().equals(other.recipeExtraFields, _this.recipeExtraFields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExportBundle;
  return Object.hash(runtimeType,_this.schemaVersion,_this.exportedAt,const DeepCollectionEquality().hash(_this.equipment),const DeepCollectionEquality().hash(_this.equipmentSettings),const DeepCollectionEquality().hash(_this.beans),const DeepCollectionEquality().hash(_this.recipes),const DeepCollectionEquality().hash(_this.recipeEquipment),const DeepCollectionEquality().hash(_this.recipeSettingValues),const DeepCollectionEquality().hash(_this.recipeExtraFields));
}

@override
String toString() {
  final _this = this as ExportBundle;
  return 'ExportBundle(schemaVersion: ${_this.schemaVersion}, exportedAt: ${_this.exportedAt}, equipment: ${_this.equipment}, equipmentSettings: ${_this.equipmentSettings}, beans: ${_this.beans}, recipes: ${_this.recipes}, recipeEquipment: ${_this.recipeEquipment}, recipeSettingValues: ${_this.recipeSettingValues}, recipeExtraFields: ${_this.recipeExtraFields})';
}


}

/// @nodoc
abstract mixin class $ExportBundleCopyWith<$Res>  {
  factory $ExportBundleCopyWith(ExportBundle value, $Res Function(ExportBundle) _then) = _$ExportBundleCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, DateTime exportedAt, List<Equipment> equipment, List<EquipmentSetting> equipmentSettings, List<Bean> beans, List<Recipe> recipes, List<RecipeEquipment> recipeEquipment, List<RecipeSettingValue> recipeSettingValues, List<RecipeExtraField> recipeExtraFields
});




}
/// @nodoc
class _$ExportBundleCopyWithImpl<$Res>
    implements $ExportBundleCopyWith<$Res> {
  _$ExportBundleCopyWithImpl(this._self, this._then);

  final ExportBundle _self;
  final $Res Function(ExportBundle) _then;

/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? exportedAt = null,Object? equipment = null,Object? equipmentSettings = null,Object? beans = null,Object? recipes = null,Object? recipeEquipment = null,Object? recipeSettingValues = null,Object? recipeExtraFields = null,}) {
  return _then(ExportBundle(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as List<Equipment>,equipmentSettings: null == equipmentSettings ? _self.equipmentSettings : equipmentSettings // ignore: cast_nullable_to_non_nullable
as List<EquipmentSetting>,beans: null == beans ? _self.beans : beans // ignore: cast_nullable_to_non_nullable
as List<Bean>,recipes: null == recipes ? _self.recipes : recipes // ignore: cast_nullable_to_non_nullable
as List<Recipe>,recipeEquipment: null == recipeEquipment ? _self.recipeEquipment : recipeEquipment // ignore: cast_nullable_to_non_nullable
as List<RecipeEquipment>,recipeSettingValues: null == recipeSettingValues ? _self.recipeSettingValues : recipeSettingValues // ignore: cast_nullable_to_non_nullable
as List<RecipeSettingValue>,recipeExtraFields: null == recipeExtraFields ? _self.recipeExtraFields : recipeExtraFields // ignore: cast_nullable_to_non_nullable
as List<RecipeExtraField>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportBundle].
extension ExportBundlePatterns on ExportBundle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportBundle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportBundle value)  $default,){
final _that = this;
switch (_that) {
case _ExportBundle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportBundle value)?  $default,){
final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  DateTime exportedAt,  List<Equipment> equipment,  List<EquipmentSetting> equipmentSettings,  List<Bean> beans,  List<Recipe> recipes,  List<RecipeEquipment> recipeEquipment,  List<RecipeSettingValue> recipeSettingValues,  List<RecipeExtraField> recipeExtraFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
return $default(_that.schemaVersion,_that.exportedAt,_that.equipment,_that.equipmentSettings,_that.beans,_that.recipes,_that.recipeEquipment,_that.recipeSettingValues,_that.recipeExtraFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  DateTime exportedAt,  List<Equipment> equipment,  List<EquipmentSetting> equipmentSettings,  List<Bean> beans,  List<Recipe> recipes,  List<RecipeEquipment> recipeEquipment,  List<RecipeSettingValue> recipeSettingValues,  List<RecipeExtraField> recipeExtraFields)  $default,) {final _that = this;
switch (_that) {
case _ExportBundle():
return $default(_that.schemaVersion,_that.exportedAt,_that.equipment,_that.equipmentSettings,_that.beans,_that.recipes,_that.recipeEquipment,_that.recipeSettingValues,_that.recipeExtraFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  DateTime exportedAt,  List<Equipment> equipment,  List<EquipmentSetting> equipmentSettings,  List<Bean> beans,  List<Recipe> recipes,  List<RecipeEquipment> recipeEquipment,  List<RecipeSettingValue> recipeSettingValues,  List<RecipeExtraField> recipeExtraFields)?  $default,) {final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
return $default(_that.schemaVersion,_that.exportedAt,_that.equipment,_that.equipmentSettings,_that.beans,_that.recipes,_that.recipeEquipment,_that.recipeSettingValues,_that.recipeExtraFields);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportBundle extends ExportBundle {
  const _ExportBundle({required this.schemaVersion, required this.exportedAt,  List<Equipment> equipment = const <Equipment>[],  List<EquipmentSetting> equipmentSettings = const <EquipmentSetting>[],  List<Bean> beans = const <Bean>[],  List<Recipe> recipes = const <Recipe>[],  List<RecipeEquipment> recipeEquipment = const <RecipeEquipment>[],  List<RecipeSettingValue> recipeSettingValues = const <RecipeSettingValue>[],  List<RecipeExtraField> recipeExtraFields = const <RecipeExtraField>[]}): _equipment = equipment,_equipmentSettings = equipmentSettings,_beans = beans,_recipes = recipes,_recipeEquipment = recipeEquipment,_recipeSettingValues = recipeSettingValues,_recipeExtraFields = recipeExtraFields,super._();
  factory _ExportBundle.fromJson(Map<String, dynamic> json) => _$ExportBundleFromJson(json);

@override final  int schemaVersion;
@override final  DateTime exportedAt;
 final  List<Equipment> _equipment;
@override@JsonKey() List<Equipment> get equipment {
  if (_equipment is EqualUnmodifiableListView) return _equipment;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_equipment);
}

 final  List<EquipmentSetting> _equipmentSettings;
@override@JsonKey() List<EquipmentSetting> get equipmentSettings {
  if (_equipmentSettings is EqualUnmodifiableListView) return _equipmentSettings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_equipmentSettings);
}

 final  List<Bean> _beans;
@override@JsonKey() List<Bean> get beans {
  if (_beans is EqualUnmodifiableListView) return _beans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_beans);
}

 final  List<Recipe> _recipes;
@override@JsonKey() List<Recipe> get recipes {
  if (_recipes is EqualUnmodifiableListView) return _recipes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipes);
}

 final  List<RecipeEquipment> _recipeEquipment;
@override@JsonKey() List<RecipeEquipment> get recipeEquipment {
  if (_recipeEquipment is EqualUnmodifiableListView) return _recipeEquipment;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipeEquipment);
}

 final  List<RecipeSettingValue> _recipeSettingValues;
@override@JsonKey() List<RecipeSettingValue> get recipeSettingValues {
  if (_recipeSettingValues is EqualUnmodifiableListView) return _recipeSettingValues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipeSettingValues);
}

 final  List<RecipeExtraField> _recipeExtraFields;
@override@JsonKey() List<RecipeExtraField> get recipeExtraFields {
  if (_recipeExtraFields is EqualUnmodifiableListView) return _recipeExtraFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipeExtraFields);
}


/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportBundleCopyWith<_ExportBundle> get copyWith => __$ExportBundleCopyWithImpl<_ExportBundle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportBundleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportBundle&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&const DeepCollectionEquality().equals(other.equipment, _equipment)&&const DeepCollectionEquality().equals(other.equipmentSettings, _equipmentSettings)&&const DeepCollectionEquality().equals(other.beans, _beans)&&const DeepCollectionEquality().equals(other.recipes, _recipes)&&const DeepCollectionEquality().equals(other.recipeEquipment, _recipeEquipment)&&const DeepCollectionEquality().equals(other.recipeSettingValues, _recipeSettingValues)&&const DeepCollectionEquality().equals(other.recipeExtraFields, _recipeExtraFields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,schemaVersion,exportedAt,const DeepCollectionEquality().hash(_equipment),const DeepCollectionEquality().hash(_equipmentSettings),const DeepCollectionEquality().hash(_beans),const DeepCollectionEquality().hash(_recipes),const DeepCollectionEquality().hash(_recipeEquipment),const DeepCollectionEquality().hash(_recipeSettingValues),const DeepCollectionEquality().hash(_recipeExtraFields));
}

@override
String toString() {
    return 'ExportBundle(schemaVersion: $schemaVersion, exportedAt: $exportedAt, equipment: $equipment, equipmentSettings: $equipmentSettings, beans: $beans, recipes: $recipes, recipeEquipment: $recipeEquipment, recipeSettingValues: $recipeSettingValues, recipeExtraFields: $recipeExtraFields)';
}


}

/// @nodoc
abstract mixin class _$ExportBundleCopyWith<$Res> implements $ExportBundleCopyWith<$Res> {
  factory _$ExportBundleCopyWith(_ExportBundle value, $Res Function(_ExportBundle) _then) = __$ExportBundleCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, DateTime exportedAt, List<Equipment> equipment, List<EquipmentSetting> equipmentSettings, List<Bean> beans, List<Recipe> recipes, List<RecipeEquipment> recipeEquipment, List<RecipeSettingValue> recipeSettingValues, List<RecipeExtraField> recipeExtraFields
});




}
/// @nodoc
class __$ExportBundleCopyWithImpl<$Res>
    implements _$ExportBundleCopyWith<$Res> {
  __$ExportBundleCopyWithImpl(this._self, this._then);

  final _ExportBundle _self;
  final $Res Function(_ExportBundle) _then;

/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? exportedAt = null,Object? equipment = null,Object? equipmentSettings = null,Object? beans = null,Object? recipes = null,Object? recipeEquipment = null,Object? recipeSettingValues = null,Object? recipeExtraFields = null,}) {
  return _then(_ExportBundle(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,equipment: null == equipment ? _self._equipment : equipment // ignore: cast_nullable_to_non_nullable
as List<Equipment>,equipmentSettings: null == equipmentSettings ? _self._equipmentSettings : equipmentSettings // ignore: cast_nullable_to_non_nullable
as List<EquipmentSetting>,beans: null == beans ? _self._beans : beans // ignore: cast_nullable_to_non_nullable
as List<Bean>,recipes: null == recipes ? _self._recipes : recipes // ignore: cast_nullable_to_non_nullable
as List<Recipe>,recipeEquipment: null == recipeEquipment ? _self._recipeEquipment : recipeEquipment // ignore: cast_nullable_to_non_nullable
as List<RecipeEquipment>,recipeSettingValues: null == recipeSettingValues ? _self._recipeSettingValues : recipeSettingValues // ignore: cast_nullable_to_non_nullable
as List<RecipeSettingValue>,recipeExtraFields: null == recipeExtraFields ? _self._recipeExtraFields : recipeExtraFields // ignore: cast_nullable_to_non_nullable
as List<RecipeExtraField>,
  ));
}


}

// dart format on
