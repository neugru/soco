import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';

/// Persistence contract for user equipment and user-defined custom settings.
abstract interface class EquipmentRepository {
  /// Watches non-deleted equipment items ordered by name.
  Stream<List<Equipment>> watchAll({bool includeArchived = false});

  /// Watches a single non-deleted equipment item by [id].
  Stream<Equipment?> watchById(String id);

  /// Watches an equipment item along with its ordered custom settings.
  Stream<EquipmentWithSettings?> watchWithSettings(
    String id, {
    bool includeDeletedSettings = false,
  });

  /// Watches all non-deleted equipment items alongside their active settings.
  Stream<List<EquipmentWithSettings>> watchAllWithSettings({
    bool includeArchived = false,
  });

  /// Atomically creates or updates [equipment], upserts [activeSettings] with
  /// normalized `sortOrder`, and soft-deletes any previously active settings
  /// removed from [activeSettings].
  Future<void> saveWithSettings({
    required Equipment equipment,
    required List<EquipmentSetting> activeSettings,
  });

  /// Updates the [archived] flag on the equipment item identified by [id].
  Future<void> setArchived(String id, {required bool archived});

  /// Soft-deletes the equipment item and its active custom settings.
  Future<void> softDelete(String id);
}
