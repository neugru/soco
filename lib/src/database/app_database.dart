// Drift codegen expects explicit constructor name on AppDatabase.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:drift/drift.dart';
import 'package:soco/src/database/connection/connection.dart';
import 'package:soco/src/database/daos/outbox_dao.dart';
import 'package:soco/src/database/tables/beans_table.dart';
import 'package:soco/src/database/tables/equipment_settings_table.dart';
import 'package:soco/src/database/tables/equipment_table.dart';
import 'package:soco/src/database/tables/recipe_equipment_table.dart';
import 'package:soco/src/database/tables/recipe_extra_fields_table.dart';
import 'package:soco/src/database/tables/recipe_setting_values_table.dart';
import 'package:soco/src/database/tables/recipes_table.dart';
import 'package:soco/src/database/tables/sync_outbox_table.dart';
import 'package:soco/src/database/tables/sync_state_table.dart';

part 'app_database.g.dart';

/// Local-first SQLite database for mobile and desktop platforms.
@DriftDatabase(
  tables: [
    EquipmentTable,
    EquipmentSettingsTable,
    BeansTable,
    RecipesTable,
    RecipeEquipmentTable,
    RecipeSettingValuesTable,
    RecipeExtraFieldsTable,
    SyncOutboxTable,
    SyncStateTable,
  ],
  daos: [OutboxDao],
)
class AppDatabase extends _$AppDatabase {
  /// Creates an [AppDatabase] backed by [executor] (or the platform native
  /// SQLite connection when omitted).
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Additive, non-destructive schema upgrades are added here as
      // schemaVersion increments. Never drop user tables on upgrade.
    },
  );

  /// Emits an initial [load] snapshot and reloads whenever any of [tables]
  /// emits a Drift table update notification.
  Stream<T> watchTables<T>(
    Iterable<TableInfo<Table, dynamic>> tables,
    Future<T> Function() load,
  ) async* {
    yield await load();
    await for (final _ in tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await load();
    }
  }
}
