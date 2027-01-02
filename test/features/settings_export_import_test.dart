import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/settings/domain/export_bundle.dart';
import 'package:soco/src/features/settings/presentation/data_settings_screen.dart';

import '../fakes/fake_repositories.dart';

void main() {
  final now = DateTime.utc(2026, 12, 26);

  testWidgets(
    'settings exports JSON, validates pasted import with Merge/Replace dialog, '
    'and rejects malformed JSON',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildFakeRepositoryOverrides(store),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const DataSettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Action rows omit trailing navigation chevrons.
      expect(find.byIcon(Icons.chevron_right), findsNothing);

      // Export JSON dialog renders schema v1 output.
      await tester.tap(find.text('Export data (JSON)'));
      await tester.pumpAndSettle();
      expect(find.text('Export soco data (JSON)'), findsOneWidget);
      expect(find.textContaining('"schema_version": 1'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Malformed JSON shows error dialog without mutating store.
      await tester.tap(find.text('Import JSON from text'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '{not valid json');
      await tester.tap(find.text('Validate & continue'));
      await tester.pumpAndSettle();
      expect(find.text('Invalid export file'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Valid JSON bundle displays validation counts and imports on Merge.
      final validBundle = ExportBundle(
        schemaVersion: 1,
        exportedAt: now,
        beans: [
          Bean(
            id: 'bean-import-1',
            roaster: 'Tim Wendelboe',
            name: 'Finca Tamana',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
      await tester.tap(find.text('Import JSON from text'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        jsonEncode(validBundle.toJson()),
      );
      await tester.tap(find.text('Validate & continue'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm JSON import'), findsOneWidget);
      expect(find.textContaining('Beans: 1'), findsOneWidget);
      await tester.tap(find.text('Merge'));
      await tester.pumpAndSettle();

      expect(store.beans.containsKey('bean-import-1'), isTrue);
    },
  );
}
