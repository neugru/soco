import 'package:drift/drift.dart';
import 'package:soco/src/database/tables/equipment_settings_table.dart';
import 'package:soco/src/database/tables/equipment_table.dart';
import 'package:soco/src/database/tables/recipes_table.dart';

/// Local SQLite table storing configured equipment setting values per recipe.
@DataClassName('RecipeSettingValueRow')
@TableIndex(
  name: 'idx_recipe_setting_values_user_updated',
  columns: {#userId, #updatedAt},
)
@TableIndex(name: 'idx_recipe_setting_values_recipe_id', columns: {#recipeId})
@TableIndex(
  name: 'idx_recipe_setting_values_equipment_id',
  columns: {#equipmentId},
)
@TableIndex(name: 'idx_recipe_setting_values_setting_id', columns: {#settingId})
class RecipeSettingValuesTable extends Table {
  @override
  String get tableName => 'recipe_setting_values';

  /// Client-generated UUID primary key.
  TextColumn get id => text()();

  /// Owner user UUID (`null` in guest/local-only mode).
  TextColumn get userId => text().nullable()();

  /// Parent recipe UUID.
  TextColumn get recipeId => text().references(RecipesTable, #id)();

  /// Attached equipment UUID.
  TextColumn get equipmentId => text().references(EquipmentTable, #id)();

  /// Custom setting UUID.
  TextColumn get settingId => text().references(EquipmentSettingsTable, #id)();

  /// Saved value string.
  TextColumn get value => text()();

  /// Snapshot of setting name so soft-deleted settings stay readable.
  TextColumn get settingNameSnapshot => text().nullable()();

  /// Snapshot of unit label so soft-deleted settings stay readable.
  TextColumn get unitSnapshot => text().nullable()();

  /// UTC creation timestamp.
  DateTimeColumn get createdAt => dateTime()();

  /// UTC last-updated timestamp.
  DateTimeColumn get updatedAt => dateTime()();

  /// Nullable UTC soft-delete tombstone.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
