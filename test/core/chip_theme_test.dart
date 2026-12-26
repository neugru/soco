import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';

import '../fakes/fake_repositories.dart';

void main() {
  group('AppTheme chipTheme', () {
    for (final entry in <(String, ThemeData, AppColorTokens)>[
      ('light', AppTheme.light(), AppColorTokens.light),
      ('dark', AppTheme.dark(), AppColorTokens.dark),
    ]) {
      final (label, theme, colors) = entry;

      test('configures Swiss minimal chip tokens in $label mode', () {
        final chipTheme = theme.chipTheme;

        expect(chipTheme.showCheckmark, isFalse);
        expect(chipTheme.elevation, 0);
        expect(chipTheme.pressElevation, 0);
        expect(chipTheme.surfaceTintColor, Colors.transparent);
        expect(chipTheme.backgroundColor, colors.surface);
        expect(chipTheme.selectedColor, colors.accentSubtle);
        expect(chipTheme.secondarySelectedColor, colors.accentSubtle);
        expect(chipTheme.disabledColor, colors.surfaceMuted);
        expect(chipTheme.iconTheme?.color, colors.inkSecondary);
        expect(chipTheme.iconTheme?.size, 16);
        expect(chipTheme.secondaryLabelStyle?.color, colors.accent);

        final unselectedSide = WidgetStateProperty.resolveAs<BorderSide?>(
          chipTheme.side,
          const <WidgetState>{},
        );
        final selectedSide = WidgetStateProperty.resolveAs<BorderSide?>(
          chipTheme.side,
          const <WidgetState>{WidgetState.selected},
        );
        expect(unselectedSide, AppRadius.hairlineSide(colors.border));
        expect(selectedSide, AppRadius.hairlineSide(colors.accent));

        final unselectedLabelColor = WidgetStateProperty.resolveAs<Color?>(
          chipTheme.labelStyle?.color,
          const <WidgetState>{},
        );
        final selectedLabelColor = WidgetStateProperty.resolveAs<Color?>(
          chipTheme.labelStyle?.color,
          const <WidgetState>{WidgetState.selected},
        );
        expect(unselectedLabelColor, colors.inkSecondary);
        expect(selectedLabelColor, colors.accent);

        final unselectedDeleteColor = WidgetStateProperty.resolveAs<Color?>(
          chipTheme.deleteIconColor,
          const <WidgetState>{},
        );
        final selectedDeleteColor = WidgetStateProperty.resolveAs<Color?>(
          chipTheme.deleteIconColor,
          const <WidgetState>{WidgetState.selected},
        );
        expect(unselectedDeleteColor, colors.inkSecondary);
        expect(selectedDeleteColor, colors.accent);
      });
    }
  });

  group('FilterChip and ChoiceChip rendering', () {
    for (final entry in <(String, ThemeMode, AppColorTokens)>[
      ('light', ThemeMode.light, AppColorTokens.light),
      ('dark', ThemeMode.dark, AppColorTokens.dark),
    ]) {
      final (label, themeMode, colors) = entry;

      testWidgets(
        'renders hairline border, accent tint, visible avatar, and stable '
        'size on toggle in $label mode',
        (tester) async {
          tester.view.physicalSize = const Size(1200, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final store = InMemorySocoStore();
          addTearDown(store.dispose);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                ...buildFakeRepositoryOverrides(store),
                themeModeControllerProvider.overrideWithValue(themeMode),
              ],
              child: const SocoApp(),
            ),
          );
          await tester.pumpAndSettle();

          // Recipes tab: Favorites (FilterChip with avatar) + Grinder
          // (ChoiceChip with avatar).
          final favoritesChip = find.widgetWithText(FilterChip, 'Favorites');
          final grinderChip = find.widgetWithText(ChoiceChip, 'Grinder');

          final favoritesSizeBefore = tester.getSize(favoritesChip);
          final grinderSizeBefore = tester.getSize(grinderChip);

          _expectChipVisualState(
            tester,
            chipFinder: favoritesChip,
            labelText: 'Favorites',
            colors: colors,
            selected: false,
            expectedIcon: Icons.star_outline,
          );
          _expectChipVisualState(
            tester,
            chipFinder: grinderChip,
            labelText: 'Grinder',
            colors: colors,
            selected: false,
            expectedIcon: EquipmentType.grinder.icon,
          );

          await tester.tap(favoritesChip);
          await tester.pumpAndSettle();
          await tester.tap(grinderChip);
          await tester.pumpAndSettle();

          _expectChipVisualState(
            tester,
            chipFinder: favoritesChip,
            labelText: 'Favorites',
            colors: colors,
            selected: true,
            expectedIcon: Icons.star,
          );
          _expectChipVisualState(
            tester,
            chipFinder: grinderChip,
            labelText: 'Grinder',
            colors: colors,
            selected: true,
            expectedIcon: EquipmentType.grinder.icon,
          );

          expect(tester.getSize(favoritesChip), favoritesSizeBefore);
          expect(tester.getSize(grinderChip), grinderSizeBefore);

          // Equipment tab: All (text-only ChoiceChip), Brewer (avatar
          // ChoiceChip), Show archived (text-only FilterChip).
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationRail),
              matching: find.text('Equipment'),
            ),
          );
          await tester.pumpAndSettle();

          final allChip = find.widgetWithText(ChoiceChip, 'All');
          final brewerChip = find.widgetWithText(ChoiceChip, 'Brewer');
          final showArchivedChip = find.widgetWithText(
            FilterChip,
            'Show archived',
          );

          final allSizeBefore = tester.getSize(allChip);
          final brewerSizeBefore = tester.getSize(brewerChip);
          final showArchivedSizeBefore = tester.getSize(showArchivedChip);

          _expectChipVisualState(
            tester,
            chipFinder: allChip,
            labelText: 'All',
            colors: colors,
            selected: true,
          );
          _expectChipVisualState(
            tester,
            chipFinder: brewerChip,
            labelText: 'Brewer',
            colors: colors,
            selected: false,
            expectedIcon: EquipmentType.brewer.icon,
          );
          _expectChipVisualState(
            tester,
            chipFinder: showArchivedChip,
            labelText: 'Show archived',
            colors: colors,
            selected: false,
          );

          await tester.tap(brewerChip);
          await tester.pumpAndSettle();
          await tester.tap(showArchivedChip);
          await tester.pumpAndSettle();

          _expectChipVisualState(
            tester,
            chipFinder: allChip,
            labelText: 'All',
            colors: colors,
            selected: false,
          );
          _expectChipVisualState(
            tester,
            chipFinder: brewerChip,
            labelText: 'Brewer',
            colors: colors,
            selected: true,
            expectedIcon: EquipmentType.brewer.icon,
          );
          _expectChipVisualState(
            tester,
            chipFinder: showArchivedChip,
            labelText: 'Show archived',
            colors: colors,
            selected: true,
          );

          expect(tester.getSize(allChip), allSizeBefore);
          expect(tester.getSize(brewerChip), brewerSizeBefore);
          expect(tester.getSize(showArchivedChip), showArchivedSizeBefore);

          // Beans tab: Archived (text-only FilterChip beside search TextField).
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationRail),
              matching: find.text('Beans'),
            ),
          );
          await tester.pumpAndSettle();

          final archivedChip = find.widgetWithText(FilterChip, 'Archived');
          final searchField = find.byType(TextField).first;

          final archivedSizeBefore = tester.getSize(archivedChip);
          final searchFieldSizeBefore = tester.getSize(searchField);

          _expectChipVisualState(
            tester,
            chipFinder: archivedChip,
            labelText: 'Archived',
            colors: colors,
            selected: false,
          );

          await tester.tap(archivedChip);
          await tester.pumpAndSettle();

          _expectChipVisualState(
            tester,
            chipFinder: archivedChip,
            labelText: 'Archived',
            colors: colors,
            selected: true,
          );

          expect(tester.getSize(archivedChip), archivedSizeBefore);
          expect(tester.getSize(searchField), searchFieldSizeBefore);
        },
      );
    }
  });
}

void _expectChipVisualState(
  WidgetTester tester, {
  required Finder chipFinder,
  required String labelText,
  required AppColorTokens colors,
  required bool selected,
  IconData? expectedIcon,
}) {
  final ink = tester.widget<Ink>(
    find.descendant(of: chipFinder, matching: find.byType(Ink)),
  );
  final decoration = ink.decoration! as ShapeDecoration;
  final shape = decoration.shape as OutlinedBorder;

  expect(decoration.color, selected ? colors.accentSubtle : colors.surface);
  expect(
    shape.side,
    AppRadius.hairlineSide(selected ? colors.accent : colors.border),
  );

  final labelRender = tester.renderObject<RenderParagraph>(
    find.descendant(of: chipFinder, matching: find.text(labelText)),
  );
  expect(
    labelRender.text.style?.color,
    selected ? colors.accent : colors.inkSecondary,
  );

  if (expectedIcon != null) {
    final iconFinder = find.descendant(
      of: chipFinder,
      matching: find.byIcon(expectedIcon),
    );
    expect(iconFinder, findsOneWidget);
    final icon = tester.widget<Icon>(iconFinder);
    expect(icon.color, selected ? colors.accent : colors.inkSecondary);
  }
}
