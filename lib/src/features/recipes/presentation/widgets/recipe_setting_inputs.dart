import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';

/// Renders dynamic setting controls strictly driven by each attached equipment
/// item's custom settings, plus preserves historical soft-deleted settings
/// while editing.
class RecipeSettingInputsSection extends StatelessWidget {
  /// Creates a [RecipeSettingInputsSection].
  const new({
    required this.equipment,
    required this.activeSettings,
    required this.valuesBySettingId,
    required this.historicalSettings,
    required this.onValueChanged,
    required this.onClearHistorical,
    super.key,
  });

  /// Attached equipment item.
  final Equipment equipment;

  /// Active custom setting definitions for [equipment].
  final List<EquipmentSetting> activeSettings;

  /// Current form values keyed by `settingId`.
  final Map<String, String> valuesBySettingId;

  /// Soft-deleted historical settings still referenced by this recipe.
  final List<RecipeConfiguredSetting> historicalSettings;

  /// Invoked whenever a setting value changes (`null` or empty clears it).
  final void Function(String settingId, String? value) onValueChanged;

  /// Invoked when the user clears a historical soft-deleted setting value.
  final ValueChanged<String> onClearHistorical;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return HairlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(equipment.type.icon, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(equipment.name, style: textTheme.titleSmall),
                    Text('SETTINGS', style: AppTypography.microLabel(context)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (activeSettings.isEmpty && historicalSettings.isEmpty)
            Text(
              'This equipment has no custom settings defined.',
              style: textTheme.bodyMedium,
            ),
          for (var i = 0; i < activeSettings.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            _SingleSettingInput(
              setting: activeSettings[i],
              value: valuesBySettingId[activeSettings[i].id],
              onChanged: (val) => onValueChanged(activeSettings[i].id, val),
            ),
          ],
          if (historicalSettings.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'REMOVED SETTINGS (PRESERVED)',
              style: AppTypography.microLabel(context),
            ),
            for (final item in historicalSettings)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${item.displayName} (removed)'),
                subtitle: Text(
                  item.formattedValue,
                  style: AppTypography.metricSmall(context),
                ),
                trailing: IconButton(
                  onPressed: () =>
                      onClearHistorical(item.settingValue.settingId),
                  tooltip: 'Clear removed setting ${item.displayName}',
                  icon: const Icon(Icons.close),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SingleSettingInput extends StatelessWidget {
  const new({
    required this.setting,
    required this.value,
    required this.onChanged,
  });

  final EquipmentSetting setting;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final unitSuffix = (setting.unit != null && setting.unit!.trim().isNotEmpty)
        ? setting.unit!.trim()
        : null;

    switch (setting.valueType) {
      case SettingValueType.boolean:
        final current = (value == 'true' || value == 'false') ? value : null;
        final textTheme = Theme.of(context).textTheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(setting.name, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<String?>(
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              segments: const [
                ButtonSegment<String?>(value: null, label: Text('Not set')),
                ButtonSegment<String?>(value: 'true', label: Text('Yes')),
                ButtonSegment<String?>(value: 'false', label: Text('No')),
              ],
              selected: {current},
              onSelectionChanged: (selection) => onChanged(selection.first),
            ),
          ],
        );

      case SettingValueType.choice:
        final options = setting.options;
        final current = options.contains(value) ? value : null;
        return SocoSelectField<String?>(
          value: current,
          labelText: setting.name,
          suffixText: unitSuffix,
          items: [
            const SocoSelectItem<String?>(value: null, label: 'Not set'),
            for (final option in options)
              SocoSelectItem<String?>(value: option, label: option),
          ],
          onChanged: onChanged,
        );

      case SettingValueType.number:
      case SettingValueType.integer:
      case SettingValueType.text:
        return TextFormField(
          key: ValueKey('setting-${setting.id}'),
          initialValue: value ?? '',
          decoration: InputDecoration(
            labelText: setting.name,
            suffixText: unitSuffix,
          ),
          keyboardType: switch (setting.valueType) {
            SettingValueType.number => const TextInputType.numberWithOptions(
              decimal: true,
            ),
            SettingValueType.integer => TextInputType.number,
            _ => TextInputType.text,
          },
          onChanged: onChanged,
          validator: setting.validateValueError,
        );
    }
  }
}
