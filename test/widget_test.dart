import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soco/src/app.dart';

import 'fakes/fake_repositories.dart';

void main() {
  testWidgets('SocoApp boots onto the Recipes tab', (tester) async {
    final store = InMemorySocoStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildFakeRepositoryOverrides(store),
        child: const SocoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recipes'), findsWidgets);
    expect(find.text('No recipes yet'), findsOneWidget);
  });
}
