// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_extra_field.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipeExtraField _$RecipeExtraFieldFromJson(Map<String, dynamic> json) =>
    _RecipeExtraField(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      label: json['label'] as String,
      value: json['value'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userId: json['user_id'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
    );

Map<String, dynamic> _$RecipeExtraFieldToJson(_RecipeExtraField instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipe_id': instance.recipeId,
      'label': instance.label,
      'value': instance.value,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'user_id': instance.userId,
      'sort_order': instance.sortOrder,
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };
