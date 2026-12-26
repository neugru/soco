// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bean.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Bean _$BeanFromJson(Map<String, dynamic> json) => _Bean(
  id: json['id'] as String,
  roaster: json['roaster'] as String,
  name: json['name'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  userId: json['user_id'] as String?,
  origin: json['origin'] as String?,
  process: json['process'] as String?,
  roastLevel: json['roast_level'] as String?,
  roastDate: json['roast_date'] == null
      ? null
      : DateTime.parse(json['roast_date'] as String),
  weightG: (json['weight_g'] as num?)?.toDouble(),
  notes: json['notes'] as String?,
  archived: json['archived'] as bool? ?? false,
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
);

Map<String, dynamic> _$BeanToJson(_Bean instance) => <String, dynamic>{
  'id': instance.id,
  'roaster': instance.roaster,
  'name': instance.name,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'user_id': instance.userId,
  'origin': instance.origin,
  'process': instance.process,
  'roast_level': instance.roastLevel,
  'roast_date': instance.roastDate?.toIso8601String(),
  'weight_g': instance.weightG,
  'notes': instance.notes,
  'archived': instance.archived,
  'deleted_at': instance.deletedAt?.toIso8601String(),
};
