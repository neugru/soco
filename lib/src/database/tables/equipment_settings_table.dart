import 'package:drift/drift.dart';
import 'package:soco/src/database/tables/equipment_table.dart';

/// Local SQLite table storing user-defined custom settings per equipment item.
@DataClassName('EquipmentSettingRow')
@TableIndex(
  name: 'idx_equipment_settings_user_updated',
  columns: {#userId, #updatedAt},
)
@TableIndex(
  name: 'idx_equipment_settings_equipment_id',
  columns: {#equipmentId},
)
class EquipmentSettingsTable extends Table {
  @override
  String get tableName => 'equipment_settings';

  /// Client-generated UUID primary key.
  TextColumn get id => text()();

  /// Owner user UUID (`null` in guest/local-only mode).
  TextColumn get userId => text().nullable()();

  /// Parent equipment UUID.
  TextColumn get equipmentId => text().references(EquipmentTable, #id)();

  /// Custom setting name.
  TextColumn get name => text()();

  /// Value type (`number`, `integer`, `text`, `choice`, `boolean`).
  TextColumn get valueType => text()();

  /// Optional display unit label (e.g. `°C`, `bar`, `clicks`).
  TextColumn get unit => text().nullable()();

  /// JSON-encoded array of choice options.
  TextColumn get optionsJson => text().withDefault(const Constant('[]'))();

  /// Optional default value string.
  TextColumn get defaultValue => text().nullable()();

  /// Display order within parent equipment.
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
