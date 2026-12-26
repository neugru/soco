import 'package:flutter_test/flutter_test.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/domain/id_generator.dart';
import 'package:soco/src/database/app_database.dart';
import 'package:soco/src/database/daos/outbox_dao.dart';
import 'package:soco/src/features/beans/data/drift_bean_repository.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/data/drift_equipment_repository.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/data/drift_recipe_repository.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';
import 'package:soco/src/features/settings/data/drift_export_import_repository.dart';
import 'package:soco/src/features/settings/domain/export_bundle.dart';

import 'test_database_helper.dart';

void main() {
  late AppDatabase db;
  late DriftEquipmentRepository equipmentRepo;
  late DriftBeanRepository beanRepo;
  late DriftRecipeRepository recipeRepo;
  late DriftExportImportRepository exportImportRepo;
  late SequentialIdGenerator ids;

  final baseTime = DateTime.utc(2026, 12, 26, 9);

  setUp(() {
    db = openTestDatabase();
    ids = SequentialIdGenerator();
    equipmentRepo = DriftEquipmentRepository(db);
    beanRepo = DriftBeanRepository(db);
    recipeRepo = DriftRecipeRepository(db, idGenerator: ids);
    exportImportRepo = DriftExportImportRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift repositories & atomic outbox', () {
    test('supports equipment + custom settings CRUD, reordering, soft-delete, '
        'and outbox coalescing', () async {
      final eqId = ids.newId();
      final s1Id = ids.newId();
      final s2Id = ids.newId();

      final eq = Equipment(
        id: eqId,
        name: 'Niche Zero',
        type: EquipmentType.grinder,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      final s1 = EquipmentSetting(
        id: s1Id,
        equipmentId: eqId,
        name: 'Grind Setting',
        valueType: SettingValueType.number,
        unit: 'dial',
        defaultValue: '16',
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      final s2 = EquipmentSetting(
        id: s2Id,
        equipmentId: eqId,
        name: 'RDT',
        valueType: SettingValueType.boolean,
        defaultValue: 'true',
        createdAt: baseTime,
        updatedAt: baseTime,
      );

      await equipmentRepo.saveWithSettings(
        equipment: eq,
        activeSettings: [s1, s2],
      );

      final loaded = await equipmentRepo.watchWithSettings(eqId).first;
      expect(loaded, isNotNull);
      expect(loaded!.settings.map((s) => s.name).toList(), [
        'Grind Setting',
        'RDT',
      ]);

      // Reorder settings and update equipment name twice to test coalescing.
      await equipmentRepo.saveWithSettings(
        equipment: eq.copyWith(name: 'Niche Zero Matte Black'),
        activeSettings: [s2, s1],
      );
      await equipmentRepo.setArchived(eqId, archived: true);

      final activeList = await equipmentRepo.watchAll().first;
      expect(activeList, isEmpty);
      final withArchived = await equipmentRepo
          .watchAll(includeArchived: true)
          .first;
      expect(withArchived.single.name, 'Niche Zero Matte Black');

      // Verify outbox coalesced multiple edits into 1 row per entityId.
      final outbox = await db.outboxDao.getPendingEntries();
      final eqEntries = outbox
          .where((o) => o.entityType == SyncEntityType.equipment)
          .toList();
      expect(eqEntries, hasLength(1));
      expect(eqEntries.single.entityId, eqId);
      expect(eqEntries.single.payloadJson, contains('"archived":true'));

      // Soft delete hides equipment while keeping tombstone row in SQLite.
      await equipmentRepo.softDelete(eqId);
      expect(
        await equipmentRepo.watchAll(includeArchived: true).first,
        isEmpty,
      );
      final rawRows = await db.select(db.equipmentTable).get();
      expect(rawRows.single.deletedAt, isNotNull);
    });

    test('preserves historical soft-deleted equipment setting in recipe detail '
        'and enforces compatibility blocking', () async {
      final machine = Equipment(
        id: ids.newId(),
        name: 'Profitec GO',
        type: EquipmentType.espressoMachine,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      final tempSetting = EquipmentSetting(
        id: ids.newId(),
        equipmentId: machine.id,
        name: 'PID Temp',
        valueType: SettingValueType.number,
        unit: '°C',
        defaultValue: '93',
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      final allInOne = Equipment(
        id: ids.newId(),
        name: 'Barista Express',
        type: EquipmentType.allInOne,
        createdAt: baseTime,
        updatedAt: baseTime,
      );

      await equipmentRepo.saveWithSettings(
        equipment: machine,
        activeSettings: [tempSetting],
      );
      await equipmentRepo.saveWithSettings(
        equipment: allInOne,
        activeSettings: const [],
      );

      final bean = Bean(
        id: ids.newId(),
        roaster: 'La Cabra',
        name: 'Elida Geisha',
        weightG: 250,
        createdAt: baseTime,
        updatedAt: baseTime,
      );
      await beanRepo.save(bean);

      final recipe = Recipe(
        id: ids.newId(),
        beanId: bean.id,
        title: 'Light Roast Espresso',
        doseG: 18,
        yieldG: 45,
        targetTimeS: 27,
        createdAt: baseTime,
        updatedAt: baseTime,
      );

      // Incompatible combination must fail before writing.
      await expectLater(
        recipeRepo.saveDetail(
          recipe: recipe,
          selectedEquipment: [machine, allInOne],
          settingValues: const [],
          extraFields: const [],
        ),
        throwsA(isA<IncompatibilityFailure>()),
      );

      // Save valid recipe with setting value and extra field.
      await recipeRepo.saveDetail(
        recipe: recipe,
        selectedEquipment: [machine],
        settingValues: [
          RecipeSettingValue(
            id: ids.newId(),
            recipeId: recipe.id,
            equipmentId: machine.id,
            settingId: tempSetting.id,
            value: '94',
            createdAt: baseTime,
            updatedAt: baseTime,
          ),
        ],
        extraFields: [
          RecipeExtraField(
            id: ids.newId(),
            recipeId: recipe.id,
            label: 'Paper filter',
            value: 'Bottom',
            createdAt: baseTime,
            updatedAt: baseTime,
          ),
        ],
      );

      // Remove tempSetting from machine (soft-deletes setting).
      await equipmentRepo.saveWithSettings(
        equipment: machine,
        activeSettings: const [],
      );

      // Recipe detail still renders historical setting with isSettingDeleted.
      final detail = await recipeRepo.watchDetailById(recipe.id).first;
      expect(detail, isNotNull);
      expect(detail!.bean?.name, 'Elida Geisha');
      expect(detail.extraFields.single.label, 'Paper filter');
      final configured = detail.equipmentDetails.single.configuredSettings;
      expect(configured, hasLength(1));
      expect(configured.single.isSettingDeleted, isTrue);
      expect(configured.single.displayName, 'PID Temp');
      expect(configured.single.formattedValue, '94 °C');

      // Round-trip export -> wipe -> import preserves soft-deleted setting FK.
      final exportedJson = await exportImportRepo.exportJsonString();
      await exportImportRepo.clearAllLocalData();
      expect(await recipeRepo.watchAll().first, isEmpty);

      final summary = await exportImportRepo.importJsonString(
        exportedJson,
        strategy: ImportStrategy.merge,
      );
      expect(summary.recipesCount, 1);
      expect(summary.beansCount, 1);
      expect(summary.equipmentCount, 2);

      final restored = await recipeRepo.watchDetailById(recipe.id).first;
      expect(restored, isNotNull);
      expect(
        restored!
            .equipmentDetails
            .single
            .configuredSettings
            .single
            .isSettingDeleted,
        isTrue,
      );
      expect(
        restored
            .equipmentDetails
            .single
            .configuredSettings
            .single
            .formattedValue,
        '94 °C',
      );

      // Malformed JSON is rejected without touching existing DB data.
      await expectLater(
        exportImportRepo.importJsonString(
          '{"schema_version": 1, "equipment": "not-a-list"}',
          strategy: ImportStrategy.replace,
        ),
        throwsA(isA<ImportFormatFailure>()),
      );
      expect(await recipeRepo.watchAll().first, hasLength(1));
    });

    test('reactive watch streams emit updates on bean mutations', () async {
      final beanId = ids.newId();
      final stream = beanRepo.watchAll();
      final emitted = <List<Bean>>[];
      final sub = stream.listen(emitted.add);

      await Future<void>.delayed(const Duration(milliseconds: 30));
      await beanRepo.save(
        Bean(
          id: beanId,
          roaster: 'Five Elephant',
          name: 'Kenya AA',
          createdAt: baseTime,
          updatedAt: baseTime,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await beanRepo.softDelete(beanId);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await sub.cancel();

      expect(emitted.length, greaterThanOrEqualTo(3));
      expect(emitted.first, isEmpty);
      expect(emitted.any((list) => list.length == 1), isTrue);
      expect(emitted.last, isEmpty);
    });
  });
}
