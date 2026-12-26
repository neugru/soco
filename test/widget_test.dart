import 'package:flutter_test/flutter_test.dart';
import 'package:soco/main.dart';

void main() {
  testWidgets('renders Soco bootstrap widget', (tester) async {
    await tester.pumpWidget(const SocoBootstrapApp());

    expect(find.text('Soco'), findsOneWidget);
  });
}
