import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';

/// Persistence contract for recipes, attached equipment, configured setting
/// values, and lightweight extra fields.
abstract interface class RecipeRepository {
  /// Watches all non-deleted core recipes ordered by most recently updated.
  Stream<List<Recipe>> watchAll();

  /// Watches all non-deleted recipes hydrated with bean and attached equipment
  /// summaries for list rendering and filtering.
  Stream<List<RecipeDetail>> watchAllDetails();

  /// Watches non-deleted recipes referencing [beanId].
  Stream<List<Recipe>> watchByBeanId(String beanId);

  /// Watches non-deleted recipes attaching [equipmentId].
  Stream<List<Recipe>> watchByEquipmentId(String equipmentId);

  /// Watches a single non-deleted recipe's full [RecipeDetail] aggregate.
  Stream<RecipeDetail?> watchDetailById(String id);

  /// Validates [selectedEquipment] via `EquipmentCompatibility` and atomically
  /// saves [recipe], its attached equipment links, configured setting values,
  /// and extra fields (soft-deleting removed child records).
  Future<void> saveDetail({
    required Recipe recipe,
    required List<Equipment> selectedEquipment,
    required List<RecipeSettingValue> settingValues,
    required List<RecipeExtraField> extraFields,
  });

  /// Updates the [favorite] flag on the recipe identified by [id].
  Future<void> toggleFavorite(String id, {required bool favorite});

  /// Clones [sourceRecipeId] along with its attached equipment, setting
  /// values, and extra fields under fresh UUIDs, returning the new recipe ID.
  Future<String> duplicateRecipe(String sourceRecipeId);

  /// Soft-deletes the recipe and its active child records.
  Future<void> softDelete(String id);
}
