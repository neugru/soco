import 'package:drift/drift.dart';
import 'package:soco/src/database/tables/equipment_table.dart';
import 'package:soco/src/database/tables/recipes_table.dart';

/// Local SQLite join table linking attached equipment items to recipes.
@DataClassName('RecipeEquipmentRow')
@TableIndex(
  name: 'idx_recipe_equipment_user_updated',
  columns: {#userId, #updatedAt},
)
@TableIndex(name: 'idx_recipe_equipment_recipe_id', columns: {#recipeId})
@TableIndex(name: 'idx_recipe_equipment_equipment_id', columns: {#equipmentId})
class RecipeEquipmentTable extends Table {
  @override
  String get tableName => 'recipe_equipment';

  /// Client-generated UUID primary key.
  TextColumn get id => text()();

  /// Owner user UUID (`null` in guest/local-only mode).
  TextColumn get userId => text().nullable()();

  /// Parent recipe UUID.
  TextColumn get recipeId => text().references(RecipesTable, #id)();

  /// Attached equipment UUID.
  TextColumn get equipmentId => text().references(EquipmentTable, #id)();

  /// Display ordering within the recipe.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// UTC creation timestamp.
  DateTimeColumn get createdAt => dateTime()();

  /// UTC last-updated timestamp.
  DateTimeColumn get updatedAt => dateTime()();

  /// Nullable UTC soft-delete tombstone.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
