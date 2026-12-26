import 'package:collection/collection.dart';
import 'package:soco/src/core/data/in_memory_soco_store.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/domain/id_generator.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_compatibility.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_repository.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';

/// In-memory [RecipeRepository] backed by [InMemorySocoStore].
class InMemoryRecipeRepository implements RecipeRepository {
  /// Creates an [InMemoryRecipeRepository].
  new(this._store, {IdGenerator? idGenerator})
    : _idGenerator = idGenerator ?? const UuidIdGenerator();

  final InMemorySocoStore _store;
  final IdGenerator _idGenerator;

  @override
  Stream<List<Recipe>> watchAll() {
    return _store.watch(() {
      return _store.recipes.values
          .where((r) => r.deletedAt == null)
          .sorted((a, b) => b.updatedAt.compareTo(a.updatedAt));
    });
  }

  @override
  Stream<List<RecipeDetail>> watchAllDetails() {
    return _store.watch(() {
      final recipes = _store.recipes.values
          .where((r) => r.deletedAt == null)
          .sorted((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return [for (final recipe in recipes) _buildDetail(recipe)];
    });
  }

  @override
  Stream<List<Recipe>> watchByBeanId(String beanId) {
    return _store.watch(() {
      return _store.recipes.values
          .where((r) => r.deletedAt == null && r.beanId == beanId)
          .sorted((a, b) => b.updatedAt.compareTo(a.updatedAt));
    });
  }

  @override
  Stream<List<Recipe>> watchByEquipmentId(String equipmentId) {
    return _store.watch(() {
      final recipeIds = _store.recipeEquipment.values
          .where((l) => l.deletedAt == null && l.equipmentId == equipmentId)
          .map((l) => l.recipeId)
          .toSet();
      return _store.recipes.values
          .where((r) => r.deletedAt == null && recipeIds.contains(r.id))
          .sorted((a, b) => b.updatedAt.compareTo(a.updatedAt));
    });
  }

  @override
  Stream<RecipeDetail?> watchDetailById(String id) {
    return _store.watch(() {
      final recipe = _store.recipes[id];
      if (recipe == null || recipe.deletedAt != null) return null;
      return _buildDetail(recipe);
    });
  }

  RecipeDetail _buildDetail(Recipe recipe) {
    final rawBean = recipe.beanId == null ? null : _store.beans[recipe.beanId!];
    final bean = rawBean != null && rawBean.deletedAt == null ? rawBean : null;

    final links = _store.recipeEquipment.values
        .where((l) => l.recipeId == recipe.id && l.deletedAt == null)
        .sortedBy<num>((l) => l.sortOrder);

    final activeValues = _store.recipeSettingValues.values
        .where((v) => v.recipeId == recipe.id && v.deletedAt == null)
        .toList();

    final equipmentDetails = <RecipeEquipmentDetail>[];
    for (final link in links) {
      final eq = _store.equipment[link.equipmentId];
      final valuesForEq = activeValues
          .where((v) => v.equipmentId == link.equipmentId)
          .toList();

      final configured =
          [
            for (final val in valuesForEq)
              RecipeConfiguredSetting(
                settingValue: val,
                settingDefinition: _store.equipmentSettings[val.settingId],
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
          equipment: eq,
          configuredSettings: configured,
        ),
      );
    }

    final extraFields = _store.recipeExtraFields.values
        .where((f) => f.recipeId == recipe.id && f.deletedAt == null)
        .sortedBy<num>((f) => f.sortOrder);

    return RecipeDetail(
      recipe: recipe,
      bean: bean,
      equipmentDetails: equipmentDetails,
      extraFields: extraFields,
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
    _store.recipes[recipe.id] = recipe.copyWith(updatedAt: now);

    // Reconcile recipe_equipment.
    final selectedEquipmentIds = selectedEquipment.map((e) => e.id).toSet();
    final existingLinks = _store.recipeEquipment.values
        .where((l) => l.recipeId == recipe.id && l.deletedAt == null)
        .toList();
    final existingByEquipmentId = {
      for (final link in existingLinks) link.equipmentId: link,
    };

    for (final existing in existingLinks) {
      if (!selectedEquipmentIds.contains(existing.equipmentId)) {
        _store.recipeEquipment[existing.id] = existing.copyWith(
          deletedAt: now,
          updatedAt: now,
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
              userId: recipe.userId,
              recipeId: recipe.id,
              equipmentId: eq.id,
              sortOrder: i,
              createdAt: now,
              updatedAt: now,
            );
      _store.recipeEquipment[link.id] = link;
    }

    // Reconcile recipe_setting_values.
    final filteredValues = settingValues
        .where((v) => selectedEquipmentIds.contains(v.equipmentId))
        .toList();
    final incomingValueIds = filteredValues.map((v) => v.id).toSet();
    for (final existing in _store.recipeSettingValues.values.toList()) {
      if (existing.recipeId == recipe.id &&
          existing.deletedAt == null &&
          !incomingValueIds.contains(existing.id)) {
        _store.recipeSettingValues[existing.id] = existing.copyWith(
          deletedAt: now,
          updatedAt: now,
        );
      }
    }
    for (final val in filteredValues) {
      final def = _store.equipmentSettings[val.settingId];
      _store.recipeSettingValues[val.id] = val.copyWith(
        recipeId: recipe.id,
        settingNameSnapshot: val.settingNameSnapshot ?? def?.name,
        unitSnapshot: val.unitSnapshot ?? def?.unit,
        updatedAt: now,
        deletedAt: null,
      );
    }

    // Reconcile recipe_extra_fields.
    final incomingExtraIds = extraFields.map((f) => f.id).toSet();
    for (final existing in _store.recipeExtraFields.values.toList()) {
      if (existing.recipeId == recipe.id &&
          existing.deletedAt == null &&
          !incomingExtraIds.contains(existing.id)) {
        _store.recipeExtraFields[existing.id] = existing.copyWith(
          deletedAt: now,
          updatedAt: now,
        );
      }
    }
    for (var i = 0; i < extraFields.length; i++) {
      final field = extraFields[i].copyWith(
        recipeId: recipe.id,
        sortOrder: i,
        updatedAt: now,
        deletedAt: null,
      );
      _store.recipeExtraFields[field.id] = field;
    }

    _store.notify();
  }

  @override
  Future<void> toggleFavorite(String id, {required bool favorite}) async {
    final existing = _store.recipes[id];
    if (existing == null || existing.deletedAt != null) return;
    _store.recipes[id] = existing.copyWith(
      favorite: favorite,
      updatedAt: DateTime.now().toUtc(),
    );
    _store.notify();
  }

  @override
  Future<String> duplicateRecipe(String sourceRecipeId) async {
    final source = _store.recipes[sourceRecipeId];
    if (source == null || source.deletedAt != null) {
      throw const StorageFailure('Recipe not found.');
    }
    final now = DateTime.now().toUtc();
    final newRecipeId = _idGenerator.newId();
    _store.recipes[newRecipeId] = source.copyWith(
      id: newRecipeId,
      title: '${source.title} (Copy)',
      favorite: false,
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
    );

    final links = _store.recipeEquipment.values
        .where((l) => l.recipeId == sourceRecipeId && l.deletedAt == null)
        .toList();
    for (final link in links) {
      final id = _idGenerator.newId();
      _store.recipeEquipment[id] = link.copyWith(
        id: id,
        recipeId: newRecipeId,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
      );
    }

    final values = _store.recipeSettingValues.values
        .where((v) => v.recipeId == sourceRecipeId && v.deletedAt == null)
        .toList();
    for (final val in values) {
      final id = _idGenerator.newId();
      _store.recipeSettingValues[id] = val.copyWith(
        id: id,
        recipeId: newRecipeId,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
      );
    }

    final extras = _store.recipeExtraFields.values
        .where((f) => f.recipeId == sourceRecipeId && f.deletedAt == null)
        .toList();
    for (final extra in extras) {
      final id = _idGenerator.newId();
      _store.recipeExtraFields[id] = extra.copyWith(
        id: id,
        recipeId: newRecipeId,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
      );
    }

    _store.notify();
    return newRecipeId;
  }

  @override
  Future<void> softDelete(String id) async {
    final existing = _store.recipes[id];
    if (existing == null || existing.deletedAt != null) return;
    final now = DateTime.now().toUtc();
    _store.recipes[id] = existing.copyWith(deletedAt: now, updatedAt: now);

    for (final link in _store.recipeEquipment.values.toList()) {
      if (link.recipeId == id && link.deletedAt == null) {
        _store.recipeEquipment[link.id] = link.copyWith(
          deletedAt: now,
          updatedAt: now,
        );
      }
    }
    for (final val in _store.recipeSettingValues.values.toList()) {
      if (val.recipeId == id && val.deletedAt == null) {
        _store.recipeSettingValues[val.id] = val.copyWith(
          deletedAt: now,
          updatedAt: now,
        );
      }
    }
    for (final extra in _store.recipeExtraFields.values.toList()) {
      if (extra.recipeId == id && extra.deletedAt == null) {
        _store.recipeExtraFields[extra.id] = extra.copyWith(
          deletedAt: now,
          updatedAt: now,
        );
      }
    }
    _store.notify();
  }
}
