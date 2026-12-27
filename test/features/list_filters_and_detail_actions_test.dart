import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';

import '../fakes/fake_repositories.dart';

void main() {
  final now = DateTime.utc(2026, 12, 26, 12);

  testWidgets(
    'Recipes list aligns Bean dropdown and Favorites toggle on one row '
    'without overflow at 360px and filters correctly',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      final longBean = Bean(
        id: 'bean-1',
        roaster: 'Square Mile Coffee Roasters',
        name: 'Red Brick Seasonal Espresso Blend',
        createdAt: now,
        updatedAt: now,
      );
      final secondBean = Bean(
        id: 'bean-2',
        roaster: 'The Barn',
        name: 'Worka Sakaro',
        createdAt: now,
        updatedAt: now,
      );
      store.beans[longBean.id] = longBean;
      store.beans[secondBean.id] = secondBean;

      store.recipes['rec-1'] = Recipe(
        id: 'rec-1',
        beanId: longBean.id,
        title: 'Morning Espresso',
        favorite: true,
        createdAt: now,
        updatedAt: now,
      );
      store.recipes['rec-2'] = Recipe(
        id: 'rec-2',
        beanId: secondBean.id,
        title: 'Afternoon Pour-Over',
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...buildFakeRepositoryOverrides(store),
            themeModeControllerProvider.overrideWithValue(ThemeMode.light),
          ],
          child: const SocoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Equipment-type ChoiceChips are removed from Recipes list.
      expect(find.byType(ChoiceChip), findsNothing);
      expect(tester.takeException(), isNull);

      final dropdownFinder = find.byType(SocoSelectField<String?>);
      final favoritesFinder = find.byTooltip('Show favorites only');
      expect(dropdownFinder, findsOneWidget);
      expect(favoritesFinder, findsOneWidget);

      final dropdownRect = tester.getRect(dropdownFinder);
      final favoritesRect = tester.getRect(favoritesFinder);
      expect(dropdownRect.top, favoritesRect.top);
      expect(dropdownRect.height, favoritesRect.height);
      expect(favoritesRect.width, greaterThanOrEqualTo(48));
      expect(favoritesRect.height, greaterThanOrEqualTo(48));
      expect(dropdownRect.right, lessThan(favoritesRect.left));

      // Verify inactive Favorites styling.
      final inactiveMaterial = tester.widget<Material>(
        find.descendant(of: favoritesFinder, matching: find.byType(Material)),
      );
      expect(inactiveMaterial.color, AppColorTokens.light.surface);
      expect(
        (inactiveMaterial.shape! as RoundedRectangleBorder).side,
        AppRadius.hairlineSide(AppColorTokens.light.controlBorder),
      );
      expect(
        find.descendant(
          of: favoritesFinder,
          matching: find.byIcon(Icons.star_outline),
        ),
        findsOneWidget,
      );

      // Toggle Favorites active.
      await tester.tap(favoritesFinder);
      await tester.pumpAndSettle();

      final activeFavoritesFinder = find.byTooltip('Show all recipes');
      expect(activeFavoritesFinder, findsOneWidget);
      final activeMaterial = tester.widget<Material>(
        find.descendant(
          of: activeFavoritesFinder,
          matching: find.byType(Material),
        ),
      );
      expect(activeMaterial.color, AppColorTokens.light.accentSubtle);
      expect(
        (activeMaterial.shape! as RoundedRectangleBorder).side,
        AppRadius.hairlineSide(AppColorTokens.light.accent),
      );
      expect(
        find.descendant(
          of: activeFavoritesFinder,
          matching: find.byIcon(Icons.star),
        ),
        findsOneWidget,
      );
      expect(find.text('Morning Espresso'), findsOneWidget);
      expect(find.text('Afternoon Pour-Over'), findsNothing);

      // Reset Favorites and filter via Bean dropdown.
      await tester.tap(activeFavoritesFinder);
      await tester.pumpAndSettle();
      expect(find.text('Afternoon Pour-Over'), findsOneWidget);

      await tester.tap(dropdownFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('The Barn · Worka Sakaro').last);
      await tester.pumpAndSettle();

      expect(find.text('Morning Espresso'), findsNothing);
      expect(find.text('Afternoon Pour-Over'), findsOneWidget);
    },
  );

  testWidgets(
    'Equipment and Beans lists share consistent AppBar archive toggles',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      store.equipment['eq-active'] = Equipment(
        id: 'eq-active',
        name: 'Lelit Mara X',
        type: EquipmentType.espressoMachine,
        createdAt: now,
        updatedAt: now,
      );
      store.equipment['eq-archived'] = Equipment(
        id: 'eq-archived',
        name: 'Old Blade Grinder',
        type: EquipmentType.grinder,
        archived: true,
        createdAt: now,
        updatedAt: now,
      );
      store.beans['bean-active'] = Bean(
        id: 'bean-active',
        roaster: 'Five Elephant',
        name: 'Kenya AA',
        createdAt: now,
        updatedAt: now,
      );
      store.beans['bean-archived'] = Bean(
        id: 'bean-archived',
        roaster: 'Bonanza',
        name: 'Retired Lot',
        archived: true,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...buildFakeRepositoryOverrides(store),
            themeModeControllerProvider.overrideWithValue(ThemeMode.light),
          ],
          child: const SocoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Equipment list: AppBar archive toggle immediately left of Add button.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Equipment'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FilterChip), findsNothing);
      final eqShowArchived = find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Show archived'),
      );
      final eqAdd = find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Add equipment'),
      );
      expect(eqShowArchived, findsOneWidget);
      expect(
        find.descendant(
          of: eqShowArchived,
          matching: find.byIcon(Icons.inventory_2_outlined),
        ),
        findsOneWidget,
      );
      final eqArchiveRect = tester.getRect(eqShowArchived);
      final eqAddRect = tester.getRect(eqAdd);
      expect(eqArchiveRect.width, greaterThanOrEqualTo(48));
      expect(eqArchiveRect.height, greaterThanOrEqualTo(48));
      expect(eqArchiveRect.right, lessThanOrEqualTo(eqAddRect.left));

      expect(find.text('Lelit Mara X'), findsOneWidget);
      expect(find.text('Old Blade Grinder'), findsNothing);

      await tester.tap(eqShowArchived);
      await tester.pumpAndSettle();

      final eqShowActive = find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Show active'),
      );
      expect(eqShowActive, findsOneWidget);
      expect(find.text('Archived equipment'), findsOneWidget);
      final eqActiveIcon = tester.widget<Icon>(
        find.descendant(
          of: eqShowActive,
          matching: find.byIcon(Icons.inventory_2),
        ),
      );
      expect(eqActiveIcon.color, AppColorTokens.light.accent);
      expect(find.text('Old Blade Grinder'), findsOneWidget);
      expect(find.text('Lelit Mara X'), findsNothing);
      expect(find.text('ARCHIVED'), findsNothing);

      // Beans list: identical AppBar archive toggle immediately left of Add.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Beans'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FilterChip), findsNothing);
      final beanShowArchived = find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Show archived'),
      );
      final beanAdd = find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Add bean'),
      );
      expect(beanShowArchived, findsOneWidget);
      expect(
        find.descendant(
          of: beanShowArchived,
          matching: find.byIcon(Icons.inventory_2_outlined),
        ),
        findsOneWidget,
      );
      final beanArchiveRect = tester.getRect(beanShowArchived);
      final beanAddRect = tester.getRect(beanAdd);
      expect(beanArchiveRect.width, greaterThanOrEqualTo(48));
      expect(beanArchiveRect.height, greaterThanOrEqualTo(48));
      expect(beanArchiveRect.right, lessThanOrEqualTo(beanAddRect.left));

      expect(find.text('Kenya AA'), findsOneWidget);
      expect(find.text('Retired Lot'), findsNothing);

      await tester.tap(beanShowArchived);
      await tester.pumpAndSettle();

      final beanShowActive = find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Show active'),
      );
      expect(beanShowActive, findsOneWidget);
      expect(find.text('Archived beans'), findsOneWidget);
      final beanActiveIcon = tester.widget<Icon>(
        find.descendant(
          of: beanShowActive,
          matching: find.byIcon(Icons.inventory_2),
        ),
      );
      expect(beanActiveIcon.color, AppColorTokens.light.accent);
      expect(find.text('Retired Lot'), findsOneWidget);
      expect(find.text('Kenya AA'), findsNothing);
      expect(find.text('ARCHIVED'), findsNothing);

      // Removing all archived items shows a clear archive empty state.
      store.beans.remove('bean-archived');
      store.notify();
      await tester.pumpAndSettle();

      expect(find.text('No archived beans'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Show active'));
      await tester.pumpAndSettle();
      expect(find.text('Kenya AA'), findsOneWidget);
    },
  );

  testWidgets(
    'Detail screens keep primary actions visible and move secondary & '
    'destructive actions into overflow menu',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      store.recipes['rec-1'] = Recipe(
        id: 'rec-1',
        title: 'Dialed Espresso',
        doseG: 18,
        yieldG: 36,
        targetTimeS: 28,
        createdAt: now,
        updatedAt: now,
      );
      store.equipment['eq-1'] = Equipment(
        id: 'eq-1',
        name: 'Niche Zero',
        type: EquipmentType.grinder,
        createdAt: now,
        updatedAt: now,
      );
      store.beans['bean-1'] = Bean(
        id: 'bean-1',
        roaster: 'The Barn',
        name: 'Worka Sakaro',
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...buildFakeRepositoryOverrides(store),
            themeModeControllerProvider.overrideWithValue(ThemeMode.light),
          ],
          child: const SocoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Recipe detail: Favorite + Edit + More options (Duplicate, Delete).
      await tester.tap(find.text('Dialed Espresso'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Mark as favorite'), findsOneWidget);
      expect(find.byTooltip('Edit recipe'), findsOneWidget);
      expect(find.byTooltip('More options'), findsOneWidget);
      expect(find.byTooltip('Duplicate recipe'), findsNothing);
      expect(find.byTooltip('Delete recipe'), findsNothing);

      await tester.tap(find.byTooltip('Mark as favorite'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();

      final recipeDeleteText = tester.widget<Text>(find.text('Delete'));
      expect(recipeDeleteText.style?.color, AppColorTokens.light.danger);
      expect(find.text('Duplicate'), findsOneWidget);

      await tester.tap(find.text('Duplicate'));
      await tester.pumpAndSettle();
      expect(store.recipes.length, 2);
      expect(find.text('Dialed Espresso (Copy)'), findsOneWidget);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(
        store.recipes.values.where((r) => r.deletedAt == null),
        hasLength(1),
      );

      // Equipment detail: Edit + More options (Archive/Restore, Delete).
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Equipment'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Niche Zero'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit equipment'), findsOneWidget);
      expect(find.byTooltip('More options'), findsOneWidget);
      expect(find.byTooltip('Archive equipment'), findsNothing);
      expect(find.byTooltip('Delete equipment'), findsNothing);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Archive'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Delete')).style?.color,
        AppColorTokens.light.danger,
      );
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(store.equipment['eq-1']!.archived, isTrue);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Restore'), findsOneWidget);
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(store.equipment['eq-1']!.archived, isFalse);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(store.equipment['eq-1']!.deletedAt, isNotNull);

      // Bean detail: Edit + More options (Archive/Restore, Delete).
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Beans'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Worka Sakaro'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Edit bean'), findsOneWidget);
      expect(find.byTooltip('More options'), findsOneWidget);
      expect(find.byTooltip('Archive bean'), findsNothing);
      expect(find.byTooltip('Delete bean'), findsNothing);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Archive'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Delete')).style?.color,
        AppColorTokens.light.danger,
      );
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(store.beans['bean-1']!.archived, isTrue);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Restore'), findsOneWidget);
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(store.beans['bean-1']!.archived, isFalse);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(store.beans['bean-1']!.deletedAt, isNotNull);
    },
  );
}
