// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipe_equipment.freezed.dart';
part 'recipe_equipment.g.dart';

/// Join entity attaching a piece of equipment to a recipe.
@freezed
abstract class RecipeEquipment with _$RecipeEquipment {
  /// Creates a [RecipeEquipment] link.
  const factory RecipeEquipment({
    required String id,
    required String recipeId,
    required String equipmentId,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? userId,
    @Default(0) int sortOrder,
    DateTime? deletedAt,
  }) = _RecipeEquipment;

  const RecipeEquipment._();

  /// Deserializes a [RecipeEquipment] from snake_case JSON.
  factory RecipeEquipment.fromJson(Map<String, dynamic> json) =>
      _$RecipeEquipmentFromJson(json);
}
