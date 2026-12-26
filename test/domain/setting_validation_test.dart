import 'package:flutter_test/flutter_test.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';

void main() {
  final now = DateTime.utc(2026, 12, 26);

  EquipmentSetting buildSetting(
    SettingValueType type, {
    List<String> options = const [],
    String? defaultValue,
    String name = 'Test Setting',
  }) {
    return EquipmentSetting(
      id: 'setting-1',
      equipmentId: 'eq-1',
      name: name,
      valueType: type,
      options: options,
      defaultValue: defaultValue,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('EquipmentSetting validation', () {
    test('validates number values', () {
      final s = buildSetting(SettingValueType.number);
      expect(s.isValidValue(null), isTrue);
      expect(s.isValidValue(''), isTrue);
      expect(s.isValidValue('93.5'), isTrue);
      expect(s.isValidValue('9'), isTrue);
      expect(s.isValidValue('abc'), isFalse);
    });

    test('validates integer values', () {
      final s = buildSetting(SettingValueType.integer);
      expect(s.isValidValue('24'), isTrue);
      expect(s.isValidValue('24.5'), isFalse);
      expect(s.isValidValue('clicks'), isFalse);
    });

    test('validates text values', () {
      final s = buildSetting(SettingValueType.text);
      expect(s.isValidValue('2 notches past 4'), isTrue);
      expect(s.isValidValue(''), isTrue);
    });

    test('validates choice values and choice definition options', () {
      final invalidDef = buildSetting(SettingValueType.choice);
      expect(invalidDef.validateDefinition(), isA<ValidationFailure>());

      final valid = buildSetting(
        SettingValueType.choice,
        options: ['Low', 'Medium', 'High'],
        defaultValue: 'Medium',
      );
      expect(valid.validateDefinition(), isNull);
      expect(valid.isValidValue('Low'), isTrue);
      expect(valid.isValidValue('Turbo'), isFalse);
      expect(valid.isValidValue('Turbo', allowUnlistedChoice: true), isTrue);
    });

    test('validates boolean values', () {
      final s = buildSetting(SettingValueType.boolean, defaultValue: 'true');
      expect(s.validateDefinition(), isNull);
      expect(s.isValidValue('true'), isTrue);
      expect(s.isValidValue('false'), isTrue);
      expect(s.isValidValue('yes'), isFalse);
    });

    test('rejects empty name or invalid default value', () {
      expect(
        buildSetting(SettingValueType.number, name: '   ').validateDefinition(),
        isA<ValidationFailure>(),
      );
      expect(
        buildSetting(
          SettingValueType.integer,
          defaultValue: '3.14',
        ).validateDefinition(),
        isA<ValidationFailure>(),
      );
    });
  });
}
