// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_compatibility.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';

part 'export_bundle.freezed.dart';
part 'export_bundle.g.dart';

/// Current supported JSON export/import schema version.
const int kCurrentExportSchemaVersion = 1;

/// Conflict handling strategy when importing an [ExportBundle].
enum ImportStrategy {
  /// Upsert imported records while retaining existing non-conflicting records.
  merge,

  /// Soft-delete existing active records not in the bundle, then upsert all
  /// imported records.
  replace,
}

/// Summary of records processed during a JSON import.
@immutable
class ImportSummary {
  /// Creates an [ImportSummary].
  const new({
    required this.equipmentCount,
    required this.equipmentSettingsCount,
    required this.beansCount,
    required this.recipesCount,
    required this.recipeExtraFieldsCount,
  });

  /// Number of active equipment items imported.
  final int equipmentCount;

  /// Number of active custom equipment settings imported.
  final int equipmentSettingsCount;

  /// Number of active beans imported.
  final int beansCount;

  /// Number of active recipes imported.
  final int recipesCount;

  /// Number of active recipe extra fields imported.
  final int recipeExtraFieldsCount;
}

/// Schema-versioned portable JSON bundle spanning all 7 synced entities.
@freezed
abstract class ExportBundle with _$ExportBundle {
  /// Creates an [ExportBundle].
  const factory ExportBundle({
    required int schemaVersion,
    required DateTime exportedAt,
    @Default(<Equipment>[]) List<Equipment> equipment,
    @Default(<EquipmentSetting>[]) List<EquipmentSetting> equipmentSettings,
    @Default(<Bean>[]) List<Bean> beans,
    @Default(<Recipe>[]) List<Recipe> recipes,
    @Default(<RecipeEquipment>[]) List<RecipeEquipment> recipeEquipment,
    @Default(<RecipeSettingValue>[])
    List<RecipeSettingValue> recipeSettingValues,
    @Default(<RecipeExtraField>[]) List<RecipeExtraField> recipeExtraFields,
  }) = _ExportBundle;

  const ExportBundle._();

  /// Deserializes an [ExportBundle] from JSON.
  factory ExportBundle.fromJson(Map<String, dynamic> json) =>
      _$ExportBundleFromJson(json);

  /// Computes counts of active (non-deleted) entities for user confirmation UI.
  ImportSummary toSummary() {
    return ImportSummary(
      equipmentCount: equipment.where((e) => e.deletedAt == null).length,
      equipmentSettingsCount: equipmentSettings
          .where((s) => s.deletedAt == null)
          .length,
      beansCount: beans.where((b) => b.deletedAt == null).length,
      recipesCount: recipes.where((r) => r.deletedAt == null).length,
      recipeExtraFieldsCount: recipeExtraFields
          .where((f) => f.deletedAt == null)
          .length,
    );
  }
}

/// Validates and parses raw JSON text into an [ExportBundle] before any
/// database mutation is attempted.
abstract final class ExportBundleValidator {
  /// Decodes and validates [rawJson], throwing [ImportFormatFailure] on any
  /// malformed syntax, unsupported schema version, or domain invariant error.
  static ExportBundle validateAndParse(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (error) {
      throw ImportFormatFailure('Invalid JSON syntax: ${error.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ImportFormatFailure('Export file must be a JSON object.');
    }

    final rawVersion = decoded['schema_version'];
    if (rawVersion is! int) {
      throw const ImportFormatFailure(
        'Missing or invalid integer field "schema_version".',
      );
    }
    if (rawVersion != kCurrentExportSchemaVersion) {
      throw ImportFormatFailure(
        'Unsupported schema version $rawVersion '
        '(expected $kCurrentExportSchemaVersion).',
      );
    }

    final ExportBundle bundle;
    try {
      bundle = ExportBundle.fromJson(decoded);
    } on Object catch (error) {
      throw ImportFormatFailure(
        'Export data does not match the Soco schema: $error',
      );
    }

    _validateEntities(bundle);
    return bundle;
  }

  static void _validateEntities(ExportBundle bundle) {
    final equipmentById = <String, Equipment>{};
    for (final item in bundle.equipment) {
      if (item.id.trim().isEmpty) {
        throw const ImportFormatFailure('Equipment item has an empty id.');
      }
      final failure = item.validate();
      if (failure != null) {
        throw ImportFormatFailure(failure.message);
      }
      equipmentById[item.id] = item;
    }

    final settingIds = <String>{};
    for (final setting in bundle.equipmentSettings) {
      if (setting.id.trim().isEmpty) {
        throw const ImportFormatFailure('Equipment setting has an empty id.');
      }
      if (!equipmentById.containsKey(setting.equipmentId)) {
        throw ImportFormatFailure(
          'Setting "${setting.name}" references unknown equipment '
          '${setting.equipmentId}.',
        );
      }
      final failure = setting.validateDefinition();
      if (failure != null) {
        throw ImportFormatFailure(failure.message);
      }
      settingIds.add(setting.id);
    }

    for (final bean in bundle.beans) {
      if (bean.id.trim().isEmpty) {
        throw const ImportFormatFailure('Bean has an empty id.');
      }
      final failure = bean.validate();
      if (failure != null) {
        throw ImportFormatFailure(failure.message);
      }
    }

    final recipeIds = <String>{};
    for (final recipe in bundle.recipes) {
      if (recipe.id.trim().isEmpty) {
        throw const ImportFormatFailure('Recipe has an empty id.');
      }
      final failure = recipe.validate();
      if (failure != null) {
        throw ImportFormatFailure(failure.message);
      }
      recipeIds.add(recipe.id);
    }

    final linksByRecipe = <String, List<Equipment>>{};
    for (final link in bundle.recipeEquipment) {
      if (!recipeIds.contains(link.recipeId)) {
        throw ImportFormatFailure(
          'Recipe equipment link references unknown recipe ${link.recipeId}.',
        );
      }
      final eq = equipmentById[link.equipmentId];
      if (eq == null) {
        throw ImportFormatFailure(
          'Recipe equipment link references unknown equipment '
          '${link.equipmentId}.',
        );
      }
      if (link.deletedAt == null) {
        linksByRecipe.putIfAbsent(link.recipeId, () => []).add(eq);
      }
    }

    for (final entry in linksByRecipe.entries) {
      final compatError = EquipmentCompatibility.validateSelection(entry.value);
      if (compatError != null) {
        throw ImportFormatFailure(
          'Recipe ${entry.key} has incompatible equipment: '
          '${compatError.message}',
        );
      }
    }

    for (final value in bundle.recipeSettingValues) {
      if (!recipeIds.contains(value.recipeId)) {
        throw ImportFormatFailure(
          'Recipe setting value references unknown recipe ${value.recipeId}.',
        );
      }
      if (!equipmentById.containsKey(value.equipmentId)) {
        throw ImportFormatFailure(
          'Recipe setting value references unknown equipment '
          '${value.equipmentId}.',
        );
      }
      if (!settingIds.contains(value.settingId)) {
        throw ImportFormatFailure(
          'Recipe setting value references unknown setting '
          '${value.settingId}.',
        );
      }
    }

    for (final extra in bundle.recipeExtraFields) {
      if (!recipeIds.contains(extra.recipeId)) {
        throw ImportFormatFailure(
          'Recipe extra field references unknown recipe ${extra.recipeId}.',
        );
      }
    }
  }
}
