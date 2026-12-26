import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/equipment/presentation/widgets/setting_editor_dialog.dart';

/// Blank-canvas custom settings editor allowing users to freely add, edit,
/// reorder, and remove custom settings for a single equipment item.
class CustomSettingsBuilder extends StatelessWidget {
  /// Creates a [CustomSettingsBuilder].
  const new({
    required this.settings,
    required this.onAdd,
    required this.onEdit,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
    super.key,
  });

  /// Ordered custom setting drafts.
  final List<EquipmentSettingDraft> settings;

  /// Invoked when the user taps "Add Setting".
  final VoidCallback onAdd;

  /// Invoked when the user taps edit on index `i`.
  final ValueChanged<int> onEdit;

  /// Invoked to move index `i` up by one slot.
  final ValueChanged<int> onMoveUp;

  /// Invoked to move index `i` down by one slot.
  final ValueChanged<int> onMoveDown;

  /// Invoked when the user removes index `i`.
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('CUSTOM SETTINGS', style: AppTypography.microLabel(context)),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Setting'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Define only the settings you adjust on this equipment. '
          'No forced presets are added automatically.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        if (settings.isEmpty)
          HairlineCard(
            backgroundColor: colors.surfaceMuted,
            child: Text(
              'No custom settings defined yet. Tap "Add Setting" to add your '
              'first knob, toggle, or choice.',
              style: textTheme.bodyMedium,
            ),
          )
        else
          HairlineCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < settings.length; i++) ...[
                  if (i > 0) const Divider(),
                  _SettingDraftTile(
                    draft: settings[i],
                    canMoveUp: i > 0,
                    canMoveDown: i < settings.length - 1,
                    onEdit: () => onEdit(i),
                    onMoveUp: () => onMoveUp(i),
                    onMoveDown: () => onMoveDown(i),
                    onRemove: () => onRemove(i),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _SettingDraftTile extends StatelessWidget {
  const new({
    required this.draft,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onEdit,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  final EquipmentSettingDraft draft;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onEdit;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final parts = <String>[
      draft.valueType.label,
      if (draft.unit != null && draft.unit!.isNotEmpty) draft.unit!,
      if (draft.defaultValue != null && draft.defaultValue!.isNotEmpty)
        if (draft.valueType == SettingValueType.boolean)
          'Default: ${draft.defaultValue == 'true' ? 'Yes' : 'No'}'
        else
          'Default: ${draft.defaultValue}',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(draft.name, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(parts.join(' · '), style: textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            onPressed: canMoveUp ? onMoveUp : null,
            tooltip: 'Move ${draft.name} up',
            icon: const Icon(Icons.arrow_upward),
          ),
          IconButton(
            onPressed: canMoveDown ? onMoveDown : null,
            tooltip: 'Move ${draft.name} down',
            icon: const Icon(Icons.arrow_downward),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: 'Edit ${draft.name}',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove ${draft.name}',
            icon: Icon(Icons.delete_outline, color: colors.danger),
          ),
        ],
      ),
    );
  }
}
