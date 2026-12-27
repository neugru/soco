import 'package:material_ui/material_ui.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';

/// Presentation icon helpers for [EquipmentType].
extension EquipmentTypeUi on EquipmentType {
  /// Distinct icon representing this equipment category.
  IconData get icon => switch (this) {
    EquipmentType.espressoMachine => Icons.coffee_maker_outlined,
    EquipmentType.grinder => Icons.cyclone_outlined,
    EquipmentType.allInOne => Icons.precision_manufacturing_outlined,
    EquipmentType.brewer => Icons.local_cafe_outlined,
  };
}
