import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/units.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';
import 'package:soco/src/features/recipes/presentation/recipe_detail_screen.dart';

import '../fakes/fake_repositories.dart';

void main() {
  final now = DateTime.utc(2026, 12, 26, 10);

  testWidgets(
    'Bento recipe detail renders multi-equipment settings, extra fields, '
    'and soft-deleted historical setting cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      final machine = Equipment(
        id: 'eq-m',
        name: 'Lelit Mara X',
        type: EquipmentType.espressoMachine,
        createdAt: now,
        updatedAt: now,
      );
      final grinder = Equipment(
        id: 'eq-g',
        name: 'Niche Zero',
        type: EquipmentType.grinder,
        createdAt: now,
        updatedAt: now,
      );
      final removedTempSetting = EquipmentSetting(
        id: 'set-temp',
        equipmentId: 'eq-m',
        name: 'Boiler Temp',
        valueType: SettingValueType.number,
        unit: '°C',
        createdAt: now,
        updatedAt: now,
        deletedAt: now,
      );
      final grindSetting = EquipmentSetting(
        id: 'set-grind',
        equipmentId: 'eq-g',
        name: 'Grind Dial',
        valueType: SettingValueType.number,
        unit: 'ticks',
        createdAt: now,
        updatedAt: now,
      );
      final bean = Bean(
        id: 'bean-1',
        roaster: 'Five Elephant',
        name: 'Kenya AA',
        origin: 'Kenya',
        process: 'Washed',
        createdAt: now,
        updatedAt: now,
      );
      final recipe = Recipe(
        id: 'rec-1',
        beanId: 'bean-1',
        title: 'Dialed Espresso',
        doseG: 18,
        yieldG: 36,
        targetTimeS: 28,
        favorite: true,
        notes: 'Balanced sweetness',
        createdAt: now,
        updatedAt: now,
      );

      store.equipment[machine.id] = machine;
      store.equipment[grinder.id] = grinder;
      store.equipmentSettings[removedTempSetting.id] = removedTempSetting;
      store.equipmentSettings[grindSetting.id] = grindSetting;
      store.beans[bean.id] = bean;
      store.recipes[recipe.id] = recipe;
      store.recipeEquipment['l1'] = RecipeEquipment(
        id: 'l1',
        recipeId: recipe.id,
        equipmentId: machine.id,
        createdAt: now,
        updatedAt: now,
      );
      store.recipeEquipment['l2'] = RecipeEquipment(
        id: 'l2',
        recipeId: recipe.id,
        equipmentId: grinder.id,
        sortOrder: 1,
        createdAt: now,
        updatedAt: now,
      );
      store.recipeSettingValues['v1'] = RecipeSettingValue(
        id: 'v1',
        recipeId: recipe.id,
        equipmentId: machine.id,
        settingId: removedTempSetting.id,
        value: '93',
        settingNameSnapshot: 'Boiler Temp',
        unitSnapshot: '°C',
        createdAt: now,
        updatedAt: now,
      );
      store.recipeSettingValues['v2'] = RecipeSettingValue(
        id: 'v2',
        recipeId: recipe.id,
        equipmentId: grinder.id,
        settingId: grindSetting.id,
        value: '15.5',
        settingNameSnapshot: 'Grind Dial',
        unitSnapshot: 'ticks',
        createdAt: now,
        updatedAt: now,
      );
      store.recipeExtraFields['x1'] = RecipeExtraField(
        id: 'x1',
        recipeId: recipe.id,
        label: 'WDT',
        value: 'Yes',
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildFakeRepositoryOverrides(store),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const RecipeDetailScreen(recipeId: 'rec-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Bento core metrics.
      expect(find.text('18.0 g'), findsOneWidget);
      expect(find.text('36.0 g'), findsOneWidget);
      expect(find.text('1 : 2.0'), findsOneWidget);
      expect(find.text('28 s'), findsOneWidget);

      // Bean & multi-equipment blocks.
      expect(find.text('Kenya AA'), findsOneWidget);
      expect(find.text('Lelit Mara X'), findsOneWidget);
      expect(find.text('Niche Zero'), findsOneWidget);

      // Active & soft-deleted historical settings.
      expect(find.text('Boiler Temp'), findsOneWidget);
      expect(find.text('(removed)'), findsOneWidget);
      expect(find.text('93 °C'), findsOneWidget);
      expect(find.text('Grind Dial'), findsOneWidget);
      expect(find.text('15.5 ticks'), findsOneWidget);

      // Extra fields & notes.
      expect(find.text('WDT'), findsOneWidget);
      expect(find.text('Yes'), findsOneWidget);
      expect(find.text('Balanced sweetness'), findsOneWidget);
    },
  );

  testWidgets('renders dash placeholders when nullable metrics are unset', (
    tester,
  ) async {
    final store = InMemorySocoStore();
    addTearDown(store.dispose);

    store.recipes['rec-empty'] = Recipe(
      id: 'rec-empty',
      title: 'Minimal Recipe',
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildFakeRepositoryOverrides(store),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const RecipeDetailScreen(recipeId: 'rec-empty'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(Units.emptyDash), findsNWidgets(4));
  });
}
