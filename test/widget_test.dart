import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soco/src/app.dart';

void main() {
  testWidgets('SocoApp boots onto the Recipes tab', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SocoApp()));
    await tester.pumpAndSettle();

    expect(find.text('Recipes'), findsWidgets);
  });
}
