// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Equipment _$EquipmentFromJson(Map<String, dynamic> json) => _Equipment(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$EquipmentTypeEnumMap, json['type']),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  userId: json['user_id'] as String?,
  notes: json['notes'] as String?,
  archived: json['archived'] as bool? ?? false,
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
);

Map<String, dynamic> _$EquipmentToJson(_Equipment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$EquipmentTypeEnumMap[instance.type]!,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'user_id': instance.userId,
      'notes': instance.notes,
      'archived': instance.archived,
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };

const _$EquipmentTypeEnumMap = {
  EquipmentType.espressoMachine: 'espresso_machine',
  EquipmentType.grinder: 'grinder',
  EquipmentType.allInOne: 'all_in_one',
  EquipmentType.brewer: 'brewer',
};
