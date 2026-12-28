import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';
import 'package:soco/src/features/settings/domain/export_bundle.dart';

void main() {
  final created = DateTime.utc(2026, 12, 20, 8, 30);
  final updated = DateTime.utc(2026, 12, 26, 10, 15, 42, 123);

  group('JSON round-trip serialization', () {
    test(
      'round-trips all 7 synced entities and ExportBundle in snake_case',
      () {
        final equipment = Equipment(
          id: 'eq-1',
          name: 'Lelit Mara X',
          type: EquipmentType.espressoMachine,
          notes: 'E61 heat exchanger',
          createdAt: created,
          updatedAt: updated,
        );
        final setting = EquipmentSetting(
          id: 'set-1',
          equipmentId: 'eq-1',
          name: 'Temp Mode',
          valueType: SettingValueType.choice,
          unit: '°C',
          options: ['0', '1', '2'],
          defaultValue: '1',
          createdAt: created,
          updatedAt: updated,
        );
        final bean = Bean(
          id: 'bean-1',
          roaster: 'The Barn',
          name: 'Worka Sakaro',
          origin: 'Ethiopia',
          process: 'Washed',
          roastLevel: 'Light',
          roastDate: DateTime.utc(2026, 12, 10),
          weightG: 250,
          notes: 'Bergamot and jasmine',
          createdAt: created,
          updatedAt: updated,
        );
        final recipe = Recipe(
          id: 'rec-1',
          beanId: 'bean-1',
          title: 'Morning Espresso',
          doseG: 18.5,
          yieldG: 40,
          targetTimeS: 29,
          favorite: true,
          notes: 'Sweet finish',
          createdAt: created,
          updatedAt: updated,
        );
        final link = RecipeEquipment(
          id: 'link-1',
          recipeId: 'rec-1',
          equipmentId: 'eq-1',
          createdAt: created,
          updatedAt: updated,
        );
        final val = RecipeSettingValue(
          id: 'val-1',
          recipeId: 'rec-1',
          equipmentId: 'eq-1',
          settingId: 'set-1',
          value: '1',
          settingNameSnapshot: 'Temp Mode',
          unitSnapshot: '°C',
          createdAt: created,
          updatedAt: updated,
        );
        final extra = RecipeExtraField(
          id: 'ext-1',
          recipeId: 'rec-1',
          label: 'WDT',
          value: 'Yes',
          createdAt: created,
          updatedAt: updated,
        );

        final bundle = ExportBundle(
          schemaVersion: kCurrentExportSchemaVersion,
          exportedAt: updated,
          equipment: [equipment],
          equipmentSettings: [setting],
          beans: [bean],
          recipes: [recipe],
          recipeEquipment: [link],
          recipeSettingValues: [val],
          recipeExtraFields: [extra],
        );

        final raw = jsonEncode(bundle.toJson());
        final decodedMap = jsonDecode(raw) as Map<String, dynamic>;

        // Verify snake_case wire format matching Postgres schema.
        expect(decodedMap['schema_version'], kCurrentExportSchemaVersion);
        expect(
          (decodedMap['equipment'] as List<dynamic>).first,
          containsPair('type', 'espresso_machine'),
        );
        expect(
          (decodedMap['recipes'] as List<dynamic>).first,
          containsPair('dose_g', 18.5),
        );

        // Inject an unknown forward-compatible field and ensure parse succeeds.
        decodedMap['future_metadata'] = {'v': 2};
        final parsed = ExportBundleValidator.validateAndParse(
          jsonEncode(decodedMap),
        );
        expect(parsed, equals(bundle));
        expect(parsed.toSummary().recipesCount, 1);
        expect(parsed.toSummary().equipmentCount, 1);
        expect(parsed.toSummary().beansCount, 1);
      },
    );

    test(
      'rejects invalid JSON, bad schema version, and incompatible equipment',
      () {
        expect(
          () => ExportBundleValidator.validateAndParse('{bad json'),
          throwsA(isA<ImportFormatFailure>()),
        );

        expect(
          () => ExportBundleValidator.validateAndParse(
            jsonEncode({
              'schema_version': 99,
              'exported_at': updated.toIso8601String(),
            }),
          ),
          throwsA(isA<ImportFormatFailure>()),
        );

        final incompatibleBundle = ExportBundle(
          schemaVersion: 1,
          exportedAt: updated,
          equipment: [
            Equipment(
              id: 'eq-aio',
              name: 'Breville Barista Express',
              type: EquipmentType.allInOne,
              createdAt: created,
              updatedAt: updated,
            ),
            Equipment(
              id: 'eq-g',
              name: 'Niche Zero',
              type: EquipmentType.grinder,
              createdAt: created,
              updatedAt: updated,
            ),
          ],
          recipes: [
            Recipe(
              id: 'rec-bad',
              title: 'Invalid combo',
              createdAt: created,
              updatedAt: updated,
            ),
          ],
          recipeEquipment: [
            RecipeEquipment(
              id: 'l-1',
              recipeId: 'rec-bad',
              equipmentId: 'eq-aio',
              createdAt: created,
              updatedAt: updated,
            ),
            RecipeEquipment(
              id: 'l-2',
              recipeId: 'rec-bad',
              equipmentId: 'eq-g',
              createdAt: created,
              updatedAt: updated,
            ),
          ],
        );

        expect(
          () => ExportBundleValidator.validateAndParse(
            jsonEncode(incompatibleBundle.toJson()),
          ),
          throwsA(isA<ImportFormatFailure>()),
        );
      },
    );
  });
}
