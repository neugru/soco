import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';

import '../fakes/fake_repositories.dart';

void main() {
  testWidgets(
    'creates beans, filters via search, and launches new recipe with bean',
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

      await tester.tap(find.text('Beans'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Bean'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Roaster'),
        'The Barn',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bean name'),
        'Worka Sakaro',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Origin (optional)'),
        'Ethiopia',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bag weight (g)'),
        '250',
      );
      await tester.tap(find.text('Save Bean'));
      await tester.pumpAndSettle();

      expect(find.text('Worka Sakaro'), findsWidgets);
      expect(find.text('250 g'), findsOneWidget);

      // Jump back to Beans tab and verify instant search.
      await tester.tap(find.text('Beans'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Nomatch');
      await tester.pumpAndSettle();
      expect(find.text('No matching beans'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Barn');
      await tester.pumpAndSettle();
      expect(find.text('Worka Sakaro'), findsOneWidget);

      // Open detail and trigger "New Recipe with these Beans".
      await tester.tap(find.text('Worka Sakaro'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Recipe with these Beans'));
      await tester.pumpAndSettle();

      expect(find.text('New Recipe'), findsOneWidget);
      expect(find.text('The Barn — Worka Sakaro'), findsOneWidget);
    },
  );
}
