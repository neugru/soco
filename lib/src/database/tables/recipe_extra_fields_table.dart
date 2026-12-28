import 'package:drift/drift.dart';
import 'package:soco/src/database/tables/recipes_table.dart';

/// Local SQLite table storing lightweight freeform label/value extra fields
/// directly on a recipe.
@DataClassName('RecipeExtraFieldRow')
@TableIndex(
  name: 'idx_recipe_extra_fields_user_updated',
  columns: {#userId, #updatedAt},
)
@TableIndex(name: 'idx_recipe_extra_fields_recipe_id', columns: {#recipeId})
class RecipeExtraFieldsTable extends Table {
  @override
  String get tableName => 'recipe_extra_fields';

  /// Client-generated UUID primary key.
  TextColumn get id => text()();

  /// Owner user UUID (`null` in guest/local-only mode).
  TextColumn get userId => text().nullable()();

  /// Parent recipe UUID.
  TextColumn get recipeId => text().references(RecipesTable, #id)();

  /// Freeform field label (e.g. `WDT`, `Paper filter`, `Bloom`).
  TextColumn get label => text()();

  /// Freeform field value.
  TextColumn get value => text()();

  /// Display order within the recipe.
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
