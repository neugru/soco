import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';

import '../fakes/fake_repositories.dart';

void main() {
  testWidgets('renders mobile NavigationBar and switches all 4 tabs', (
    tester,
  ) async {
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

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('No recipes yet'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Equipment'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No equipment yet'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Beans'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No beans yet'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Data & backup'), findsWidgets);
    expect(find.text('Account & sync'), findsOneWidget);
    expect(find.text('Privacy policy & Impressum'), findsOneWidget);
  });

  testWidgets('renders wide NavigationRail on desktop viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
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

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('soco'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Equipment'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No equipment yet'), findsOneWidget);
  });
}
