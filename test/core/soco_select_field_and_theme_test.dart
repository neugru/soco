import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/presentation/bean_form_screen.dart';
import 'package:soco/src/features/beans/presentation/beans_providers.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/presentation/recipe_form_screen.dart';
import 'package:soco/src/features/recipes/presentation/widgets/recipe_setting_inputs.dart';
import 'package:soco/src/features/settings/presentation/appearance_settings_screen.dart';

import '../fakes/fake_repositories.dart';

void main() {
  group('AppTheme Swiss minimal component alignment & WCAG AA contrast', () {
    for (final entry in <(String, ThemeData, AppColorTokens)>[
      ('light', AppTheme.light(), AppColorTokens.light),
      ('dark', AppTheme.dark(), AppColorTokens.dark),
    ]) {
      final (label, theme, colors) = entry;

      test('configures all remaining Material themes in $label mode', () {
        // Mechanical tap feedback.
        expect(theme.splashFactory, NoSplash.splashFactory);
        expect(theme.splashColor, Colors.transparent);
        expect(theme.hoverColor, colors.hoverOverlay);
        expect(theme.highlightColor, colors.hoverOverlay);
        expect(theme.focusColor, colors.focusRing.withValues(alpha: 0.16));

        // Text selection.
        expect(theme.textSelectionTheme.cursorColor, colors.accent);
        expect(theme.textSelectionTheme.selectionColor, colors.accentSubtle);
        expect(theme.textSelectionTheme.selectionHandleColor, colors.accent);

        // Scrollbar.
        expect(theme.scrollbarTheme.radius, Radius.zero);
        expect(
          theme.scrollbarTheme.thickness?.resolve(const <WidgetState>{}),
          AppSpacing.xs,
        );
        expect(
          theme.scrollbarTheme.thickness?.resolve(const {WidgetState.hovered}),
          AppSpacing.sm,
        );

        // Progress indicator.
        expect(theme.progressIndicatorTheme.color, colors.accent);
        expect(theme.progressIndicatorTheme.strokeWidth, AppSpacing.xxs);

        // Tooltip.
        final tooltipDecoration =
            theme.tooltipTheme.decoration! as BoxDecoration;
        expect(tooltipDecoration.color, colors.inkPrimary);
        expect(tooltipDecoration.borderRadius, AppRadius.smAll);
        expect(tooltipDecoration.boxShadow, isNull);
        expect(theme.tooltipTheme.textStyle?.color, colors.surface);

        // ListTile.
        expect(theme.listTileTheme.minTileHeight, AppSpacing.minTapTarget);
        expect(theme.listTileTheme.iconColor, colors.inkSecondary);
        expect(theme.listTileTheme.textColor, colors.inkPrimary);
        expect(theme.listTileTheme.selectedColor, colors.accent);
        expect(theme.listTileTheme.selectedTileColor, colors.accentSubtle);

        // SegmentedButton.
        final segStyle = theme.segmentedButtonTheme.style!;
        expect(
          segStyle.backgroundColor?.resolve(const <WidgetState>{}),
          colors.surface,
        );
        expect(
          segStyle.backgroundColor?.resolve(const {WidgetState.selected}),
          colors.accentSubtle,
        );
        expect(
          segStyle.foregroundColor?.resolve(const <WidgetState>{}),
          colors.inkSecondary,
        );
        expect(
          segStyle.foregroundColor?.resolve(const {WidgetState.selected}),
          colors.accent,
        );
        expect(
          segStyle.iconColor?.resolve(const <WidgetState>{}),
          colors.inkSecondary,
        );
        expect(
          segStyle.iconColor?.resolve(const {WidgetState.selected}),
          colors.accent,
        );
        expect(
          segStyle.shape?.resolve(const <WidgetState>{}),
          RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        );
        expect(
          segStyle.side?.resolve(const <WidgetState>{}),
          AppRadius.hairlineSide(colors.controlBorder),
        );
        expect(
          segStyle.side?.resolve(const {WidgetState.focused}),
          AppRadius.focusSide(colors.focusRing),
        );
        expect(
          theme.filledButtonTheme.style?.side?.resolve(const {
            WidgetState.focused,
          }),
          AppRadius.focusSide(colors.borderStrong),
        );
        expect(
          theme.outlinedButtonTheme.style?.side?.resolve(const {
            WidgetState.focused,
          }),
          AppRadius.focusSide(colors.focusRing),
        );

        // DatePicker.
        final datePicker = theme.datePickerTheme;
        expect(datePicker.elevation, 0);
        expect(datePicker.surfaceTintColor, Colors.transparent);
        expect(datePicker.backgroundColor, colors.surface);
        expect(datePicker.dividerColor, colors.border);
        expect(datePicker.headerBackgroundColor, colors.surface);
        expect(datePicker.headerForegroundColor, colors.inkPrimary);
        expect(
          datePicker.shape,
          RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: AppRadius.hairlineSide(colors.border),
          ),
        );
        expect(
          datePicker.dayStyle?.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
        expect(
          datePicker.yearStyle?.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
        expect(
          datePicker.headerHeadlineStyle?.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );

        // Navigation indicators: Swiss rectangular AppRadius.smAll.
        final expectedIndicatorShape = RoundedRectangleBorder(
          borderRadius: AppRadius.smAll,
        );
        expect(theme.navigationBarTheme.indicatorShape, expectedIndicatorShape);
        expect(
          theme.navigationRailTheme.indicatorShape,
          expectedIndicatorShape,
        );
      });

      test('satisfies WCAG AA contrast (>= 4.5:1) in $label mode', () {
        final pairs = <(String, Color, Color)>[
          ('ListTile title on surface', colors.inkPrimary, colors.surface),
          ('ListTile subtitle on surface', colors.inkSecondary, colors.surface),
          ('Select item selected', colors.accent, colors.accentSubtle),
          ('SegmentedButton selected', colors.accent, colors.accentSubtle),
          ('SegmentedButton unselected', colors.inkSecondary, colors.surface),
          ('Tooltip text on fill', colors.surface, colors.inkPrimary),
          ('DatePicker selected day', colors.onAccent, colors.accent),
          ('DatePicker today on surface', colors.accent, colors.surface),
          ('DatePicker header on surface', colors.inkPrimary, colors.surface),
          ('Selected text highlight', colors.inkPrimary, colors.accentSubtle),
        ];

        for (final (name, fg, bg) in pairs) {
          final ratio = _contrastRatio(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason:
                '$name contrast in $label mode was '
                '${ratio.toStringAsFixed(2)}:1',
          );
        }

        // WCAG 1.4.11 non-text contrast (>= 3.0:1) for control borders & focus.
        final nonTextPairs = <(String, Color, Color)>[
          ('controlBorder on surface', colors.controlBorder, colors.surface),
          (
            'controlBorder on background',
            colors.controlBorder,
            colors.background,
          ),
          (
            'controlBorder on surfaceMuted',
            colors.controlBorder,
            colors.surfaceMuted,
          ),
          ('focusRing on surface', colors.focusRing, colors.surface),
          ('focusRing on background', colors.focusRing, colors.background),
          ('borderStrong on surface', colors.borderStrong, colors.surface),
        ];

        for (final (name, fg, bg) in nonTextPairs) {
          final ratio = _contrastRatio(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(3.0),
            reason:
                '$name non-text contrast in $label mode was '
                '${ratio.toStringAsFixed(2)}:1',
          );
        }
      });
    }
  });

  group('SocoSelectField', () {
    for (final entry in <(String, ThemeMode, AppColorTokens)>[
      ('light', ThemeMode.light, AppColorTokens.light),
      ('dark', ThemeMode.dark, AppColorTokens.dark),
    ]) {
      final (label, themeMode, colors) = entry;

      testWidgets(
        'opens flat popover, validates in Form, supports selection & keyboard '
        'in $label mode',
        (tester) async {
          final formKey = GlobalKey<FormState>();
          String? selected;

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: themeMode,
              home: StatefulBuilder(
                builder: (context, setState) {
                  return Scaffold(
                    body: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Form(
                        key: formKey,
                        child: SocoSelectField<String?>(
                          value: selected,
                          labelText: 'Bean',
                          items: const [
                            SocoSelectItem<String?>(
                              value: null,
                              label: 'No bean linked',
                            ),
                            SocoSelectItem<String?>(
                              value: 'b1',
                              label: 'The Barn · Worka Sakaro',
                            ),
                            SocoSelectItem<String?>(
                              value: 'b2',
                              label: 'Five Elephant · Kenya AA',
                            ),
                          ],
                          validator: (v) =>
                              v == null ? 'Select a coffee bean.' : null,
                          onChanged: (val) => setState(() => selected = val),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Form validation reports error when value is null.
          expect(formKey.currentState!.validate(), isFalse);
          await tester.pumpAndSettle();
          expect(find.text('Select a coffee bean.'), findsOneWidget);

          // Open flat popover menu via tap.
          await tester.tap(find.byType(SocoSelectField<String?>));
          await tester.pumpAndSettle();

          final itemFinder = find.widgetWithText(
            MenuItemButton,
            'The Barn · Worka Sakaro',
          );
          expect(itemFinder, findsOneWidget);
          expect(tester.getSize(itemFinder).height, greaterThanOrEqualTo(48));

          // Initially selected item ('No bean linked') shows accent check.
          final checkIcon = tester.widget<Icon>(find.byIcon(Icons.check));
          expect(checkIcon.color, colors.accent);

          // Select 'The Barn · Worka Sakaro'.
          await tester.tap(itemFinder);
          await tester.pumpAndSettle();

          expect(selected, 'b1');
          expect(find.text('The Barn · Worka Sakaro'), findsOneWidget);
          expect(formKey.currentState!.validate(), isTrue);
          await tester.pumpAndSettle();
          expect(find.text('Select a coffee bean.'), findsNothing);

          // Re-open via ArrowDown, traverse without closing, and close via Esc.
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(
            find.widgetWithText(MenuItemButton, 'Five Elephant · Kenya AA'),
            findsOneWidget,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(
            find.widgetWithText(MenuItemButton, 'Five Elephant · Kenya AA'),
            findsOneWidget,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(
            find.widgetWithText(MenuItemButton, 'Five Elephant · Kenya AA'),
            findsNothing,
          );

          // Re-open via ArrowDown and select nullable 'No bean linked'.
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          final noneOption = find.widgetWithText(
            MenuItemButton,
            'No bean linked',
          );
          expect(noneOption, findsOneWidget);

          await tester.tap(noneOption);
          await tester.pumpAndSettle();
          expect(selected, isNull);
          expect(find.text('No bean linked'), findsOneWidget);
        },
      );
    }

    testWidgets(
      'RecipeFormScreen stays synced with initialBeanId after beans load '
      'asynchronously',
      (tester) async {
        final now = DateTime.utc(2026, 12, 26, 14);
        final store = InMemorySocoStore();
        addTearDown(store.dispose);

        final beansController = StreamController<List<Bean>>();
        addTearDown(beansController.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              ...buildFakeRepositoryOverrides(store),
              beansListProvider(includeArchived: true)
                  .overrideWith((ref) => beansController.stream),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const RecipeFormScreen(initialBeanId: 'bean-async'),
            ),
          ),
        );
        await tester.pump();

        // While beans stream hasn't emitted yet, shows fallback without crash.
        expect(find.text('No bean linked'), findsOneWidget);

        // Emit beans asynchronously; SocoSelectField syncs to pre-selected.
        beansController.add([
          Bean(
            id: 'bean-async',
            roaster: 'Five Elephant',
            name: 'Biftu Gudina',
            createdAt: now,
            updatedAt: now,
          ),
        ]);
        await tester.pumpAndSettle();

        expect(find.text('Five Elephant · Biftu Gudina'), findsOneWidget);
      },
    );
  });

  group('Themed controls integration', () {
    testWidgets(
      'RecipeSettingInputsSection renders 3-way SegmentedButton for boolean '
      'and SocoSelectField for choice settings',
      (tester) async {
        final now = DateTime.utc(2026, 12, 26, 14);
        final eq = Equipment(
          id: 'eq-1',
          name: 'Lelit Mara X',
          type: EquipmentType.espressoMachine,
          createdAt: now,
          updatedAt: now,
        );
        final boolSetting = EquipmentSetting(
          id: 's-bool',
          equipmentId: eq.id,
          name: 'Pre-infusion',
          valueType: SettingValueType.boolean,
          createdAt: now,
          updatedAt: now,
        );
        final choiceSetting = EquipmentSetting(
          id: 's-choice',
          equipmentId: eq.id,
          name: 'Temp Mode',
          valueType: SettingValueType.choice,
          options: const ['Low', 'Medium', 'High'],
          createdAt: now,
          updatedAt: now,
        );
        final values = <String, String>{};

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: RecipeSettingInputsSection(
                      equipment: eq,
                      activeSettings: [boolSetting, choiceSetting],
                      valuesBySettingId: values,
                      historicalSettings: const [],
                      onValueChanged: (id, val) {
                        setState(() {
                          if (val == null || val.isEmpty) {
                            values.remove(id);
                          } else {
                            values[id] = val;
                          }
                        });
                      },
                      onClearHistorical: (_) {},
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final segButton = tester.widget<SegmentedButton<String?>>(
          find.byType(SegmentedButton<String?>),
        );
        expect(segButton.showSelectedIcon, isFalse);

        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();
        expect(values['s-bool'], 'true');
        expect(find.byIcon(Icons.check), findsNothing);

        await tester.tap(find.byType(SocoSelectField<String?>));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(MenuItemButton, 'High'));
        await tester.pumpAndSettle();
        expect(values['s-choice'], 'High');
      },
    );

    testWidgets(
      'SettingsScreen SegmentedButton hides checkmark, BeanFormScreen opens '
      'themed DatePicker, and AsyncValueWidget renders progress indicator',
      (tester) async {
        final store = InMemorySocoStore();
        addTearDown(store.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: buildFakeRepositoryOverrides(store),
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const AppearanceSettingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final themeModeButton = tester.widget<SegmentedButton<ThemeMode>>(
          find.byType(SegmentedButton<ThemeMode>),
        );
        expect(themeModeButton.showSelectedIcon, isFalse);
        expect(find.byIcon(Icons.check), findsNothing);

        // Open themed DatePicker from BeanFormScreen.
        await tester.pumpWidget(
          ProviderScope(
            overrides: buildFakeRepositoryOverrides(store),
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: const BeanFormScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Select roast date (optional)'));
        await tester.pumpAndSettle();
        expect(find.byType(DatePickerDialog), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.text('Cancel'),
          ),
        );
        await tester.pumpAndSettle();

        // AsyncValueWidget loading renders CircularProgressIndicator + label.
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: AsyncValueWidget<int>(
                value: const AsyncLoading<int>(),
                loadingLabel: 'Loading recipes...',
                data: (_) => const SizedBox.shrink(),
              ),
            ),
          ),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Loading recipes...'), findsOneWidget);

        // Under reduced motion, replaces spinning indicator with static icon.
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: AsyncValueWidget<int>(
                  value: const AsyncLoading<int>(),
                  loadingLabel: 'Loading recipes...',
                  data: (_) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
        expect(find.text('Loading recipes...'), findsOneWidget);
      },
    );
  });
}

double _contrastRatio(Color foreground, Color background) {
  final l1 = _relativeLuminance(foreground);
  final l2 = _relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

double _relativeLuminance(Color color) {
  double linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * linearize(color.r) +
      0.7152 * linearize(color.g) +
      0.0722 * linearize(color.b);
}
