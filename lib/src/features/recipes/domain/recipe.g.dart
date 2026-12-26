// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Recipe _$RecipeFromJson(Map<String, dynamic> json) => _Recipe(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  userId: json['user_id'] as String?,
  beanId: json['bean_id'] as String?,
  doseG: (json['dose_g'] as num?)?.toDouble(),
  yieldG: (json['yield_g'] as num?)?.toDouble(),
  targetTimeS: (json['target_time_s'] as num?)?.toInt(),
  favorite: json['favorite'] as bool? ?? false,
  notes: json['notes'] as String?,
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
);

Map<String, dynamic> _$RecipeToJson(_Recipe instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'user_id': instance.userId,
  'bean_id': instance.beanId,
  'dose_g': instance.doseG,
  'yield_g': instance.yieldG,
  'target_time_s': instance.targetTimeS,
  'favorite': instance.favorite,
  'notes': instance.notes,
  'deleted_at': instance.deletedAt?.toIso8601String(),
};
