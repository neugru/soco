// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_equipment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipeEquipment _$RecipeEquipmentFromJson(Map<String, dynamic> json) =>
    _RecipeEquipment(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      equipmentId: json['equipment_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userId: json['user_id'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
    );

Map<String, dynamic> _$RecipeEquipmentToJson(_RecipeEquipment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipe_id': instance.recipeId,
      'equipment_id': instance.equipmentId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'user_id': instance.userId,
      'sort_order': instance.sortOrder,
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };
