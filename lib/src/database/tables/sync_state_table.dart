import 'package:drift/drift.dart';

/// Stores per-table incremental pull cursors and sync telemetry.
@DataClassName('SyncStateRow')
class SyncStateTable extends Table {
  @override
  String get tableName => 'sync_state';

  /// Synced table name primary key.
  TextColumn get entityType => text()();

  /// Last fully committed pull cursor timestamp (UTC).
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  /// Timestamp of the last sync attempt (UTC).
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();

  /// Sanitized error message from the last failed pull, if any.
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entityType};
}
