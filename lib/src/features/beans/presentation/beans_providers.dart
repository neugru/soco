import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:soco/src/core/preferences/app_preferences.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';

part 'beans_providers.g.dart';

/// Watches all non-deleted beans (optionally including archived items).
@riverpod
Stream<List<Bean>> beansList(Ref ref, {bool includeArchived = false}) {
  return ref
      .watch(beanRepositoryProvider)
      .watchAll(includeArchived: includeArchived);
}

/// Watches a single non-deleted bean by [id].
@riverpod
Stream<Bean?> beanDetail(Ref ref, String id) {
  return ref.watch(beanRepositoryProvider).watchById(id);
}

/// Watches recipes linked to bean [beanId].
@riverpod
Stream<List<Recipe>> recipesForBean(Ref ref, String beanId) {
  return ref.watch(recipeRepositoryProvider).watchByBeanId(beanId);
}

/// Controls and persists whether bean list cards render extended metadata.
@Riverpod(keepAlive: true)
class BeansCardDetailedController extends _$BeansCardDetailedController {
  @override
  bool build() => ref.watch(appPreferencesProvider).loadBeansCardDetailed();

  /// Updates card density preference and persists it locally.
  void setDetailed({required bool detailed}) {
    if (state != detailed) {
      state = detailed;
      unawaited(
        ref
            .read(appPreferencesProvider)
            .saveBeansCardDetailed(detailed: detailed),
      );
    }
  }
}
