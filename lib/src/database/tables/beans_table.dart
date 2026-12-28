import 'package:drift/drift.dart';

/// Local SQLite table storing reusable coffee beans.
@DataClassName('BeanRow')
@TableIndex(name: 'idx_beans_user_updated', columns: {#userId, #updatedAt})
class BeansTable extends Table {
  @override
  String get tableName => 'beans';

  /// Client-generated UUID primary key.
  TextColumn get id => text()();

  /// Owner user UUID (`null` in guest/local-only mode).
  TextColumn get userId => text().nullable()();

  /// Roaster name.
  TextColumn get roaster => text()();

  /// Bean/lot name.
  TextColumn get name => text()();

  /// Optional origin label.
  TextColumn get origin => text().nullable()();

  /// Optional processing method.
  TextColumn get process => text().nullable()();

  /// Optional roast level.
  TextColumn get roastLevel => text().nullable()();

  /// Optional roast date (UTC).
  DateTimeColumn get roastDate => dateTime().nullable()();

  /// Optional bag weight in grams.
  RealColumn get weightG => real().nullable()();

  /// Optional tasting notes.
  TextColumn get notes => text().nullable()();

  /// Whether archived from active lists.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// UTC creation timestamp.
  DateTimeColumn get createdAt => dateTime()();

  /// UTC last-updated timestamp.
  DateTimeColumn get updatedAt => dateTime()();

  /// Nullable UTC soft-delete tombstone.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
