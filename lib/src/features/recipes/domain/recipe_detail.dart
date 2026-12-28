import 'package:meta/meta.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_equipment.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';

/// Pairs a saved [RecipeSettingValue] with its [EquipmentSetting] definition
/// (which may be soft-deleted or unavailable) for clean historical rendering.
@immutable
class RecipeConfiguredSetting {
  /// Creates a [RecipeConfiguredSetting] view entry.
  const new({required this.settingValue, this.settingDefinition});

  /// Saved value row on the recipe.
  final RecipeSettingValue settingValue;

  /// Matching setting definition from `equipment_settings` (may have
  /// `deletedAt != null`).
  final EquipmentSetting? settingDefinition;

  /// Whether the underlying setting definition was soft-deleted or removed.
  bool get isSettingDeleted =>
      settingDefinition == null || settingDefinition!.deletedAt != null;

  /// Best available human-readable setting name.
  String get displayName {
    final snapshot = settingValue.settingNameSnapshot?.trim();
    if (isSettingDeleted && snapshot != null && snapshot.isNotEmpty) {
      return snapshot;
    }
    return settingDefinition?.name ??
        (snapshot != null && snapshot.isNotEmpty ? snapshot : 'Custom Setting');
  }

  /// Best available unit label for display.
  String? get displayUnit {
    if (isSettingDeleted) {
      return settingValue.unitSnapshot ?? settingDefinition?.unit;
    }
    return settingDefinition?.unit ?? settingValue.unitSnapshot;
  }

  /// Formatted display string for [RecipeSettingValue.value].
  String get formattedValue {
    final raw = settingValue.value.trim();
    if (settingDefinition?.valueType == SettingValueType.boolean) {
      if (raw == 'true') return 'Yes';
      if (raw == 'false') return 'No';
    }
    final unit = displayUnit?.trim();
    if (unit != null && unit.isNotEmpty) {
      return '$raw $unit';
    }
    return raw;
  }
}

/// Attached equipment block inside a [RecipeDetail].
@immutable
class RecipeEquipmentDetail {
  /// Creates a [RecipeEquipmentDetail] block.
  const new({
    required this.link,
    required this.configuredSettings,
    this.equipment,
  });

  /// Link record tying the equipment to the recipe.
  final RecipeEquipment link;

  /// Linked equipment item (may have `deletedAt != null` if removed later).
  final Equipment? equipment;

  /// Ordered configured settings for this attached equipment item.
  final List<RecipeConfiguredSetting> configuredSettings;
}

/// Complete aggregate read model for a recipe, including optional linked bean,
/// attached equipment with configured settings (including historical
/// soft-deleted ones), and freeform extra fields.
@immutable
class RecipeDetail {
  /// Creates a [RecipeDetail] aggregate.
  const new({
    required this.recipe,
    required this.equipmentDetails,
    required this.extraFields,
    this.bean,
  });

  /// Core recipe entity.
  final Recipe recipe;

  /// Linked coffee bean, if present and not soft-deleted.
  final Bean? bean;

  /// Ordered attached equipment blocks with their configured setting values.
  final List<RecipeEquipmentDetail> equipmentDetails;

  /// Ordered lightweight freeform extra fields.
  final List<RecipeExtraField> extraFields;
}
