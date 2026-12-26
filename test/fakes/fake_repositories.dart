import 'package:flutter_riverpod/misc.dart';
import 'package:soco/src/core/data/in_memory_soco_store.dart';
import 'package:soco/src/core/domain/id_generator.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/features/beans/data/in_memory_bean_repository.dart';
import 'package:soco/src/features/equipment/data/in_memory_equipment_repository.dart';
import 'package:soco/src/features/recipes/data/in_memory_recipe_repository.dart';
import 'package:soco/src/features/settings/data/in_memory_export_import_repository.dart';

export 'package:soco/src/core/data/in_memory_soco_store.dart';
export 'package:soco/src/features/beans/data/in_memory_bean_repository.dart';
export 'package:soco/src/features/equipment/data/in_memory_equipment_repository.dart';
export 'package:soco/src/features/recipes/data/in_memory_recipe_repository.dart';
export 'package:soco/src/features/settings/data/in_memory_export_import_repository.dart';

/// Builds Riverpod provider overrides wiring all 4 repositories to an isolated
/// [InMemorySocoStore] for fast, platform-channel-free widget tests.
List<Override> buildFakeRepositoryOverrides(
  InMemorySocoStore store, {
  IdGenerator? idGenerator,
}) {
  final ids = idGenerator ?? SequentialIdGenerator();
  return [
    idGeneratorProvider.overrideWithValue(ids),
    equipmentRepositoryProvider.overrideWithValue(
      InMemoryEquipmentRepository(store),
    ),
    beanRepositoryProvider.overrideWithValue(InMemoryBeanRepository(store)),
    recipeRepositoryProvider.overrideWithValue(
      InMemoryRecipeRepository(store, idGenerator: ids),
    ),
    exportImportRepositoryProvider.overrideWithValue(
      InMemoryExportImportRepository(store),
    ),
  ];
}
