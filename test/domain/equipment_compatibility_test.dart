import 'package:flutter_test/flutter_test.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_compatibility.dart';

void main() {
  final now = DateTime.utc(2026, 12, 26);

  Equipment makeEquipment(String id, EquipmentType type) => Equipment(
    id: id,
    name: '${type.label} $id',
    type: type,
    createdAt: now,
    updatedAt: now,
  );

  final espresso1 = makeEquipment(
    'eq-espresso-1',
    EquipmentType.espressoMachine,
  );
  final espresso2 = makeEquipment(
    'eq-espresso-2',
    EquipmentType.espressoMachine,
  );
  final grinder1 = makeEquipment('eq-grinder-1', EquipmentType.grinder);
  final grinder2 = makeEquipment('eq-grinder-2', EquipmentType.grinder);
  final allInOne1 = makeEquipment('eq-aio-1', EquipmentType.allInOne);
  final allInOne2 = makeEquipment('eq-aio-2', EquipmentType.allInOne);
  final brewer1 = makeEquipment('eq-brewer-1', EquipmentType.brewer);
  final brewer2 = makeEquipment('eq-brewer-2', EquipmentType.brewer);

  group('EquipmentCompatibility', () {
    test('allows every single equipment type on an empty selection', () {
      for (final candidate in [espresso1, grinder1, allInOne1, brewer1]) {
        final result = EquipmentCompatibility.checkCandidate(
          selected: const [],
          candidate: candidate,
        );
        expect(result.isAllowed, isTrue);
        expect(result.blockReason, isNull);
      }
    });

    test('allows espresso_machine + grinder and brewer + grinder', () {
      expect(
        EquipmentCompatibility.validateSelection([espresso1, grinder1]),
        isNull,
      );
      expect(
        EquipmentCompatibility.validateSelection([grinder1, espresso1]),
        isNull,
      );
      expect(
        EquipmentCompatibility.validateSelection([brewer1, grinder1]),
        isNull,
      );
      expect(
        EquipmentCompatibility.validateSelection([grinder1, brewer1]),
        isNull,
      );
    });

    test('blocks exact duplicate equipment id', () {
      final result = EquipmentCompatibility.checkCandidate(
        selected: [espresso1],
        candidate: espresso1,
      );
      expect(result.isAllowed, isFalse);
      expect(result.blockReason, contains('Already added'));
      expect(
        EquipmentCompatibility.validateSelection([espresso1, espresso1]),
        isA<IncompatibilityFailure>(),
      );
    });

    test('blocks all_in_one when any other item is already selected', () {
      for (final existing in [espresso1, grinder1, brewer1, allInOne2]) {
        final result = EquipmentCompatibility.checkCandidate(
          selected: [existing],
          candidate: allInOne1,
        );
        expect(result.isAllowed, isFalse);
        expect(result.blockReason, contains('All-in-One'));
      }
    });

    test('blocks every other item when all_in_one is already selected', () {
      for (final candidate in [espresso1, grinder1, brewer1, allInOne2]) {
        final result = EquipmentCompatibility.checkCandidate(
          selected: [allInOne1],
          candidate: candidate,
        );
        expect(result.isAllowed, isFalse);
        expect(result.blockReason, contains('All-in-One'));
      }
    });

    test('blocks espresso_machine + brewer in either order', () {
      final r1 = EquipmentCompatibility.checkCandidate(
        selected: [espresso1],
        candidate: brewer1,
      );
      expect(r1.isAllowed, isFalse);
      expect(r1.blockReason, contains('Espresso Machine'));

      final r2 = EquipmentCompatibility.checkCandidate(
        selected: [brewer1],
        candidate: espresso1,
      );
      expect(r2.isAllowed, isFalse);
      expect(r2.blockReason, contains('Brewer'));
    });

    test(
      'blocks second espresso_machine, second brewer, and second grinder',
      () {
        expect(
          EquipmentCompatibility.checkCandidate(
            selected: [espresso1],
            candidate: espresso2,
          ).isAllowed,
          isFalse,
        );
        expect(
          EquipmentCompatibility.checkCandidate(
            selected: [brewer1],
            candidate: brewer2,
          ).isAllowed,
          isFalse,
        );
        final grinderBlock = EquipmentCompatibility.checkCandidate(
          selected: [grinder1],
          candidate: grinder2,
        );
        expect(grinderBlock.isAllowed, isFalse);
        expect(grinderBlock.blockReason, contains('Grinder'));
      },
    );
  });
}
