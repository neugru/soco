import 'package:drift/drift.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/database/daos/outbox_dao.dart';
import 'package:soco/src/database/mappers.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_repository.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';

/// Offline-first Drift [EquipmentRepository] writing atomically to SQLite and
/// `sync_outbox`.
class DriftEquipmentRepository implements EquipmentRepository {
  /// Creates a [DriftEquipmentRepository] backed by [_db].
  new(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Equipment>> watchAll({bool includeArchived = false}) {
    final query = _db.select(_db.equipmentTable)
      ..where((t) {
        final notDeleted = t.deletedAt.isNull();
        return includeArchived
            ? notDeleted
            : notDeleted & t.archived.equals(false);
      })
      ..orderBy([(t) => OrderingTerm.asc(t.name.lower())]);
    return query.watch().map(
      (rows) => rows.map(DbMappers.equipmentFromRow).toList(),
    );
  }

  @override
  Stream<Equipment?> watchById(String id) {
    final query = _db.select(_db.equipmentTable)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : DbMappers.equipmentFromRow(row),
    );
  }

  @override
  Stream<EquipmentWithSettings?> watchWithSettings(
    String id, {
    bool includeDeletedSettings = false,
  }) {
    return _db.watchTables(
      [_db.equipmentTable, _db.equipmentSettingsTable],
      () async {
        final row =
            await (_db.select(_db.equipmentTable)
                  ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
                .getSingleOrNull();
        if (row == null) return null;
        final settingRows =
            await (_db.select(_db.equipmentSettingsTable)
                  ..where((t) {
                    final byEq = t.equipmentId.equals(id);
                    return includeDeletedSettings
                        ? byEq
                        : byEq & t.deletedAt.isNull();
                  })
                  ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
                .get();
        return EquipmentWithSettings(
          equipment: DbMappers.equipmentFromRow(row),
          settings: settingRows.map(DbMappers.settingFromRow).toList(),
        );
      },
    );
  }

  @override
  Stream<List<EquipmentWithSettings>> watchAllWithSettings({
    bool includeArchived = false,
  }) {
    return _db.watchTables(
      [_db.equipmentTable, _db.equipmentSettingsTable],
      () async {
        final eqRows =
            await (_db.select(_db.equipmentTable)
                  ..where((t) {
                    final notDeleted = t.deletedAt.isNull();
                    return includeArchived
                        ? notDeleted
                        : notDeleted & t.archived.equals(false);
                  })
                  ..orderBy([(t) => OrderingTerm.asc(t.name.lower())]))
                .get();
        if (eqRows.isEmpty) return const <EquipmentWithSettings>[];

        final eqIds = eqRows.map((e) => e.id).toList();
        final settingRows =
            await (_db.select(_db.equipmentSettingsTable)
                  ..where(
                    (t) => t.equipmentId.isIn(eqIds) & t.deletedAt.isNull(),
                  )
                  ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
                .get();

        final grouped = <String, List<EquipmentSetting>>{};
        for (final row in settingRows) {
          grouped
              .putIfAbsent(row.equipmentId, () => [])
              .add(DbMappers.settingFromRow(row));
        }

        return [
          for (final eqRow in eqRows)
            EquipmentWithSettings(
              equipment: DbMappers.equipmentFromRow(eqRow),
              settings: grouped[eqRow.id] ?? const <EquipmentSetting>[],
            ),
        ];
      },
    );
  }

  @override
  Future<void> saveWithSettings({
    required Equipment equipment,
    required List<EquipmentSetting> activeSettings,
  }) async {
    final eqError = equipment.validate();
    if (eqError != null) throw eqError;
    for (final setting in activeSettings) {
      final settingError = setting.validateDefinition();
      if (settingError != null) throw settingError;
    }

    final now = DateTime.now().toUtc();
    final updatedEquipment = equipment.copyWith(updatedAt: now);

    await _db.transaction(() async {
      await _db
          .into(_db.equipmentTable)
          .insertOnConflictUpdate(
            DbMappers.equipmentToCompanion(updatedEquipment),
          );
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.equipment,
        entityId: updatedEquipment.id,
        payload: updatedEquipment.toJson(),
        now: now,
      );

      final existingRows =
          await (_db.select(_db.equipmentSettingsTable)..where(
                (t) =>
                    t.equipmentId.equals(equipment.id) & t.deletedAt.isNull(),
              ))
              .get();
      final incomingIds = activeSettings.map((s) => s.id).toSet();

      for (final existingRow in existingRows) {
        if (!incomingIds.contains(existingRow.id)) {
          final tombstoned = DbMappers.settingFromRow(existingRow)
              .copyWith(deletedAt: now, updatedAt: now);
          await _db
              .into(_db.equipmentSettingsTable)
              .insertOnConflictUpdate(DbMappers.settingToCompanion(tombstoned));
          await _db.outboxDao.enqueueUpsert(
            entityType: SyncEntityType.equipmentSettings,
            entityId: tombstoned.id,
            payload: tombstoned.toJson(),
            now: now,
          );
        }
      }

      for (var i = 0; i < activeSettings.length; i++) {
        final normalized = activeSettings[i].copyWith(
          equipmentId: updatedEquipment.id,
          sortOrder: i,
          updatedAt: now,
          deletedAt: null,
        );
        await _db
            .into(_db.equipmentSettingsTable)
            .insertOnConflictUpdate(DbMappers.settingToCompanion(normalized));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.equipmentSettings,
          entityId: normalized.id,
          payload: normalized.toJson(),
          now: now,
        );
      }
    });
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.equipmentTable)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existing == null) return;
      final updated = DbMappers.equipmentFromRow(existing)
          .copyWith(archived: archived, updatedAt: now);
      await _db
          .into(_db.equipmentTable)
          .insertOnConflictUpdate(DbMappers.equipmentToCompanion(updated));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.equipment,
        entityId: updated.id,
        payload: updated.toJson(),
        now: now,
      );
    });
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.equipmentTable)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existing == null) return;

      final tombstonedEq = DbMappers.equipmentFromRow(existing)
          .copyWith(deletedAt: now, updatedAt: now);
      await _db
          .into(_db.equipmentTable)
          .insertOnConflictUpdate(DbMappers.equipmentToCompanion(tombstonedEq));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.equipment,
        entityId: tombstonedEq.id,
        payload: tombstonedEq.toJson(),
        now: now,
      );

      final activeSettings = await (_db.select(
        _db.equipmentSettingsTable,
      )..where((t) => t.equipmentId.equals(id) & t.deletedAt.isNull())).get();
      for (final row in activeSettings) {
        final tombstonedSetting = DbMappers.settingFromRow(row)
            .copyWith(deletedAt: now, updatedAt: now);
        await _db
            .into(_db.equipmentSettingsTable)
            .insertOnConflictUpdate(
              DbMappers.settingToCompanion(tombstonedSetting),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.equipmentSettings,
          entityId: tombstonedSetting.id,
          payload: tombstonedSetting.toJson(),
          now: now,
        );
      }
    });
  }
}
