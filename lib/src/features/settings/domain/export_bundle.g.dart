// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_bundle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExportBundle _$ExportBundleFromJson(Map<String, dynamic> json) =>
    _ExportBundle(
      schemaVersion: (json['schema_version'] as num).toInt(),
      exportedAt: DateTime.parse(json['exported_at'] as String),
      equipment:
          (json['equipment'] as List<dynamic>?)
              ?.map((e) => Equipment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Equipment>[],
      equipmentSettings:
          (json['equipment_settings'] as List<dynamic>?)
              ?.map((e) => EquipmentSetting.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <EquipmentSetting>[],
      beans:
          (json['beans'] as List<dynamic>?)
              ?.map((e) => Bean.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Bean>[],
      recipes:
          (json['recipes'] as List<dynamic>?)
              ?.map((e) => Recipe.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Recipe>[],
      recipeEquipment:
          (json['recipe_equipment'] as List<dynamic>?)
              ?.map((e) => RecipeEquipment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RecipeEquipment>[],
      recipeSettingValues:
          (json['recipe_setting_values'] as List<dynamic>?)
              ?.map(
                (e) => RecipeSettingValue.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <RecipeSettingValue>[],
      recipeExtraFields:
          (json['recipe_extra_fields'] as List<dynamic>?)
              ?.map((e) => RecipeExtraField.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RecipeExtraField>[],
    );

Map<String, dynamic> _$ExportBundleToJson(
  _ExportBundle instance,
) => <String, dynamic>{
  'schema_version': instance.schemaVersion,
  'exported_at': instance.exportedAt.toIso8601String(),
  'equipment': instance.equipment.map((e) => e.toJson()).toList(),
  'equipment_settings': instance.equipmentSettings
      .map((e) => e.toJson())
      .toList(),
  'beans': instance.beans.map((e) => e.toJson()).toList(),
  'recipes': instance.recipes.map((e) => e.toJson()).toList(),
  'recipe_equipment': instance.recipeEquipment.map((e) => e.toJson()).toList(),
  'recipe_setting_values': instance.recipeSettingValues
      .map((e) => e.toJson())
      .toList(),
  'recipe_extra_fields': instance.recipeExtraFields
      .map((e) => e.toJson())
      .toList(),
};
