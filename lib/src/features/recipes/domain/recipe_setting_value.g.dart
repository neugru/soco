// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_setting_value.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipeSettingValue _$RecipeSettingValueFromJson(Map<String, dynamic> json) =>
    _RecipeSettingValue(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      equipmentId: json['equipment_id'] as String,
      settingId: json['setting_id'] as String,
      value: json['value'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userId: json['user_id'] as String?,
      settingNameSnapshot: json['setting_name_snapshot'] as String?,
      unitSnapshot: json['unit_snapshot'] as String?,
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
    );

Map<String, dynamic> _$RecipeSettingValueToJson(_RecipeSettingValue instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipe_id': instance.recipeId,
      'equipment_id': instance.equipmentId,
      'setting_id': instance.settingId,
      'value': instance.value,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'user_id': instance.userId,
      'setting_name_snapshot': instance.settingNameSnapshot,
      'unit_snapshot': instance.unitSnapshot,
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };
