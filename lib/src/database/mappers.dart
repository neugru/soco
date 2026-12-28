import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';

/// Explicit mappers between Drift SQLite rows and immutable domain entities.
abstract final class DbMappers {
  /// Maps a Drift [EquipmentRow] to a domain [Equipment].
  static Equipment equipmentFromRow(EquipmentRow row) => Equipment(
    id: row.id,
    userId: row.userId,
    name: row.name,
    type: EquipmentType.fromStorageValue(row.type),
    notes: row.notes,
    archived: row.archived,
    createdAt: row.createdAt.toUtc(),
    updatedAt: row.updatedAt.toUtc(),
    deletedAt: row.deletedAt?.toUtc(),
  );

  /// Maps a domain [Equipment] to a Drift companion.
  static EquipmentTableCompanion equipmentToCompanion(Equipment item) =>
      EquipmentTableCompanion(
        id: Value(item.id),
        userId: Value(item.userId),
        name: Value(item.name),
        type: Value(item.type.storageValue),
        notes: Value(item.notes),
        archived: Value(item.archived),
        createdAt: Value(item.createdAt.toUtc()),
        updatedAt: Value(item.updatedAt.toUtc()),
        deletedAt: Value(item.deletedAt?.toUtc()),
      );

  /// Maps a Drift [EquipmentSettingRow] to a domain [EquipmentSetting].
  static EquipmentSetting settingFromRow(EquipmentSettingRow row) {
    final decoded = jsonDecode(row.optionsJson);
    final options = decoded is List
        ? decoded.map((e) => e.toString()).toList()
        : const <String>[];
    return EquipmentSetting(
      id: row.id,
      userId: row.userId,
      equipmentId: row.equipmentId,
      name: row.name,
      valueType: SettingValueType.fromStorageValue(row.valueType),
      unit: row.unit,
      options: options,
      defaultValue: row.defaultValue,
      sortOrder: row.sortOrder,
      createdAt: row.createdAt.toUtc(),
      updatedAt: row.updatedAt.toUtc(),
      deletedAt: row.deletedAt?.toUtc(),
    );
  }

  /// Maps a domain [EquipmentSetting] to a Drift companion.
  static EquipmentSettingsTableCompanion settingToCompanion(
    EquipmentSetting setting,
  ) => EquipmentSettingsTableCompanion(
    id: Value(setting.id),
    userId: Value(setting.userId),
    equipmentId: Value(setting.equipmentId),
    name: Value(setting.name),
    valueType: Value(setting.valueType.storageValue),
    unit: Value(setting.unit),
    optionsJson: Value(jsonEncode(setting.options)),
    defaultValue: Value(setting.defaultValue),
    sortOrder: Value(setting.sortOrder),
    createdAt: Value(setting.createdAt.toUtc()),
    updatedAt: Value(setting.updatedAt.toUtc()),
    deletedAt: Value(setting.deletedAt?.toUtc()),
  );

  /// Maps a Drift [BeanRow] to a domain [Bean].
  static Bean beanFromRow(BeanRow row) => Bean(
    id: row.id,
    userId: row.userId,
    roaster: row.roaster,
    name: row.name,
    origin: row.origin,
    process: row.process,
    roastLevel: row.roastLevel,
    roastDate: row.roastDate?.toUtc(),
    weightG: row.weightG,
    notes: row.notes,
    archived: row.archived,
    createdAt: row.createdAt.toUtc(),
    updatedAt: row.updatedAt.toUtc(),
    deletedAt: row.deletedAt?.toUtc(),
  );

  /// Maps a domain [Bean] to a Drift companion.
  static BeansTableCompanion beanToCompanion(Bean bean) => BeansTableCompanion(
    id: Value(bean.id),
    userId: Value(bean.userId),
    roaster: Value(bean.roaster),
    name: Value(bean.name),
    origin: Value(bean.origin),
    process: Value(bean.process),
    roastLevel: Value(bean.roastLevel),
    roastDate: Value(bean.roastDate?.toUtc()),
    weightG: Value(bean.weightG),
    notes: Value(bean.notes),
    archived: Value(bean.archived),
    createdAt: Value(bean.createdAt.toUtc()),
    updatedAt: Value(bean.updatedAt.toUtc()),
    deletedAt: Value(bean.deletedAt?.toUtc()),
  );

  /// Maps a Drift [RecipeRow] to a domain [Recipe].
  static Recipe recipeFromRow(RecipeRow row) => Recipe(
    id: row.id,
    userId: row.userId,
    beanId: row.beanId,
    title: row.title,
    doseG: row.doseG,
    yieldG: row.yieldG,
    targetTimeS: row.targetTimeS,
    favorite: row.favorite,
    notes: row.notes,
    createdAt: row.createdAt.toUtc(),
    updatedAt: row.updatedAt.toUtc(),
    deletedAt: row.deletedAt?.toUtc(),
  );

  /// Maps a domain [Recipe] to a Drift companion.
  static RecipesTableCompanion recipeToCompanion(Recipe recipe) =>
      RecipesTableCompanion(
        id: Value(recipe.id),
        userId: Value(recipe.userId),
        beanId: Value(recipe.beanId),
        title: Value(recipe.title),
        doseG: Value(recipe.doseG),
        yieldG: Value(recipe.yieldG),
        targetTimeS: Value(recipe.targetTimeS),
        favorite: Value(recipe.favorite),
        notes: Value(recipe.notes),
        createdAt: Value(recipe.createdAt.toUtc()),
        updatedAt: Value(recipe.updatedAt.toUtc()),
        deletedAt: Value(recipe.deletedAt?.toUtc()),
      );

  /// Maps a Drift [RecipeEquipmentRow] to a domain [RecipeEquipment].
  static RecipeEquipment recipeEquipmentFromRow(RecipeEquipmentRow row) =>
      RecipeEquipment(
        id: row.id,
        userId: row.userId,
        recipeId: row.recipeId,
        equipmentId: row.equipmentId,
        sortOrder: row.sortOrder,
        createdAt: row.createdAt.toUtc(),
        updatedAt: row.updatedAt.toUtc(),
        deletedAt: row.deletedAt?.toUtc(),
      );

  /// Maps a domain [RecipeEquipment] to a Drift companion.
  static RecipeEquipmentTableCompanion recipeEquipmentToCompanion(
    RecipeEquipment link,
  ) => RecipeEquipmentTableCompanion(
    id: Value(link.id),
    userId: Value(link.userId),
    recipeId: Value(link.recipeId),
    equipmentId: Value(link.equipmentId),
    sortOrder: Value(link.sortOrder),
    createdAt: Value(link.createdAt.toUtc()),
    updatedAt: Value(link.updatedAt.toUtc()),
    deletedAt: Value(link.deletedAt?.toUtc()),
  );

  /// Maps a Drift [RecipeSettingValueRow] to a domain [RecipeSettingValue].
  static RecipeSettingValue recipeSettingValueFromRow(
    RecipeSettingValueRow row,
  ) => RecipeSettingValue(
    id: row.id,
    userId: row.userId,
    recipeId: row.recipeId,
    equipmentId: row.equipmentId,
    settingId: row.settingId,
    value: row.value,
    settingNameSnapshot: row.settingNameSnapshot,
    unitSnapshot: row.unitSnapshot,
    createdAt: row.createdAt.toUtc(),
    updatedAt: row.updatedAt.toUtc(),
    deletedAt: row.deletedAt?.toUtc(),
  );

  /// Maps a domain [RecipeSettingValue] to a Drift companion.
  static RecipeSettingValuesTableCompanion recipeSettingValueToCompanion(
    RecipeSettingValue val,
  ) => RecipeSettingValuesTableCompanion(
    id: Value(val.id),
    userId: Value(val.userId),
    recipeId: Value(val.recipeId),
    equipmentId: Value(val.equipmentId),
    settingId: Value(val.settingId),
    value: Value(val.value),
    settingNameSnapshot: Value(val.settingNameSnapshot),
    unitSnapshot: Value(val.unitSnapshot),
    createdAt: Value(val.createdAt.toUtc()),
    updatedAt: Value(val.updatedAt.toUtc()),
    deletedAt: Value(val.deletedAt?.toUtc()),
  );

  /// Maps a Drift [RecipeExtraFieldRow] to a domain [RecipeExtraField].
  static RecipeExtraField recipeExtraFieldFromRow(RecipeExtraFieldRow row) =>
      RecipeExtraField(
        id: row.id,
        userId: row.userId,
        recipeId: row.recipeId,
        label: row.label,
        value: row.value,
        sortOrder: row.sortOrder,
        createdAt: row.createdAt.toUtc(),
        updatedAt: row.updatedAt.toUtc(),
        deletedAt: row.deletedAt?.toUtc(),
      );

  /// Maps a domain [RecipeExtraField] to a Drift companion.
  static RecipeExtraFieldsTableCompanion recipeExtraFieldToCompanion(
    RecipeExtraField field,
  ) => RecipeExtraFieldsTableCompanion(
    id: Value(field.id),
    userId: Value(field.userId),
    recipeId: Value(field.recipeId),
    label: Value(field.label),
    value: Value(field.value),
    sortOrder: Value(field.sortOrder),
    createdAt: Value(field.createdAt.toUtc()),
    updatedAt: Value(field.updatedAt.toUtc()),
    deletedAt: Value(field.deletedAt?.toUtc()),
  );
}
