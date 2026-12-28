import 'dart:convert';

import 'package:soco/src/core/data/in_memory_soco_store.dart';
import 'package:soco/src/features/settings/domain/export_bundle.dart';
import 'package:soco/src/features/settings/domain/export_import_repository.dart';

/// In-memory [ExportImportRepository] backed by [InMemorySocoStore].
class InMemoryExportImportRepository implements ExportImportRepository {
  /// Creates an [InMemoryExportImportRepository].
  new(this._store);

  final InMemorySocoStore _store;

  @override
  Future<ExportBundle> exportBundle() async {
    final activeRecipes = _store.recipes.values
        .where((r) => r.deletedAt == null)
        .toList();
    final activeRecipeIds = activeRecipes.map((r) => r.id).toSet();

    final activeLinks = _store.recipeEquipment.values
        .where(
          (l) => l.deletedAt == null && activeRecipeIds.contains(l.recipeId),
        )
        .toList();
    final activeValues = _store.recipeSettingValues.values
        .where(
          (v) => v.deletedAt == null && activeRecipeIds.contains(v.recipeId),
        )
        .toList();
    final activeExtras = _store.recipeExtraFields.values
        .where(
          (f) => f.deletedAt == null && activeRecipeIds.contains(f.recipeId),
        )
        .toList();

    final referencedEquipmentIds = {
      ...activeLinks.map((l) => l.equipmentId),
      ...activeValues.map((v) => v.equipmentId),
    };
    final referencedSettingIds = activeValues.map((v) => v.settingId).toSet();
    final referencedBeanIds = activeRecipes
        .map((r) => r.beanId)
        .whereType<String>()
        .toSet();

    final exportedEquipment = _store.equipment.values
        .where(
          (e) => e.deletedAt == null || referencedEquipmentIds.contains(e.id),
        )
        .toList();
    final exportedEquipmentIds = exportedEquipment.map((e) => e.id).toSet();

    final exportedSettings = _store.equipmentSettings.values
        .where(
          (s) =>
              exportedEquipmentIds.contains(s.equipmentId) &&
              (s.deletedAt == null || referencedSettingIds.contains(s.id)),
        )
        .toList();

    final exportedBeans = _store.beans.values
        .where((b) => b.deletedAt == null || referencedBeanIds.contains(b.id))
        .toList();

    return ExportBundle(
      schemaVersion: kCurrentExportSchemaVersion,
      exportedAt: DateTime.now().toUtc(),
      equipment: exportedEquipment,
      equipmentSettings: exportedSettings,
      beans: exportedBeans,
      recipes: activeRecipes,
      recipeEquipment: activeLinks,
      recipeSettingValues: activeValues,
      recipeExtraFields: activeExtras,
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
    if (strategy == ImportStrategy.replace) {
      _store.clear();
    }
    for (final item in bundle.equipment) {
      _store.equipment[item.id] = item;
    }
    for (final setting in bundle.equipmentSettings) {
      _store.equipmentSettings[setting.id] = setting;
    }
    for (final bean in bundle.beans) {
      _store.beans[bean.id] = bean;
    }
    for (final recipe in bundle.recipes) {
      _store.recipes[recipe.id] = recipe;
    }
    for (final link in bundle.recipeEquipment) {
      _store.recipeEquipment[link.id] = link;
    }
    for (final val in bundle.recipeSettingValues) {
      _store.recipeSettingValues[val.id] = val;
    }
    for (final extra in bundle.recipeExtraFields) {
      _store.recipeExtraFields[extra.id] = extra;
    }
    _store.notify();
    return bundle.toSummary();
  }

  @override
  Future<void> clearAllLocalData() async {
    _store.clear();
  }
}
