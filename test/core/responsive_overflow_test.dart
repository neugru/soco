import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

import '../fakes/fake_repositories.dart';

void main() {
  testWidgets(
    '800x320 short wide viewport scrolls NavigationRail without overflow '
    'and keeps Settings reachable',
    (tester) async {
      tester.view.physicalSize = const Size(800, 320);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildFakeRepositoryOverrides(store),
          child: const MediaQuery(
            data: MediaQueryData(
              size: Size(800, 320),
              textScaler: TextScaler.linear(1.3),
            ),
            child: SocoApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.takeException(), isNull);

      final settingsTab = find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Settings'),
      );
      await tester.ensureVisible(settingsTab);
      await tester.pumpAndSettle();

      await tester.tap(settingsTab);
      await tester.pumpAndSettle();

      expect(find.text('Theme Mode'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '360x400 short narrow viewport scrolls EmptyStateView and ErrorStateView '
    'without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildFakeRepositoryOverrides(store),
          child: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 400),
              textScaler: TextScaler.linear(1.3),
            ),
            child: SocoApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(tester.takeException(), isNull);

      final createButton = find.text('Create Recipe');
      await tester.ensureVisible(createButton);
      await tester.pumpAndSettle();
      expect(tester.getRect(createButton).bottom, lessThanOrEqualTo(400));
      expect(tester.takeException(), isNull);

      // Tight EmptyStateView container scrolls cleanly and invokes its CTA.
      var created = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 140),
              textScaler: TextScaler.linear(1.4),
            ),
            child: Scaffold(
              body: EmptyStateView(
                icon: Icons.menu_book_outlined,
                title: 'No recipes yet',
                subtitle: 'Add a recipe to get started.',
                actionLabel: 'Create Recipe',
                onAction: () => created = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Create Recipe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Recipe'));
      expect(created, isTrue);

      // Tight ErrorStateView container also scrolls cleanly with retry CTA.
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 140),
              textScaler: TextScaler.linear(1.4),
            ),
            child: Scaffold(
              body: ErrorStateView(
                message: 'Unable to load recipes right now.',
                onRetry: () => retried = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final retryButton = find.text('Try again');
      await tester.ensureVisible(retryButton);
      await tester.pumpAndSettle();
      await tester.tap(retryButton);
      expect(retried, isTrue);
    },
  );

  testWidgets('360x560 compact phone keeps Recipes AppBar title visible and '
      'NavigationBar labels on a single line at enlarged text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = InMemorySocoStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildFakeRepositoryOverrides(store),
        child: const MediaQuery(
          data: MediaQueryData(
            size: Size(360, 560),
            textScaler: TextScaler.linear(1.3),
          ),
          child: SocoApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Recipes AppBar title remains visible alongside SyncStatusBadge and +.
    final appBarTitle = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Recipes'),
    );
    final syncBadge = find.byType(SyncStatusBadge);
    final addButton = find.byTooltip('New recipe');

    final titleRect = tester.getRect(appBarTitle);
    final badgeRect = tester.getRect(syncBadge);
    final addRect = tester.getRect(addButton);

    expect(titleRect.width, greaterThan(48));
    expect(titleRect.right, lessThanOrEqualTo(badgeRect.left));
    expect(badgeRect.right, lessThanOrEqualTo(addRect.left));

    // All NavigationBar labels (especially "Equipment") stay on 1 line.
    for (final label in ['Recipes', 'Equipment', 'Beans', 'Settings']) {
      final labelFinder = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );
      expect(labelFinder, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(labelFinder);
      expect(
        paragraph.textSize.height,
        lessThan(28),
        reason: '$label wrapped onto multiple lines in NavigationBar',
      );
    }
  });
}
