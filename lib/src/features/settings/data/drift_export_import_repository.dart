import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/database/daos/outbox_dao.dart';
import 'package:soco/src/database/mappers.dart';
import 'package:soco/src/features/settings/domain/export_bundle.dart';
import 'package:soco/src/features/settings/domain/export_import_repository.dart';

/// Offline-first Drift [ExportImportRepository] supporting referentially
/// intact JSON round-trip export/import and atomic `sync_outbox` enqueueing.
class DriftExportImportRepository implements ExportImportRepository {
  /// Creates a [DriftExportImportRepository] backed by [_db].
  new(this._db);

  final AppDatabase _db;

  @override
  Future<ExportBundle> exportBundle() async {
    final activeRecipeRows = await (_db.select(
      _db.recipesTable,
    )..where((t) => t.deletedAt.isNull())).get();
    final activeRecipes = activeRecipeRows
        .map(DbMappers.recipeFromRow)
        .toList();
    final activeRecipeIds = activeRecipes.map((r) => r.id).toSet();

    final linkRows = activeRecipeIds.isEmpty
        ? const <RecipeEquipmentRow>[]
        : await (_db.select(_db.recipeEquipmentTable)..where(
                (t) => t.recipeId.isIn(activeRecipeIds) & t.deletedAt.isNull(),
              ))
              .get();
    final valueRows = activeRecipeIds.isEmpty
        ? const <RecipeSettingValueRow>[]
        : await (_db.select(_db.recipeSettingValuesTable)..where(
                (t) => t.recipeId.isIn(activeRecipeIds) & t.deletedAt.isNull(),
              ))
              .get();
    final extraRows = activeRecipeIds.isEmpty
        ? const <RecipeExtraFieldRow>[]
        : await (_db.select(_db.recipeExtraFieldsTable)..where(
                (t) => t.recipeId.isIn(activeRecipeIds) & t.deletedAt.isNull(),
              ))
              .get();

    final referencedEquipmentIds = {
      ...linkRows.map((l) => l.equipmentId),
      ...valueRows.map((v) => v.equipmentId),
    };
    final referencedSettingIds = valueRows.map((v) => v.settingId).toSet();
    final referencedBeanIds = activeRecipes
        .map((r) => r.beanId)
        .whereType<String>()
        .toSet();

    final allEquipmentRows = await _db.select(_db.equipmentTable).get();
    final exportedEquipment = allEquipmentRows
        .where(
          (row) =>
              row.deletedAt == null || referencedEquipmentIds.contains(row.id),
        )
        .map(DbMappers.equipmentFromRow)
        .toList();
    final exportedEquipmentIds = exportedEquipment.map((e) => e.id).toSet();

    final allSettingRows = await _db.select(_db.equipmentSettingsTable).get();
    final exportedSettings = allSettingRows
        .where(
          (row) =>
              exportedEquipmentIds.contains(row.equipmentId) &&
              (row.deletedAt == null || referencedSettingIds.contains(row.id)),
        )
        .map(DbMappers.settingFromRow)
        .toList();

    final allBeanRows = await _db.select(_db.beansTable).get();
    final exportedBeans = allBeanRows
        .where(
          (row) => row.deletedAt == null || referencedBeanIds.contains(row.id),
        )
        .map(DbMappers.beanFromRow)
        .toList();

    return ExportBundle(
      schemaVersion: kCurrentExportSchemaVersion,
      exportedAt: DateTime.now().toUtc(),
      equipment: exportedEquipment,
      equipmentSettings: exportedSettings,
      beans: exportedBeans,
      recipes: activeRecipes,
      recipeEquipment: linkRows.map(DbMappers.recipeEquipmentFromRow).toList(),
      recipeSettingValues: valueRows
          .map(DbMappers.recipeSettingValueFromRow)
          .toList(),
      recipeExtraFields: extraRows
          .map(DbMappers.recipeExtraFieldFromRow)
          .toList(),
    );
  }

  @override
  Future<String> exportJsonString() async {
    final bundle = await exportBundle();
    return const JsonEncoder.withIndent('  ').convert(bundle.toJson());
  }

  @override
  ExportBundle validateAndParseJson(String rawJson) =>
      ExportBundleValidator.validateAndParse(rawJson);

  @override
  Future<ImportSummary> importJsonString(
    String rawJson, {
    required ImportStrategy strategy,
  }) async {
    final bundle = validateAndParseJson(rawJson);
    final now = DateTime.now().toUtc();

    await _db.transaction(() async {
      if (strategy == ImportStrategy.replace) {
        await _softDeleteMissing(bundle, now);
      }

      for (final item in bundle.equipment) {
        await _db
            .into(_db.equipmentTable)
            .insertOnConflictUpdate(DbMappers.equipmentToCompanion(item));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.equipment,
          entityId: item.id,
          payload: item.toJson(),
          now: now,
        );
      }

      for (final setting in bundle.equipmentSettings) {
        await _db
            .into(_db.equipmentSettingsTable)
            .insertOnConflictUpdate(DbMappers.settingToCompanion(setting));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.equipmentSettings,
          entityId: setting.id,
          payload: setting.toJson(),
          now: now,
        );
      }

      for (final bean in bundle.beans) {
        await _db
            .into(_db.beansTable)
            .insertOnConflictUpdate(DbMappers.beanToCompanion(bean));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.beans,
          entityId: bean.id,
          payload: bean.toJson(),
          now: now,
        );
      }

