import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';

part 'recipes_providers.g.dart';

/// Watches all non-deleted recipes hydrated with bean and equipment metadata.
@riverpod
Stream<List<RecipeDetail>> recipeDetailsList(Ref ref) {
  return ref.watch(recipeRepositoryProvider).watchAllDetails();
}

/// Watches the full [RecipeDetail] aggregate for recipe [id].
@riverpod
Stream<RecipeDetail?> recipeDetail(Ref ref, String id) {
  return ref.watch(recipeRepositoryProvider).watchDetailById(id);
}
