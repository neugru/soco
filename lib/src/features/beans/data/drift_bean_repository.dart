import 'package:drift/drift.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/database/daos/outbox_dao.dart';
import 'package:soco/src/database/mappers.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/domain/bean_repository.dart';

/// Offline-first Drift [BeanRepository] writing atomically to SQLite and
/// `sync_outbox`.
class DriftBeanRepository implements BeanRepository {
  /// Creates a [DriftBeanRepository] backed by [_db].
  new(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Bean>> watchAll({bool includeArchived = false}) {
    final query = _db.select(_db.beansTable)
      ..where((t) {
        final notDeleted = t.deletedAt.isNull();
        return includeArchived
            ? notDeleted
            : notDeleted & t.archived.equals(false);
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.roaster.lower()),
        (t) => OrderingTerm.asc(t.name.lower()),
      ]);
    return query.watch().map(
      (rows) => rows.map(DbMappers.beanFromRow).toList(),
    );
  }

  @override
  Stream<Bean?> watchById(String id) {
    final query = _db.select(_db.beansTable)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : DbMappers.beanFromRow(row),
    );
  }

  @override
  Future<void> save(Bean bean) async {
    final validation = bean.validate();
    if (validation != null) throw validation;

    final now = DateTime.now().toUtc();
    final updated = bean.copyWith(updatedAt: now);

    await _db.transaction(() async {
      await _db
          .into(_db.beansTable)
          .insertOnConflictUpdate(DbMappers.beanToCompanion(updated));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.beans,
        entityId: updated.id,
        payload: updated.toJson(),
        now: now,
      );
    });
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.beansTable)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existing == null) return;
      final updated = DbMappers.beanFromRow(existing)
          .copyWith(archived: archived, updatedAt: now);
      await _db
          .into(_db.beansTable)
          .insertOnConflictUpdate(DbMappers.beanToCompanion(updated));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.beans,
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
          await (_db.select(_db.beansTable)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existing == null) return;
      final tombstoned = DbMappers.beanFromRow(existing)
          .copyWith(deletedAt: now, updatedAt: now);
      await _db
          .into(_db.beansTable)
          .insertOnConflictUpdate(DbMappers.beanToCompanion(tombstoned));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.beans,
        entityId: tombstoned.id,
        payload: tombstoned.toJson(),
        now: now,
      );
    });
  }
}
