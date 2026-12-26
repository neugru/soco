import 'package:drift/drift.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/domain/id_generator.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/database/daos/outbox_dao.dart';
import 'package:soco/src/database/mappers.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_compatibility.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_repository.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';

/// Offline-first Drift [RecipeRepository] enforcing equipment compatibility
/// and writing all mutations atomically to SQLite and `sync_outbox`.
class DriftRecipeRepository implements RecipeRepository {
  /// Creates a [DriftRecipeRepository] backed by [_db].
  new(this._db, {IdGenerator? idGenerator})
    : _idGenerator = idGenerator ?? const UuidIdGenerator();

  final AppDatabase _db;
  final IdGenerator _idGenerator;

  List<TableInfo<Table, dynamic>> get _detailTables => [
    _db.recipesTable,
    _db.beansTable,
    _db.equipmentTable,
    _db.equipmentSettingsTable,
    _db.recipeEquipmentTable,
    _db.recipeSettingValuesTable,
    _db.recipeExtraFieldsTable,
  ];

  @override
  Stream<List<Recipe>> watchAll() {
    final query = _db.select(_db.recipesTable)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch().map(
      (rows) => rows.map(DbMappers.recipeFromRow).toList(),
    );
  }

  @override
  Stream<List<RecipeDetail>> watchAllDetails() {
    return _db.watchTables(_detailTables, () async {
      final recipeRows =
          await (_db.select(_db.recipesTable)
                ..where((t) => t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
              .get();
      if (recipeRows.isEmpty) return const <RecipeDetail>[];

      final recipes = recipeRows.map(DbMappers.recipeFromRow).toList();
      final recipeIds = recipes.map((r) => r.id).toList();

      final beanIds = recipes
          .map((r) => r.beanId)
          .whereType<String>()
          .toSet()
          .toList();
      final beanRows = beanIds.isEmpty
          ? const <BeanRow>[]
          : await (_db.select(
              _db.beansTable,
            )..where((t) => t.id.isIn(beanIds) & t.deletedAt.isNull())).get();
      final beansById = <String, Bean>{
        for (final row in beanRows) row.id: DbMappers.beanFromRow(row),
      };

      final linkRows =
          await (_db.select(_db.recipeEquipmentTable)
                ..where(
                  (t) => t.recipeId.isIn(recipeIds) & t.deletedAt.isNull(),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();
      final valueRows = await (_db.select(
        _db.recipeSettingValuesTable,
      )..where((t) => t.recipeId.isIn(recipeIds) & t.deletedAt.isNull())).get();
      final extraRows =
          await (_db.select(_db.recipeExtraFieldsTable)
                ..where(
                  (t) => t.recipeId.isIn(recipeIds) & t.deletedAt.isNull(),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();

      final equipmentIds = linkRows.map((l) => l.equipmentId).toSet().toList();
      final eqRows = equipmentIds.isEmpty
          ? const <EquipmentRow>[]
          : await (_db.select(
              _db.equipmentTable,
            )..where((t) => t.id.isIn(equipmentIds))).get();
      final equipmentById = <String, Equipment>{
        for (final row in eqRows) row.id: DbMappers.equipmentFromRow(row),
      };

      // Intentionally load referenced settings even if soft-deleted so
      // historical values keep full metadata and show *(removed)*.
      final settingIds = valueRows.map((v) => v.settingId).toSet().toList();
      final settingRows = settingIds.isEmpty
          ? const <EquipmentSettingRow>[]
          : await (_db.select(
              _db.equipmentSettingsTable,
            )..where((t) => t.id.isIn(settingIds))).get();
      final settingsById = <String, EquipmentSetting>{
        for (final row in settingRows) row.id: DbMappers.settingFromRow(row),
      };

      final linksByRecipe = <String, List<RecipeEquipment>>{};
      for (final row in linkRows) {
        linksByRecipe
            .putIfAbsent(row.recipeId, () => [])
            .add(DbMappers.recipeEquipmentFromRow(row));
      }
      final valuesByRecipe = <String, List<RecipeSettingValue>>{};
      for (final row in valueRows) {
        valuesByRecipe
            .putIfAbsent(row.recipeId, () => [])
            .add(DbMappers.recipeSettingValueFromRow(row));
      }
      final extrasByRecipe = <String, List<RecipeExtraField>>{};
      for (final row in extraRows) {
        extrasByRecipe
            .putIfAbsent(row.recipeId, () => [])
            .add(DbMappers.recipeExtraFieldFromRow(row));
      }

      return [
        for (final recipe in recipes)
          _assembleDetail(
            recipe: recipe,
            bean: recipe.beanId == null ? null : beansById[recipe.beanId!],
            links: linksByRecipe[recipe.id] ?? const [],
            values: valuesByRecipe[recipe.id] ?? const [],
            extras: extrasByRecipe[recipe.id] ?? const [],
            equipmentById: equipmentById,
            settingsById: settingsById,
          ),
      ];
    });
  }

  @override
  Stream<List<Recipe>> watchByBeanId(String beanId) {
    final query = _db.select(_db.recipesTable)
      ..where((t) => t.beanId.equals(beanId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch().map(
      (rows) => rows.map(DbMappers.recipeFromRow).toList(),
    );
  }

  @override
  Stream<List<Recipe>> watchByEquipmentId(String equipmentId) {
    return _db.watchTables(
      [_db.recipesTable, _db.recipeEquipmentTable],
      () async {
        final linkRows =
            await (_db.select(_db.recipeEquipmentTable)..where(
                  (t) =>
                      t.equipmentId.equals(equipmentId) & t.deletedAt.isNull(),
                ))
                .get();
        if (linkRows.isEmpty) return const <Recipe>[];
        final ids = linkRows.map((l) => l.recipeId).toSet().toList();
        final rows =
            await (_db.select(_db.recipesTable)
                  ..where((t) => t.id.isIn(ids) & t.deletedAt.isNull())
                  ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
                .get();
        return rows.map(DbMappers.recipeFromRow).toList();
      },
    );
  }

  @override
  Stream<RecipeDetail?> watchDetailById(String id) {
    return _db.watchTables(_detailTables, () async {
      final recipeRow =
          await (_db.select(_db.recipesTable)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (recipeRow == null) return null;
      final recipe = DbMappers.recipeFromRow(recipeRow);

      Bean? bean;
      if (recipe.beanId != null) {
        final beanRow =
            await (_db.select(_db.beansTable)..where(
                  (t) => t.id.equals(recipe.beanId!) & t.deletedAt.isNull(),
                ))
                .getSingleOrNull();
        if (beanRow != null) {
          bean = DbMappers.beanFromRow(beanRow);
        }
      }

      final linkRows =
          await (_db.select(_db.recipeEquipmentTable)
                ..where((t) => t.recipeId.equals(id) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();
      final valueRows = await (_db.select(
        _db.recipeSettingValuesTable,
      )..where((t) => t.recipeId.equals(id) & t.deletedAt.isNull())).get();
      final extraRows =
          await (_db.select(_db.recipeExtraFieldsTable)
                ..where((t) => t.recipeId.equals(id) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();

      final equipmentIds = linkRows.map((l) => l.equipmentId).toSet().toList();
      final eqRows = equipmentIds.isEmpty
          ? const <EquipmentRow>[]
          : await (_db.select(
              _db.equipmentTable,
            )..where((t) => t.id.isIn(equipmentIds))).get();
      final equipmentById = <String, Equipment>{
        for (final row in eqRows) row.id: DbMappers.equipmentFromRow(row),
      };

      final settingIds = valueRows.map((v) => v.settingId).toSet().toList();
      final settingRows = settingIds.isEmpty
          ? const <EquipmentSettingRow>[]
          : await (_db.select(
              _db.equipmentSettingsTable,
            )..where((t) => t.id.isIn(settingIds))).get();
      final settingsById = <String, EquipmentSetting>{
        for (final row in settingRows) row.id: DbMappers.settingFromRow(row),
      };

      return _assembleDetail(
        recipe: recipe,
        bean: bean,
        links: linkRows.map(DbMappers.recipeEquipmentFromRow).toList(),
        values: valueRows.map(DbMappers.recipeSettingValueFromRow).toList(),
        extras: extraRows.map(DbMappers.recipeExtraFieldFromRow).toList(),
        equipmentById: equipmentById,
        settingsById: settingsById,
      );
    });
  }

  RecipeDetail _assembleDetail({
    required Recipe recipe,
    required Bean? bean,
    required List<RecipeEquipment> links,
    required List<RecipeSettingValue> values,
    required List<RecipeExtraField> extras,
    required Map<String, Equipment> equipmentById,
    required Map<String, EquipmentSetting> settingsById,
  }) {
    final equipmentDetails = <RecipeEquipmentDetail>[];
    for (final link in links) {
      final eqValues = values
          .where((v) => v.equipmentId == link.equipmentId)
          .toList();
      final configured =
          [
            for (final val in eqValues)
              RecipeConfiguredSetting(
                settingValue: val,
                settingDefinition: settingsById[val.settingId],
              ),
          ]..sort((a, b) {
            final orderA = a.settingDefinition?.sortOrder ?? 1 << 20;
            final orderB = b.settingDefinition?.sortOrder ?? 1 << 20;
            if (orderA != orderB) return orderA.compareTo(orderB);
            return a.displayName.compareTo(b.displayName);
          });
      equipmentDetails.add(
        RecipeEquipmentDetail(
          link: link,
          equipment: equipmentById[link.equipmentId],
          configuredSettings: configured,
        ),
      );
    }
    return RecipeDetail(
      recipe: recipe,
      bean: bean,
      equipmentDetails: equipmentDetails,
      extraFields: extras,
    );
  }

  @override
  Future<void> saveDetail({
    required Recipe recipe,
    required List<Equipment> selectedEquipment,
    required List<RecipeSettingValue> settingValues,
    required List<RecipeExtraField> extraFields,
  }) async {
    final recipeError = recipe.validate();
    if (recipeError != null) throw recipeError;

    final compatError = EquipmentCompatibility.validateSelection(
      selectedEquipment,
    );
    if (compatError != null) throw compatError;

    final now = DateTime.now().toUtc();
    final updatedRecipe = recipe.copyWith(updatedAt: now);

    await _db.transaction(() async {
      await _db
          .into(_db.recipesTable)
          .insertOnConflictUpdate(DbMappers.recipeToCompanion(updatedRecipe));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.recipes,
        entityId: updatedRecipe.id,
        payload: updatedRecipe.toJson(),
        now: now,
      );

      // Reconcile recipe_equipment links.
      final existingLinkRows =
          await (_db.select(_db.recipeEquipmentTable)..where(
                (t) =>
                    t.recipeId.equals(updatedRecipe.id) & t.deletedAt.isNull(),
              ))
              .get();
      final selectedEquipmentIds = selectedEquipment.map((e) => e.id).toSet();
      final existingByEquipmentId = <String, RecipeEquipment>{
        for (final row in existingLinkRows)
          row.equipmentId: DbMappers.recipeEquipmentFromRow(row),
      };

      for (final existing in existingByEquipmentId.values) {
        if (!selectedEquipmentIds.contains(existing.equipmentId)) {
          final tombstoned = existing.copyWith(deletedAt: now, updatedAt: now);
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

      for (var i = 0; i < selectedEquipment.length; i++) {
        final eq = selectedEquipment[i];
        final existing = existingByEquipmentId[eq.id];
        final link = existing != null
            ? existing.copyWith(sortOrder: i, updatedAt: now, deletedAt: null)
            : RecipeEquipment(
                id: _idGenerator.newId(),
                userId: updatedRecipe.userId,
                recipeId: updatedRecipe.id,
                equipmentId: eq.id,
                sortOrder: i,
                createdAt: now,
                updatedAt: now,
              );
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

      // Reconcile recipe_setting_values with snapshot hydration.
      final filteredValues = settingValues
          .where((v) => selectedEquipmentIds.contains(v.equipmentId))
          .toList();
      final incomingValueIds = filteredValues.map((v) => v.id).toSet();
      final existingValueRows =
          await (_db.select(_db.recipeSettingValuesTable)..where(
                (t) =>
                    t.recipeId.equals(updatedRecipe.id) & t.deletedAt.isNull(),
              ))
              .get();

      for (final row in existingValueRows) {
        if (!incomingValueIds.contains(row.id)) {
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

      final settingIds = filteredValues
          .map((v) => v.settingId)
          .toSet()
          .toList();
      final settingDefs = settingIds.isEmpty
          ? const <EquipmentSettingRow>[]
          : await (_db.select(
              _db.equipmentSettingsTable,
            )..where((t) => t.id.isIn(settingIds))).get();
      final defsById = {
        for (final row in settingDefs) row.id: DbMappers.settingFromRow(row),
      };

      for (final val in filteredValues) {
        final def = defsById[val.settingId];
        final normalized = val.copyWith(
          recipeId: updatedRecipe.id,
          settingNameSnapshot: val.settingNameSnapshot ?? def?.name,
          unitSnapshot: val.unitSnapshot ?? def?.unit,
          updatedAt: now,
          deletedAt: null,
        );
        await _db
            .into(_db.recipeSettingValuesTable)
            .insertOnConflictUpdate(
              DbMappers.recipeSettingValueToCompanion(normalized),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeSettingValues,
          entityId: normalized.id,
          payload: normalized.toJson(),
          now: now,
        );
      }

      // Reconcile recipe_extra_fields.
      final incomingExtraIds = extraFields.map((f) => f.id).toSet();
      final existingExtraRows =
          await (_db.select(_db.recipeExtraFieldsTable)..where(
                (t) =>
                    t.recipeId.equals(updatedRecipe.id) & t.deletedAt.isNull(),
              ))
              .get();

      for (final row in existingExtraRows) {
        if (!incomingExtraIds.contains(row.id)) {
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

      for (var i = 0; i < extraFields.length; i++) {
        final normalized = extraFields[i].copyWith(
          recipeId: updatedRecipe.id,
          sortOrder: i,
          updatedAt: now,
          deletedAt: null,
        );
        await _db
            .into(_db.recipeExtraFieldsTable)
            .insertOnConflictUpdate(
              DbMappers.recipeExtraFieldToCompanion(normalized),
            );
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeExtraFields,
          entityId: normalized.id,
          payload: normalized.toJson(),
          now: now,
        );
      }
    });
  }

  @override
  Future<void> toggleFavorite(String id, {required bool favorite}) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.recipesTable)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existing == null) return;
      final updated = DbMappers.recipeFromRow(existing)
          .copyWith(favorite: favorite, updatedAt: now);
      await _db
          .into(_db.recipesTable)
          .insertOnConflictUpdate(DbMappers.recipeToCompanion(updated));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.recipes,
        entityId: updated.id,
        payload: updated.toJson(),
        now: now,
      );
    });
  }

  @override
  Future<String> duplicateRecipe(String sourceRecipeId) async {
    final now = DateTime.now().toUtc();
    final newRecipeId = _idGenerator.newId();

    await _db.transaction(() async {
      final sourceRow =
          await (_db.select(_db.recipesTable)..where(
                (t) => t.id.equals(sourceRecipeId) & t.deletedAt.isNull(),
              ))
              .getSingleOrNull();
      if (sourceRow == null) {
        throw const StorageFailure('Recipe not found.');
      }

      final clonedRecipe = DbMappers.recipeFromRow(sourceRow).copyWith(
        id: newRecipeId,
        title: '${sourceRow.title} (Copy)',
        favorite: false,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
      );
      await _db
          .into(_db.recipesTable)
          .insert(DbMappers.recipeToCompanion(clonedRecipe));
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.recipes,
        entityId: clonedRecipe.id,
        payload: clonedRecipe.toJson(),
        now: now,
      );

      final links =
          await (_db.select(_db.recipeEquipmentTable)..where(
                (t) => t.recipeId.equals(sourceRecipeId) & t.deletedAt.isNull(),
              ))
              .get();
      for (final row in links) {
        final clone = DbMappers.recipeEquipmentFromRow(row).copyWith(
          id: _idGenerator.newId(),
          recipeId: newRecipeId,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
        );
        await _db
            .into(_db.recipeEquipmentTable)
            .insert(DbMappers.recipeEquipmentToCompanion(clone));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeEquipment,
          entityId: clone.id,
          payload: clone.toJson(),
          now: now,
        );
      }

      final values =
          await (_db.select(_db.recipeSettingValuesTable)..where(
                (t) => t.recipeId.equals(sourceRecipeId) & t.deletedAt.isNull(),
              ))
              .get();
      for (final row in values) {
        final clone = DbMappers.recipeSettingValueFromRow(row).copyWith(
          id: _idGenerator.newId(),
          recipeId: newRecipeId,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
        );
        await _db
            .into(_db.recipeSettingValuesTable)
            .insert(DbMappers.recipeSettingValueToCompanion(clone));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeSettingValues,
          entityId: clone.id,
          payload: clone.toJson(),
          now: now,
        );
      }

      final extras =
          await (_db.select(_db.recipeExtraFieldsTable)..where(
                (t) => t.recipeId.equals(sourceRecipeId) & t.deletedAt.isNull(),
              ))
              .get();
      for (final row in extras) {
        final clone = DbMappers.recipeExtraFieldFromRow(row).copyWith(
          id: _idGenerator.newId(),
          recipeId: newRecipeId,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
        );
        await _db
            .into(_db.recipeExtraFieldsTable)
            .insert(DbMappers.recipeExtraFieldToCompanion(clone));
        await _db.outboxDao.enqueueUpsert(
          entityType: SyncEntityType.recipeExtraFields,
          entityId: clone.id,
          payload: clone.toJson(),
          now: now,
        );
      }
    });

    return newRecipeId;
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.recipesTable)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existing == null) return;

      final tombstonedRecipe = DbMappers.recipeFromRow(existing)
          .copyWith(deletedAt: now, updatedAt: now);
      await _db
          .into(_db.recipesTable)
          .insertOnConflictUpdate(
            DbMappers.recipeToCompanion(tombstonedRecipe),
          );
      await _db.outboxDao.enqueueUpsert(
        entityType: SyncEntityType.recipes,
        entityId: tombstonedRecipe.id,
        payload: tombstonedRecipe.toJson(),
        now: now,
      );

      final links = await (_db.select(
        _db.recipeEquipmentTable,
      )..where((t) => t.recipeId.equals(id) & t.deletedAt.isNull())).get();
      for (final row in links) {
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

      final values = await (_db.select(
        _db.recipeSettingValuesTable,
      )..where((t) => t.recipeId.equals(id) & t.deletedAt.isNull())).get();
      for (final row in values) {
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

      final extras = await (_db.select(
        _db.recipeExtraFieldsTable,
      )..where((t) => t.recipeId.equals(id) & t.deletedAt.isNull())).get();
      for (final row in extras) {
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
    });
  }
}
