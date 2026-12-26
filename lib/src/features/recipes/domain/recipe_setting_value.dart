// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipe_setting_value.freezed.dart';
part 'recipe_setting_value.g.dart';

/// Stores the configured value for an attached equipment item's custom setting
/// inside a specific recipe.
///
/// [settingNameSnapshot] and [unitSnapshot] preserve human-readable display
/// metadata if the referenced equipment setting is later soft-deleted.
@freezed
abstract class RecipeSettingValue with _$RecipeSettingValue {
  /// Creates a [RecipeSettingValue] entity.
  const factory RecipeSettingValue({
    required String id,
    required String recipeId,
    required String equipmentId,
    required String settingId,
    required String value,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? userId,
    String? settingNameSnapshot,
    String? unitSnapshot,
    DateTime? deletedAt,
  }) = _RecipeSettingValue;

  const RecipeSettingValue._();

  /// Deserializes a [RecipeSettingValue] from snake_case JSON.
  factory RecipeSettingValue.fromJson(Map<String, dynamic> json) =>
      _$RecipeSettingValueFromJson(json);
}
