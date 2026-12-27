// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:soco/src/core/domain/app_failure.dart';

part 'equipment.freezed.dart';
part 'equipment.g.dart';

/// Supported equipment categories in soco.
enum EquipmentType {
  /// Dedicated espresso machine (paired optionally with a separate grinder).
  @JsonValue('espresso_machine')
  espressoMachine('espresso_machine', 'Espresso Machine'),

  /// Standalone coffee grinder.
  @JsonValue('grinder')
  grinder('grinder', 'Grinder'),

  /// Espresso machine with an integrated grinder (mutually exclusive in
  /// recipes).
  @JsonValue('all_in_one')
  allInOne('all_in_one', 'All-in-One'),

  /// Non-espresso brewer (pour-over, V60, AeroPress, French press, Moka, etc.).
  @JsonValue('brewer')
  brewer('brewer', 'Brewer');

  new(this.storageValue, this.label);

  /// Canonical snake_case database/JSON identifier.
  final String storageValue;

  /// Human-readable display label.
  final String label;

  /// Whether this equipment acts as a standalone brew device.
  bool get isBrewDevice =>
      this == EquipmentType.espressoMachine || this == EquipmentType.brewer;

  /// Parses [value] from storage/JSON into an [EquipmentType].
  static EquipmentType fromStorageValue(String value) {
    for (final item in EquipmentType.values) {
      if (item.storageValue == value) {
        return item;
      }
    }
    throw ValidationFailure('Unknown equipment type: $value');
  }
}

/// A piece of barista equipment owned by the user.
///
/// Equipment starts with zero forced settings; users define custom settings
/// independently via `EquipmentSetting`.
@freezed
abstract class Equipment with _$Equipment {
  /// Creates an [Equipment] entity.
  const factory Equipment({
    required String id,
    required String name,
    required EquipmentType type,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? userId,
    String? notes,
    @Default(false) bool archived,
    DateTime? deletedAt,
  }) = _Equipment;

  const Equipment._();

  /// Deserializes an [Equipment] from snake_case JSON.
  factory Equipment.fromJson(Map<String, dynamic> json) =>
      _$EquipmentFromJson(json);

  /// Validates required domain invariants on this equipment item.
  AppFailure? validate() {
    if (name.trim().isEmpty) {
      return const ValidationFailure('Equipment name cannot be empty.');
    }
    return null;
  }
}
