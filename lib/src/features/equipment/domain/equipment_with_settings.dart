import 'package:meta/meta.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';

/// Read aggregate combining an [Equipment] item with its ordered custom
/// [EquipmentSetting] definitions.
@immutable
class EquipmentWithSettings {
  /// Creates an [EquipmentWithSettings] aggregate.
  const new({required this.equipment, required this.settings});

  /// The equipment item.
  final Equipment equipment;

  /// Ordered custom settings defined for [equipment].
  final List<EquipmentSetting> settings;
}
