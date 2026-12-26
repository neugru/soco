import 'package:drift/drift.dart';

/// Offline-first sync outbox queue written atomically alongside every local
/// entity mutation.
@DataClassName('SyncOutboxRow')
@TableIndex(name: 'idx_sync_outbox_entity', columns: {#entityType, #entityId})
class SyncOutboxTable extends Table {
  @override
  String get tableName => 'sync_outbox';

  /// Client-generated UUID for this outbox item.
  TextColumn get id => text()();

  /// Synced table name (e.g. `equipment`, `beans`, `recipes`).
  TextColumn get entityType => text()();

  /// UUID of the mutated entity row.
  TextColumn get entityId => text()();

  /// Sync operation (`upsert` for create, update, and soft-delete tombstones).
  TextColumn get operation => text().withDefault(const Constant('upsert'))();

  /// Serialized snake_case JSON payload representing the mutated row.
  TextColumn get payloadJson => text()();

  /// UTC timestamp when the mutation was queued.
  DateTimeColumn get createdAt => dateTime()();

  /// Number of failed push attempts.
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Optional earliest UTC time for next retry backoff.
  DateTimeColumn get nextRetryAt => dateTime().nullable()();

  /// Sanitized error message from the last failed attempt.
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
