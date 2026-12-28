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
  group('AppTheme chipTheme and popupMenuTheme', () {
    for (final entry in <(String, ThemeData, AppColorTokens)>[
      ('light', AppTheme.light(), AppColorTokens.light),
      ('dark', AppTheme.dark(), AppColorTokens.dark),
    ]) {
      final (label, theme, colors) = entry;

      test('configures Swiss minimal chip & popup tokens in $label mode', () {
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
        final focusedSide = WidgetStateProperty.resolveAs<BorderSide?>(
          chipTheme.side,
          const <WidgetState>{WidgetState.focused},
        );
        expect(unselectedSide, AppRadius.hairlineSide(colors.controlBorder));
        expect(selectedSide, AppRadius.hairlineSide(colors.accent));
        expect(focusedSide, AppRadius.focusSide(colors.focusRing));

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

        final popupTheme = theme.popupMenuTheme;
        expect(popupTheme.elevation, 0);
        expect(popupTheme.shadowColor, Colors.transparent);
        expect(popupTheme.surfaceTintColor, Colors.transparent);
        expect(popupTheme.color, colors.surface);
        expect(popupTheme.position, PopupMenuPosition.under);
        expect(
          popupTheme.shape,
          RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: AppRadius.hairlineSide(colors.border),
          ),
        );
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
        'size on FilterChip & ChoiceChip in $label mode',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: themeMode,
              home: const _ChipHarness(),
            ),
          );
          await tester.pumpAndSettle();

          final iconFilterChip = find.widgetWithText(FilterChip, 'Starred');
          final textFilterChip = find.widgetWithText(FilterChip, 'Tagged');

          final iconFilterSizeBefore = tester.getSize(iconFilterChip);
          final textFilterSizeBefore = tester.getSize(textFilterChip);

          _expectChipVisualState(
            tester,
            chipFinder: iconFilterChip,
            labelText: 'Starred',
            colors: colors,
            selected: false,
            expectedIcon: Icons.star_outline,
          );
          _expectChipVisualState(
            tester,
            chipFinder: textFilterChip,
            labelText: 'Tagged',
            colors: colors,
            selected: false,
          );

          await tester.tap(iconFilterChip);
          await tester.pumpAndSettle();
          await tester.tap(textFilterChip);
          await tester.pumpAndSettle();

          _expectChipVisualState(
            tester,
            chipFinder: iconFilterChip,
            labelText: 'Starred',
            colors: colors,
            selected: true,
            expectedIcon: Icons.star,
          );
          _expectChipVisualState(
            tester,
            chipFinder: textFilterChip,
            labelText: 'Tagged',
            colors: colors,
            selected: true,
          );

          expect(tester.getSize(iconFilterChip), iconFilterSizeBefore);
          expect(tester.getSize(textFilterChip), textFilterSizeBefore);
        },
      );

      testWidgets(
        'renders stable ChoiceChips on Equipment list in $label mode',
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

          await tester.tap(
            find.descendant(
              of: find.byType(NavigationRail),
              matching: find.text('Equipment'),
            ),
          );
          await tester.pumpAndSettle();

          final allChip = find.widgetWithText(ChoiceChip, 'All');
          final brewerChip = find.widgetWithText(ChoiceChip, 'Brewer');

          final allSizeBefore = tester.getSize(allChip);
          final brewerSizeBefore = tester.getSize(brewerChip);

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

          await tester.tap(brewerChip);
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

          expect(tester.getSize(allChip), allSizeBefore);
          expect(tester.getSize(brewerChip), brewerSizeBefore);
        },
      );
    }
  });
}

class _ChipHarness extends StatefulWidget {
  const new();

  @override
  State<_ChipHarness> createState() => _ChipHarnessState();
}

class _ChipHarnessState extends State<_ChipHarness> {
  bool _starred = false;
  bool _tagged = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      body: Wrap(
        spacing: AppSpacing.sm,
        children: [
          FilterChip(
            avatar: Icon(
              _starred ? Icons.star : Icons.star_outline,
              size: 16,
              color: _starred ? colors.accent : colors.inkSecondary,
            ),
            label: const Text('Starred'),
            selected: _starred,
            onSelected: (value) => setState(() => _starred = value),
          ),
          FilterChip(
            label: const Text('Tagged'),
            selected: _tagged,
            onSelected: (value) => setState(() => _tagged = value),
          ),
        ],
      ),
    );
  }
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
    AppRadius.hairlineSide(selected ? colors.accent : colors.controlBorder),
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
