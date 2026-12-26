// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment_setting.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EquipmentSetting _$EquipmentSettingFromJson(Map<String, dynamic> json) =>
    _EquipmentSetting(
      id: json['id'] as String,
      equipmentId: json['equipment_id'] as String,
      name: json['name'] as String,
      valueType: $enumDecode(_$SettingValueTypeEnumMap, json['value_type']),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userId: json['user_id'] as String?,
      unit: json['unit'] as String?,
      options:
          (json['options'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      defaultValue: json['default_value'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
    );

Map<String, dynamic> _$EquipmentSettingToJson(_EquipmentSetting instance) =>
    <String, dynamic>{
      'id': instance.id,
      'equipment_id': instance.equipmentId,
      'name': instance.name,
      'value_type': _$SettingValueTypeEnumMap[instance.valueType]!,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'user_id': instance.userId,
      'unit': instance.unit,
      'options': instance.options,
      'default_value': instance.defaultValue,
      'sort_order': instance.sortOrder,
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };

const _$SettingValueTypeEnumMap = {
  SettingValueType.number: 'number',
  SettingValueType.integer: 'integer',
  SettingValueType.text: 'text',
  SettingValueType.choice: 'choice',
  SettingValueType.boolean: 'boolean',
};