      for (final recipe in bundle.recipes) {
        await _db
            .into(_db.recipesTable)
            .insertOnConflictUpdate(DbMappers.recipeToCompanion(recipe));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipes,
          entityId: recipe.id,
          payload: recipe.toJson(),
          now: now,
        );
      }

      for (final link in bundle.recipeEquipment) {
        await _db
            .into(_db.recipeEquipmentTable)
            .insertOnConflictUpdate(DbMappers.recipeEquipmentToCompanion(link));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeEquipment,
          entityId: link.id,
          payload: link.toJson(),
          now: now,
        );
      }

      for (final val in bundle.recipeSettingValues) {
        await _db
            .into(_db.recipeSettingValuesTable)
            .insertOnConflictUpdate(
              DbMappers.recipeSettingValueToCompanion(val),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeSettingValues,
          entityId: val.id,
          payload: val.toJson(),
          now: now,
        );
      }

      for (final extra in bundle.recipeExtraFields) {
        await _db
            .into(_db.recipeExtraFieldsTable)
            .insertOnConflictUpdate(
              DbMappers.recipeExtraFieldToCompanion(extra),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeExtraFields,
          entityId: extra.id,
          payload: extra.toJson(),
          now: now,
        );
      }
    });

    return bundle.toSummary();
  }

  Future<void> _softDeleteMissing(ExportBundle bundle, DateTime now) async {
    final keepExtras = bundle.recipeExtraFields.map((e) => e.id).toSet();
    final existingExtras = await (_db.select(
      _db.recipeExtraFieldsTable,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in existingExtras) {
      if (!keepExtras.contains(row.id)) {
        final tombstoned = DbMappers.recipeExtraFieldFromRow(row)
            .copyWith(deletedAt: now, updatedAt: now);
        await _db
            .into(_db.recipeExtraFieldsTable)
            .insertOnConflictUpdate(
              DbMappers.recipeExtraFieldToCompanion(tombstoned),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeExtraFields,
          entityId: tombstoned.id,
          payload: tombstoned.toJson(),
          now: now,
        );
      }
    }

    final keepValues = bundle.recipeSettingValues.map((e) => e.id).toSet();
    final existingValues = await (_db.select(
      _db.recipeSettingValuesTable,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in existingValues) {
      if (!keepValues.contains(row.id)) {
        final tombstoned = DbMappers.recipeSettingValueFromRow(row)
            .copyWith(deletedAt: now, updatedAt: now);
        await _db
            .into(_db.recipeSettingValuesTable)
            .insertOnConflictUpdate(
              DbMappers.recipeSettingValueToCompanion(tombstoned),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeSettingValues,
          entityId: tombstoned.id,
          payload: tombstoned.toJson(),
          now: now,
        );
      }
    }

    final keepLinks = bundle.recipeEquipment.map((e) => e.id).toSet();
    final existingLinks = await (_db.select(
      _db.recipeEquipmentTable,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in existingLinks) {
      if (!keepLinks.contains(row.id)) {
        final tombstoned = DbMappers.recipeEquipmentFromRow(row)
            .copyWith(deletedAt: now, updatedAt: now);
        await _db
            .into(_db.recipeEquipmentTable)
            .insertOnConflictUpdate(
              DbMappers.recipeEquipmentToCompanion(tombstoned),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeEquipment,
          entityId: tombstoned.id,
          payload: tombstoned.toJson(),
          now: now,
        );
      }
    }

    final keepRecipes = bundle.recipes.map((e) => e.id).toSet();
    final existingRecipes = await (_db.select(
      _db.recipesTable,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in existingRecipes) {
      if (!keepRecipes.contains(row.id)) {
        final tombstoned = DbMappers.recipeFromRow(row)
            .copyWith(deletedAt: now, updatedAt: now);
        await _db
            .into(_db.recipesTable)
            .insertOnConflictUpdate(DbMappers.recipeToCompanion(tombstoned));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipes,
          entityId: tombstoned.id,
          payload: tombstoned.toJson(),
          now: now,
        );
      }
    }

    final keepBeans = bundle.beans.map((e) => e.id).toSet();
    final existingBeans = await (_db.select(
      _db.beansTable,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in existingBeans) {
      if (!keepBeans.contains(row.id)) {
        final tombstoned = DbMappers.beanFromRow(row)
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
      }
    }

    final keepSettings = bundle.equipmentSettings.map((e) => e.id).toSet();
    final existingSettings = await (_db.select(
      _db.equipmentSettingsTable,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in existingSettings) {
      if (!keepSettings.contains(row.id)) {
        final tombstoned = DbMappers.settingFromRow(row)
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

    final keepEquipment = bundle.equipment.map((e) => e.id).toSet();
    final existingEquipment = await (_db.select(
      _db.equipmentTable,
    )..where((t) => t.deletedAt.isNull())).get();
    for (final row in existingEquipment) {
      if (!keepEquipment.contains(row.id)) {
        final tombstoned = DbMappers.equipmentFromRow(row)
            .copyWith(deletedAt: now, updatedAt: now);
        await _db
            .into(_db.equipmentTable)
            .insertOnConflictUpdate(DbMappers.equipmentToCompanion(tombstoned));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.equipment,
          entityId: tombstoned.id,
          payload: tombstoned.toJson(),
          now: now,
        );
      }
    }
  }

  @override
  Future<void> clearAllLocalData() async {
    await _db.transaction(() async {
      await _db.delete(_db.recipeExtraFieldsTable).go();
      await _db.delete(_db.recipeSettingValuesTable).go();
      await _db.delete(_db.recipeEquipmentTable).go();
      await _db.delete(_db.recipesTable).go();
      await _db.delete(_db.beansTable).go();
      await _db.delete(_db.equipmentSettingsTable).go();
      await _db.delete(_db.equipmentTable).go();
      await _db.outboxDao.clearAll();
    });
  }
}
