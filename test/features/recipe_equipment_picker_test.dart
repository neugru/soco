import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';
import 'package:soco/src/features/recipes/presentation/widgets/recipe_equipment_picker.dart';

void main() {
  final now = DateTime.utc(2026, 12, 26);

  Equipment makeEq(String id, String name, EquipmentType type) =>
      Equipment(id: id, name: name, type: type, createdAt: now, updatedAt: now);

  final espresso = makeEq('e1', 'Lelit Mara X', EquipmentType.espressoMachine);
  final brewer = makeEq('b1', 'Hario V60', EquipmentType.brewer);
  final grinder1 = makeEq('g1', 'Niche Zero', EquipmentType.grinder);
  final grinder2 = makeEq('g2', 'DF64 Gen 2', EquipmentType.grinder);
  final allInOne = makeEq('a1', 'Barista Express', EquipmentType.allInOne);

  final catalog = [
    for (final eq in [espresso, brewer, grinder1, grinder2, allInOne])
      EquipmentWithSettings(equipment: eq, settings: const []),
  ];

  testWidgets(
    'enforces hard compatibility blocking and displays clear block reasons',
    (tester) async {
      final selected = <Equipment>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) {
                  return RecipeEquipmentPicker(
                    availableEquipment: catalog,
                    selectedEquipment: selected,
                    onAttach: (entry) =>
                        setState(() => selected.add(entry.equipment)),
                    onDetach: (id) =>
                        setState(() => selected.removeWhere((e) => e.id == id)),
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Inline helper prose is omitted; focusable '?' help IconButton exists.
      expect(find.textContaining('Choose either one All-in-One'), findsNothing);
      expect(
        find.widgetWithIcon(IconButton, Icons.help_outline),
        findsOneWidget,
      );
      expect(find.byType(InputChip), findsNothing);
      expect(find.byIcon(Icons.add_circle_outline), findsNWidgets(5));

      final initialFirstRowTop = tester
          .getTopLeft(find.text('Lelit Mara X'))
          .dy;

      // Attach Espresso Machine -> blocks Brewer & All-in-One, allows Grinder.
      await tester.tap(find.text('Lelit Mara X'));
      await tester.pumpAndSettle();

      // No chip bar appears above the list, so the first row does not shift.
      expect(find.byType(InputChip), findsNothing);
      expect(
        tester.getTopLeft(find.text('Lelit Mara X')).dy,
        initialFirstRowTop,
      );

      expect(
        find.text('Unavailable: Espresso Machine already selected.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Unavailable: All-in-One cannot be combined with other equipment.',
        ),
        findsOneWidget,
      );
      // Blocked rows omit the trailing add button and stay at full alpha.
      expect(find.byType(Opacity), findsNothing);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.add_circle_outline), findsNWidgets(2));
      expect(find.byTooltip('Attach Hario V60'), findsNothing);
      expect(find.byTooltip('Attach Barista Express'), findsNothing);

      // Tapping blocked Brewer does not attach it.
      await tester.tap(find.text('Hario V60'));
      await tester.pumpAndSettle();
      expect(selected.map((e) => e.id), ['e1']);

      // Attaching Grinder 1 succeeds and blocks Grinder 2.
      await tester.tap(find.text('Niche Zero'));
      await tester.pumpAndSettle();
      expect(selected.map((e) => e.id), ['e1', 'g1']);
      expect(
        find.text('Unavailable: Grinder already selected.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
      expect(find.byIcon(Icons.add_circle_outline), findsNothing);

      // Detach both and attach All-in-One -> blocks every other equipment item.
      await tester.tap(find.byTooltip('Detach Lelit Mara X'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Detach Niche Zero'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Barista Express'));
      await tester.pumpAndSettle();

      expect(selected.map((e) => e.id), ['a1']);
      expect(
        find.text('Unavailable: All-in-One already selected.'),
        findsNWidgets(4),
      );
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.add_circle_outline), findsNothing);
    },
  );

  testWidgets('labels attached archived equipment clearly in place', (
    tester,
  ) async {
    final archivedEspresso = Equipment(
      id: 'e-arch',
      name: 'Gaggia Classic',
      type: EquipmentType.espressoMachine,
      archived: true,
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: RecipeEquipmentPicker(
            availableEquipment: [
              EquipmentWithSettings(
                equipment: archivedEspresso,
                settings: const [],
              ),
            ],
            selectedEquipment: [archivedEspresso],
            onAttach: (_) {},
            onDetach: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Gaggia Classic'), findsOneWidget);
    expect(find.text('Espresso Machine (archived) · Attached'), findsOneWidget);
    expect(find.byTooltip('Detach Gaggia Classic'), findsOneWidget);
  });
}
