import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';

part 'equipment_providers.g.dart';

/// Watches all non-deleted equipment items alongside their active settings.
@riverpod
Stream<List<EquipmentWithSettings>> equipmentListWithSettings(
  Ref ref, {
  bool includeArchived = false,
}) {
  return ref
      .watch(equipmentRepositoryProvider)
      .watchAllWithSettings(includeArchived: includeArchived);
}

/// Watches a single equipment item along with its ordered custom settings.
@riverpod
Stream<EquipmentWithSettings?> equipmentDetail(Ref ref, String id) {
  return ref.watch(equipmentRepositoryProvider).watchWithSettings(id);
}

/// Watches recipes currently referencing equipment [equipmentId].
@riverpod
Stream<List<Recipe>> recipesForEquipment(Ref ref, String equipmentId) {
  return ref.watch(recipeRepositoryProvider).watchByEquipmentId(equipmentId);
}
