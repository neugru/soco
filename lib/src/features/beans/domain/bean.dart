// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:soco/src/core/domain/app_failure.dart';

part 'bean.freezed.dart';
part 'bean.g.dart';

/// A reusable coffee bean entity that can be linked by multiple recipes.
@freezed
abstract class Bean with _$Bean {
  /// Creates a [Bean] entity.
  const factory Bean({
    required String id,
    required String roaster,
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? userId,
    String? origin,
    String? process,
    String? roastLevel,
    DateTime? roastDate,
    double? weightG,
    String? notes,
    @Default(false) bool archived,
    DateTime? deletedAt,
  }) = _Bean;

  const Bean._();

  /// Deserializes a [Bean] from snake_case JSON.
  factory Bean.fromJson(Map<String, dynamic> json) => _$BeanFromJson(json);

  /// Display title combining roaster and bean name.
  String get displayLabel => '$roaster — $name';

  /// Validates required domain invariants on this bean.
  AppFailure? validate() {
    if (roaster.trim().isEmpty) {
      return const ValidationFailure('Roaster cannot be empty.');
    }
    if (name.trim().isEmpty) {
      return const ValidationFailure('Bean name cannot be empty.');
    }
    if (weightG != null && (!weightG!.isFinite || weightG! <= 0)) {
      return const ValidationFailure('Bag weight must be greater than zero.');
    }
    return null;
  }
}
