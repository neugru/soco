import 'package:drift/drift.dart';

/// Local SQLite table storing user-owned coffee equipment.
@DataClassName('EquipmentRow')
@TableIndex(name: 'idx_equipment_user_updated', columns: {#userId, #updatedAt})
class EquipmentTable extends Table {
  @override
  String get tableName => 'equipment';

  /// Client-generated UUID primary key.
  TextColumn get id => text()();

  /// Owner user UUID (`null` in guest/local-only mode).
  TextColumn get userId => text().nullable()();

  /// User-facing equipment name.
  TextColumn get name => text()();

  /// Equipment type (`espresso_machine`, `grinder`, `all_in_one`, `brewer`).
  TextColumn get type => text()();

  /// Optional equipment notes.
  TextColumn get notes => text().nullable()();

  /// Whether archived from active pickers/lists.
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
