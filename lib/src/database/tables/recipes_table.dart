import 'package:drift/drift.dart';
import 'package:soco/src/database/tables/beans_table.dart';

/// Local SQLite table storing dialed-in coffee recipes.
@DataClassName('RecipeRow')
@TableIndex(name: 'idx_recipes_user_updated', columns: {#userId, #updatedAt})
@TableIndex(name: 'idx_recipes_bean_id', columns: {#beanId})
class RecipesTable extends Table {
  @override
  String get tableName => 'recipes';

  /// Client-generated UUID primary key.
  TextColumn get id => text()();

  /// Owner user UUID (`null` in guest/local-only mode).
  TextColumn get userId => text().nullable()();

  /// Optional linked bean UUID.
  TextColumn get beanId => text().nullable().references(BeansTable, #id)();

  /// Recipe title.
  TextColumn get title => text()();

  /// Permanent nullable dose in grams.
  RealColumn get doseG => real().nullable()();

  /// Permanent nullable yield in grams.
  RealColumn get yieldG => real().nullable()();

  /// Permanent nullable target extraction/brew time in seconds.
  IntColumn get targetTimeS => integer().nullable()();

  /// Whether starred as a favorite.
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();

  /// Optional notes.
  TextColumn get notes => text().nullable()();

  /// UTC creation timestamp.
  DateTimeColumn get createdAt => dateTime()();

  /// UTC last-updated timestamp.
  DateTimeColumn get updatedAt => dateTime()();

  /// Nullable UTC soft-delete tombstone.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
