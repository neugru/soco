import 'dart:async';

import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';

/// Reactive in-memory backing store used by unit/widget test fakes and
/// unconfigured Web session previews.
class InMemorySocoStore {
  /// Creates an empty [InMemorySocoStore].
  new();

  /// Equipment rows indexed by UUID.
  final Map<String, Equipment> equipment = <String, Equipment>{};

  /// Equipment custom setting definitions indexed by UUID.
  final Map<String, EquipmentSetting> equipmentSettings =
      <String, EquipmentSetting>{};

  /// Coffee bean rows indexed by UUID.
  final Map<String, Bean> beans = <String, Bean>{};

  /// Recipe rows indexed by UUID.
  final Map<String, Recipe> recipes = <String, Recipe>{};

  /// Recipe-equipment links indexed by UUID.
  final Map<String, RecipeEquipment> recipeEquipment =
      <String, RecipeEquipment>{};

  /// Recipe custom setting value rows indexed by UUID.
  final Map<String, RecipeSettingValue> recipeSettingValues =
      <String, RecipeSettingValue>{};

  /// Recipe freeform extra field rows indexed by UUID.
  final Map<String, RecipeExtraField> recipeExtraFields =
      <String, RecipeExtraField>{};

  final StreamController<int> _changes = StreamController<int>.broadcast();
  int _revision = 0;

  /// Emits an initial snapshot immediately upon subscription and re-emits
  /// computed snapshots whenever [notify] is called.
  Stream<T> watch<T>(T Function() compute) {
    late StreamController<T> controller;
    StreamSubscription<int>? subscription;

    controller = StreamController<T>(
      onListen: () {
        controller.add(compute());
        subscription = _changes.stream.listen((_) {
          if (!controller.isClosed) {
            controller.add(compute());
          }
        });
      },
      onCancel: () async {
        await subscription?.cancel();
      },
    );

    return controller.stream;
  }

  /// Notifies all active listeners that store state changed.
  void notify() {
    _revision++;
    if (!_changes.isClosed) {
      _changes.add(_revision);
    }
  }

  /// Clears every entity map and notifies listeners.
  void clear() {
    equipment.clear();
    equipmentSettings.clear();
    beans.clear();
    recipes.clear();
    recipeEquipment.clear();
    recipeSettingValues.clear();
    recipeExtraFields.clear();
    notify();
  }

  /// Releases the internal broadcast stream controller.
  Future<void> dispose() => _changes.close();
}
