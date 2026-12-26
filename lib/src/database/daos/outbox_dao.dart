// Drift accessor codegen expects explicit constructor name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:soco/src/core/domain/id_generator.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/database/tables/sync_outbox_table.dart';
import 'package:soco/src/database/tables/sync_state_table.dart';

part 'outbox_dao.g.dart';

/// Canonical table/entity type keys written to `sync_outbox` and `sync_state`.
abstract final class SyncEntityType {
  /// `equipment` table key.
  static const String equipment = 'equipment';

  /// `equipment_settings` table key.
  static const String equipmentSettings = 'equipment_settings';

  /// `beans` table key.
  static const String beans = 'beans';

  /// `recipes` table key.
  static const String recipes = 'recipes';

  /// `recipe_equipment` table key.
  static const String recipeEquipment = 'recipe_equipment';

  /// `recipe_setting_values` table key.
  static const String recipeSettingValues = 'recipe_setting_values';

  /// `recipe_extra_fields` table key.
  static const String recipeExtraFields = 'recipe_extra_fields';
}

/// Data access object managing the atomic offline-first `sync_outbox` queue
/// and `sync_state` pull cursors.
@DriftAccessor(tables: [SyncOutboxTable, SyncStateTable])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  /// Creates an [OutboxDao] attached to [attachedDatabase].
  OutboxDao(super.attachedDatabase, {IdGenerator? idGenerator})
    : _idGenerator = idGenerator ?? const UuidIdGenerator();

  final IdGenerator _idGenerator;

  /// Enqueues an idempotent `upsert` entry for `(entityType, entityId)`.
  ///
  /// Must be called inside the caller's `db.transaction(...)` alongside the
  /// entity table write. Coalesces any existing unsent entry for the same
  /// `(entityType, entityId)` so repeated offline edits produce a single
  /// up-to-date push payload.
  Future<void> enqueueUpsert({
    required String entityType,
    required String entityId,
    required Map<String, dynamic> payload,
    required DateTime now,
  }) async {
    final utcNow = now.toUtc();
    final encoded = jsonEncode(payload);
    final existing =
        await (select(syncOutboxTable)..where(
              (row) =>
                  row.entityType.equals(entityType) &
                  row.entityId.equals(entityId),
            ))
            .getSingleOrNull();

    if (existing != null) {
      await (update(
        syncOutboxTable,
      )..where((row) => row.id.equals(existing.id))).write(
        SyncOutboxTableCompanion(
          operation: const Value('upsert'),
          payloadJson: Value(encoded),
          createdAt: Value(utcNow),
          attempts: const Value(0),
          nextRetryAt: const Value(null),
          lastError: const Value(null),
        ),
      );
      return;
    }

    await into(syncOutboxTable).insert(
      SyncOutboxTableCompanion.insert(
        id: _idGenerator.newId(),
        entityType: entityType,
        entityId: entityId,
        payloadJson: encoded,
        createdAt: utcNow,
      ),
    );
  }

  /// Returns all queued outbox rows ordered by creation time.
  Future<List<SyncOutboxRow>> getPendingEntries() {
    return (select(
      syncOutboxTable,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
  }

  /// Watches the count of unsent outbox items.
  Stream<int> watchPendingCount() {
    final countExp = syncOutboxTable.id.count();
    final query = selectOnly(syncOutboxTable)..addColumns([countExp]);
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }

  /// Deletes all rows from `sync_outbox` and `sync_state`.
  Future<void> clearAll() async {
    await delete(syncOutboxTable).go();
    await delete(syncStateTable).go();
  }
}
