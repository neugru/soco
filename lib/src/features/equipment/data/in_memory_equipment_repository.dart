import 'package:collection/collection.dart';
import 'package:soco/src/core/data/in_memory_soco_store.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_repository.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';

/// In-memory [EquipmentRepository] backed by [InMemorySocoStore].
class InMemoryEquipmentRepository implements EquipmentRepository {
  /// Creates an [InMemoryEquipmentRepository] backed by [_store].
  new(this._store);

  final InMemorySocoStore _store;

  @override
  Stream<List<Equipment>> watchAll({bool includeArchived = false}) {
    return _store.watch(() {
      final list =
          _store.equipment.values.where((item) {
            if (item.deletedAt != null) return false;
            if (!includeArchived && item.archived) return false;
            return true;
          }).toList()..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
      return list;
    });
  }

  @override
  Stream<Equipment?> watchById(String id) {
    return _store.watch(() {
      final item = _store.equipment[id];
      if (item == null || item.deletedAt != null) return null;
      return item;
    });
  }

  @override
  Stream<EquipmentWithSettings?> watchWithSettings(
    String id, {
    bool includeDeletedSettings = false,
  }) {
    return _store.watch(() {
      final item = _store.equipment[id];
      if (item == null || item.deletedAt != null) return null;
      final settings = _settingsFor(id, includeDeleted: includeDeletedSettings);
      return EquipmentWithSettings(equipment: item, settings: settings);
    });
  }

  @override
  Stream<List<EquipmentWithSettings>> watchAllWithSettings({
    bool includeArchived = false,
  }) {
    return _store.watch(() {
      final items =
          _store.equipment.values.where((item) {
            if (item.deletedAt != null) return false;
            if (!includeArchived && item.archived) return false;
            return true;
          }).toList()..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

      return [
        for (final item in items)
          EquipmentWithSettings(
            equipment: item,
            settings: _settingsFor(item.id),
          ),
      ];
    });
  }

  List<EquipmentSetting> _settingsFor(
    String equipmentId, {
    bool includeDeleted = false,
  }) {
    return _store.equipmentSettings.values
        .where((setting) {
          if (setting.equipmentId != equipmentId) return false;
          if (!includeDeleted && setting.deletedAt != null) return false;
          return true;
        })
        .sortedBy<num>((setting) => setting.sortOrder);
  }

  @override
  Future<void> saveWithSettings({
    required Equipment equipment,
    required List<EquipmentSetting> activeSettings,
  }) async {
    final validation = equipment.validate();
    if (validation != null) throw validation;
    for (final setting in activeSettings) {
      final settingError = setting.validateDefinition();
      if (settingError != null) throw settingError;
    }

    final now = DateTime.now().toUtc();
    _store.equipment[equipment.id] = equipment.copyWith(updatedAt: now);

    final activeIds = activeSettings.map((s) => s.id).toSet();
    final existingSettings = _store.equipmentSettings.values.where(
      (s) => s.equipmentId == equipment.id && s.deletedAt == null,
    );
    for (final existing in existingSettings.toList()) {
      if (!activeIds.contains(existing.id)) {
        _store.equipmentSettings[existing.id] = existing.copyWith(
          deletedAt: now,
          updatedAt: now,
        );
      }
    }

    for (var i = 0; i < activeSettings.length; i++) {
      final setting = activeSettings[i].copyWith(
        equipmentId: equipment.id,
        sortOrder: i,
        updatedAt: now,
        deletedAt: null,
      );
      _store.equipmentSettings[setting.id] = setting;
    }
    _store.notify();
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) async {
    final existing = _store.equipment[id];
    if (existing == null || existing.deletedAt != null) return;
    _store.equipment[id] = existing.copyWith(
      archived: archived,
      updatedAt: DateTime.now().toUtc(),
    );
    _store.notify();
  }

  @override
  Future<void> softDelete(String id) async {
    final existing = _store.equipment[id];
    if (existing == null || existing.deletedAt != null) return;
    final now = DateTime.now().toUtc();
    _store.equipment[id] = existing.copyWith(deletedAt: now, updatedAt: now);
    for (final setting in _store.equipmentSettings.values.toList()) {
      if (setting.equipmentId == id && setting.deletedAt == null) {
        _store.equipmentSettings[setting.id] = setting.copyWith(
          deletedAt: now,
          updatedAt: now,
        );
      }
    }
    _store.notify();
  }
}
