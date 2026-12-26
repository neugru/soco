import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';

import '../fakes/fake_repositories.dart';

void main() {
  testWidgets(
    'equipment form starts blank with zero forced settings and supports '
    'adding, reordering, and removing custom settings',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 900);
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

      // Navigate to Equipment -> Add Equipment.
      await tester.tap(find.text('Equipment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Equipment'));
      await tester.pumpAndSettle();

      // Blank canvas invariant: zero forced settings exist initially.
      expect(
        find.textContaining('No custom settings defined yet'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Lelit Mara X',
      );

      // Add first custom setting: Boiler Temp (Number, °C, default 93).
      await tester.tap(find.text('Add Setting'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Setting name'),
        'Boiler Temp',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Unit (optional)'),
        '°C',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Default value (optional)'),
        '93',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Add Setting'));
      await tester.pumpAndSettle();

      // Add second custom setting: Steam Priority (Text).
      await tester.tap(find.text('Add Setting'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Setting name'),
        'Steam Mode',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Add Setting'));
      await tester.pumpAndSettle();

      expect(find.text('Boiler Temp'), findsOneWidget);
      expect(find.text('Steam Mode'), findsOneWidget);

      // Move Steam Mode up above Boiler Temp.
      await tester.tap(find.byTooltip('Move Steam Mode up'));
      await tester.pumpAndSettle();

      // Remove Boiler Temp before saving.
      await tester.tap(find.byTooltip('Remove Boiler Temp'));
      await tester.pumpAndSettle();
      expect(find.text('Boiler Temp'), findsNothing);
      expect(find.text('Steam Mode'), findsOneWidget);

      // Save equipment and confirm detail page renders saved custom setting.
      await tester.tap(find.text('Save Equipment'));
      await tester.pumpAndSettle();

      expect(find.text('Lelit Mara X'), findsWidgets);
      expect(find.text('Steam Mode'), findsOneWidget);
      expect(store.equipment.values, hasLength(1));
      expect(store.equipmentSettings.values, hasLength(1));
    },
  );
}
