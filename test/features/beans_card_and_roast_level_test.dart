import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';
import 'package:soco/src/core/preferences/app_preferences.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/domain/roast_level.dart';
import 'package:soco/src/features/beans/presentation/widgets/roast_level_widgets.dart';

import '../fakes/fake_repositories.dart';

void main() {
  group('RoastLevel.tryParse', () {
    test('parses numeric 1-5 strings and common legacy labels', () {
      expect(RoastLevel.tryParse('1'), RoastLevel.light);
      expect(RoastLevel.tryParse('3'), RoastLevel.medium);
      expect(RoastLevel.tryParse('5'), RoastLevel.dark);
      expect(RoastLevel.tryParse('Light'), RoastLevel.light);
      expect(RoastLevel.tryParse('medium dark'), RoastLevel.mediumDark);
      expect(RoastLevel.tryParse('Espresso'), RoastLevel.dark);
    });

    test('returns null for empty, out-of-range, or unrecognized text', () {
      expect(RoastLevel.tryParse(null), isNull);
      expect(RoastLevel.tryParse('   '), isNull);
      expect(RoastLevel.tryParse('0'), isNull);
      expect(RoastLevel.tryParse('6'), isNull);
      expect(RoastLevel.tryParse('Nordic custom'), isNull);
    });
  });

  testWidgets(
    'bean card centers chevron on header, places roast beans before origin in '
    'row 2, and toggles compact/detailed density from Settings with persistence',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);
      final prefs = AppPreferences.memory();
      final now = DateTime.utc(2027);
      store.beans['bean-1'] = Bean(
        id: 'bean-1',
        roaster: 'Ettli',
        name: 'Roma',
        origin: 'Brazil',
        process: 'Washed',
        roastLevel: '4',
        weightG: 500,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...buildFakeRepositoryOverrides(store),
            appPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const SocoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Beans'));
      await tester.pumpAndSettle();

      // AppBar stays minimal with no density toggle button next to archive.
      expect(find.byTooltip('Compact view'), findsNothing);
      expect(find.byTooltip('Show details'), findsNothing);

      // Detailed by default: roast indicator sits before origin on row 2.
      expect(find.text('Brazil · Washed'), findsOneWidget);
      expect(find.text('500 g'), findsOneWidget);
      expect(find.byType(RoastLevelIndicator), findsOneWidget);

      final roastRect = tester.getRect(find.byType(RoastLevelIndicator));
      final originRect = tester.getRect(find.text('Brazil · Washed'));
      expect(roastRect.right, lessThan(originRect.left));
      expect((roastRect.center.dy - originRect.center.dy).abs(), lessThan(4));

      // Chevron is vertically centered with the roaster + bean name block.
      final roasterTop = tester.getTopLeft(find.text('Ettli')).dy;
      final nameBottom = tester.getBottomLeft(find.text('Roma')).dy;
      final headerCenterY = (roasterTop + nameBottom) / 2;
      final chevronCenterY = tester
          .getCenter(find.byIcon(Icons.chevron_right))
          .dy;
      expect((chevronCenterY - headerCenterY).abs(), lessThanOrEqualTo(2));

      // Toggle Beans card density to compact inside Settings -> Appearance.
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      expect(find.text('BEANS'), findsOneWidget);

      final compactSwitch = find.widgetWithText(
        SwitchListTile,
        'Compact cards',
      );
      await tester.ensureVisible(compactSwitch);
      await tester.tap(compactSwitch);
      await tester.pumpAndSettle();
      expect(prefs.loadBeansCardDetailed(), isFalse);

      // Return to Beans tab and verify compact card + centered chevron.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Beans'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Brazil · Washed'), findsNothing);
      expect(find.text('500 g'), findsNothing);
      expect(find.byType(RoastLevelIndicator), findsNothing);

      final compactChevronY = tester
          .getCenter(find.byIcon(Icons.chevron_right))
          .dy;
      final cardCenterY = tester
          .getCenter(
            find.ancestor(
              of: find.text('Roma'),
              matching: find.byType(HairlineCard),
            ),
          )
          .dy;
      expect((compactChevronY - cardCenterY).abs(), lessThanOrEqualTo(2));
    },
  );

  testWidgets(
    'bean form uses 1-5 roast level picker, saves value, and clears on retap',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildFakeRepositoryOverrides(store),
          child: const SocoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Beans'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add bean'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Roaster'),
        'Ettli',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bean name'),
        'Roma',
      );

      final level4 = find.bySemanticsLabel('Roast level 4 of 5, Medium-Dark');
      await tester.ensureVisible(level4);
      await tester.tap(level4);
      await tester.pumpAndSettle();
      expect(find.text('4/5 · Medium-Dark'), findsOneWidget);

      // Re-tapping clears back to unset, then select 3.
      await tester.tap(level4);
      await tester.pumpAndSettle();
      expect(find.text('Not set'), findsOneWidget);

      final level3 = find.bySemanticsLabel('Roast level 3 of 5, Medium');
      await tester.tap(level3);
      await tester.pumpAndSettle();
      expect(find.text('3/5 · Medium'), findsOneWidget);

      final saveBtn = find.text('Save bean');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.byType(RoastLevelIndicator), findsOneWidget);
      expect(find.text('Medium (3/5)'), findsOneWidget);
    },
  );
}
