// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:soco/src/core/domain/app_failure.dart';

part 'recipe.freezed.dart';
part 'recipe.g.dart';

/// A dialed-in coffee recipe linking optional beans, attached equipment,
/// equipment custom setting values, and lightweight freeform extra fields.
///
/// [doseG], [yieldG], and [targetTimeS] live permanently on every recipe as
/// nullable core fields and cannot be removed by users.
@freezed
abstract class Recipe with _$Recipe {
  /// Creates a [Recipe] entity.
  const factory Recipe({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? userId,
    String? beanId,
    double? doseG,
    double? yieldG,
    int? targetTimeS,
    @Default(false) bool favorite,
    String? notes,
    DateTime? deletedAt,
  }) = _Recipe;

  const Recipe._();

  /// Deserializes a [Recipe] from snake_case JSON.
  factory Recipe.fromJson(Map<String, dynamic> json) => _$RecipeFromJson(json);

  /// Validates core invariants on this recipe.
  AppFailure? validate() {
    if (title.trim().isEmpty) {
      return const ValidationFailure('Recipe title cannot be empty.');
    }
    if (doseG != null && (!doseG!.isFinite || doseG! <= 0)) {
      return const ValidationFailure('Dose must be greater than zero.');
    }
    if (yieldG != null && (!yieldG!.isFinite || yieldG! <= 0)) {
      return const ValidationFailure('Yield must be greater than zero.');
    }
    if (targetTimeS != null && targetTimeS! <= 0) {
      return const ValidationFailure('Target time must be greater than zero.');
    }
    return null;
  }
}
