// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:soco/src/core/domain/app_failure.dart';

part 'equipment_setting.freezed.dart';
part 'equipment_setting.g.dart';

/// Value type controlling input rendering and validation for a custom setting.
enum SettingValueType {
  /// Floating-point decimal number (e.g. `93.5`, `9.0`).
  @JsonValue('number')
  number('number', 'Number'),

  /// Whole integer number (e.g. `24`, `1200`).
  @JsonValue('integer')
  integer('integer', 'Integer'),

  /// Freeform text (e.g. `Fine-medium`, `2 notches past 4`).
  @JsonValue('text')
  text('text', 'Text'),

  /// Single selection from a user-defined list of options.
  @JsonValue('choice')
  choice('choice', 'Choice'),

  /// Boolean toggle stored canonically as `'true'` or `'false'`.
  @JsonValue('boolean')
  boolean('boolean', 'Boolean');

  new(this.storageValue, this.label);

  /// Canonical snake_case database/JSON identifier.
  final String storageValue;

  /// Human-readable display label.
  final String label;

  /// Parses [value] from storage/JSON into a [SettingValueType].
  static SettingValueType fromStorageValue(String value) {
    for (final item in SettingValueType.values) {
      if (item.storageValue == value) {
        return item;
      }
    }
    throw ValidationFailure('Unknown setting value type: $value');
  }
}

/// A user-defined custom knob/setting belonging to a specific equipment item.
@freezed
abstract class EquipmentSetting with _$EquipmentSetting {
  /// Creates an [EquipmentSetting] definition.
  const factory EquipmentSetting({
    required String id,
    required String equipmentId,
    required String name,
    required SettingValueType valueType,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? userId,
    String? unit,
    @Default(<String>[]) List<String> options,
    String? defaultValue,
    @Default(0) int sortOrder,
    DateTime? deletedAt,
  }) = _EquipmentSetting;

  const EquipmentSetting._();

  /// Deserializes an [EquipmentSetting] from snake_case JSON.
  factory EquipmentSetting.fromJson(Map<String, dynamic> json) =>
      _$EquipmentSettingFromJson(json);

  /// Returns an error message if [rawValue] is invalid for this setting's
  /// [valueType], or `null` when valid (empty/null values are permitted).
  String? validateValueError(
    String? rawValue, {
    bool allowUnlistedChoice = false,
  }) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return null;
    }
    final trimmed = rawValue.trim();
    return switch (valueType) {
      SettingValueType.number =>
        double.tryParse(trimmed) == null ? 'Enter a valid number.' : null,
      SettingValueType.integer =>
        int.tryParse(trimmed) == null ? 'Enter a whole number.' : null,
      SettingValueType.text => null,
      SettingValueType.choice =>
        allowUnlistedChoice || options.isEmpty || options.contains(trimmed)
            ? null
            : 'Select one of the configured options.',
      SettingValueType.boolean =>
        trimmed == 'true' || trimmed == 'false'
            ? null
            : 'Boolean setting must be true or false.',
    };
  }

  /// Convenience boolean check wrapping [validateValueError].
  bool isValidValue(String? rawValue, {bool allowUnlistedChoice = false}) =>
      validateValueError(rawValue, allowUnlistedChoice: allowUnlistedChoice) ==
      null;

  /// Validates the setting definition itself before persistence.
  AppFailure? validateDefinition() {
    if (name.trim().isEmpty) {
      return const ValidationFailure('Setting name cannot be empty.');
    }
    if (valueType == SettingValueType.choice) {
      final nonEmpty = options.where((o) => o.trim().isNotEmpty).toList();
      if (nonEmpty.isEmpty) {
        return const ValidationFailure(
          'Choice settings require at least one option.',
        );
      }
    }
    final defaultError = validateValueError(defaultValue);
    if (defaultError != null) {
      return ValidationFailure(
        'Invalid default value for $name: $defaultError',
      );
    }
    return null;
  }
}
