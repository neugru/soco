import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:soco/src/core/data/in_memory_soco_store.dart';
import 'package:soco/src/core/domain/id_generator.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/features/beans/data/drift_bean_repository.dart';
import 'package:soco/src/features/beans/data/in_memory_bean_repository.dart';
import 'package:soco/src/features/beans/domain/bean_repository.dart';
import 'package:soco/src/features/equipment/data/drift_equipment_repository.dart';
import 'package:soco/src/features/equipment/data/in_memory_equipment_repository.dart';
import 'package:soco/src/features/equipment/domain/equipment_repository.dart';
import 'package:soco/src/features/recipes/data/drift_recipe_repository.dart';
import 'package:soco/src/features/recipes/data/in_memory_recipe_repository.dart';
import 'package:soco/src/features/recipes/domain/recipe_repository.dart';
import 'package:soco/src/features/settings/data/drift_export_import_repository.dart';
import 'package:soco/src/features/settings/data/in_memory_export_import_repository.dart';
import 'package:soco/src/features/settings/domain/export_import_repository.dart';

part 'repository_providers.g.dart';

/// Provides client-side UUID generation across repositories and controllers.
@Riverpod(keepAlive: true)
IdGenerator idGenerator(Ref ref) => const UuidIdGenerator();

/// Provides the current application synchronization status.
///
/// Defaults to [SyncStatus.localOnly] until cloud sync is wired in Phase 7.
@Riverpod(keepAlive: true)
SyncStatus syncStatus(Ref ref) => SyncStatus.localOnly;

/// Provides the local Drift [AppDatabase] on native mobile/desktop platforms.
///
/// Never invoked on Web builds (`kIsWeb`).
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(() {
    unawaited(db.close());
  });
  return db;
}

/// Provides the in-memory store used on unconfigured Web sessions before
/// Supabase repositories are enabled.
@Riverpod(keepAlive: true)
InMemorySocoStore webSessionStore(Ref ref) {
  final store = InMemorySocoStore();
  ref.onDispose(() {
    unawaited(store.dispose());
  });
  return store;
}

/// Provides the active platform [EquipmentRepository].
@Riverpod(keepAlive: true)
EquipmentRepository equipmentRepository(Ref ref) {
  if (kIsWeb) {
    return InMemoryEquipmentRepository(ref.watch(webSessionStoreProvider));
  }
  return DriftEquipmentRepository(ref.watch(appDatabaseProvider));
}

/// Provides the active platform [BeanRepository].
@Riverpod(keepAlive: true)
BeanRepository beanRepository(Ref ref) {
  if (kIsWeb) {
    return InMemoryBeanRepository(ref.watch(webSessionStoreProvider));
  }
  return DriftBeanRepository(ref.watch(appDatabaseProvider));
}

/// Provides the active platform [RecipeRepository].
@Riverpod(keepAlive: true)
RecipeRepository recipeRepository(Ref ref) {
  final ids = ref.watch(idGeneratorProvider);
  if (kIsWeb) {
    return InMemoryRecipeRepository(
      ref.watch(webSessionStoreProvider),
      idGenerator: ids,
    );
  }
  return DriftRecipeRepository(
    ref.watch(appDatabaseProvider),
    idGenerator: ids,
  );
}

/// Provides the active platform [ExportImportRepository].
@Riverpod(keepAlive: true)
ExportImportRepository exportImportRepository(Ref ref) {
  if (kIsWeb) {
    return InMemoryExportImportRepository(ref.watch(webSessionStoreProvider));
  }
  return DriftExportImportRepository(ref.watch(appDatabaseProvider));
}
