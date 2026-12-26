// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipe_extra_field.freezed.dart';
part 'recipe_extra_field.g.dart';

/// Lightweight freeform `label` + `value` row attached directly to a recipe
/// for non-machine details (e.g. WDT, paper filter, bloom, milk).
@freezed
abstract class RecipeExtraField with _$RecipeExtraField {
  /// Creates a [RecipeExtraField] entity.
  const factory RecipeExtraField({
    required String id,
    required String recipeId,
    required String label,
    required String value,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? userId,
    @Default(0) int sortOrder,
    DateTime? deletedAt,
  }) = _RecipeExtraField;

  const RecipeExtraField._();

  /// Deserializes a [RecipeExtraField] from snake_case JSON.
  factory RecipeExtraField.fromJson(Map<String, dynamic> json) =>
      _$RecipeExtraFieldFromJson(json);
}
