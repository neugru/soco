import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_compatibility.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';

/// Equipment picker enforcing hard compatibility blocking inside a recipe
/// (`all_in_one` exclusivity, max 1 brew device, max 1 grinder, no duplicates).
class RecipeEquipmentPicker extends StatelessWidget {
  /// Creates a [RecipeEquipmentPicker].
  const new({
    required this.availableEquipment,
    required this.selectedEquipment,
    required this.onAttach,
    required this.onDetach,
    super.key,
  });

  /// All available equipment items with their active custom settings.
  final List<EquipmentWithSettings> availableEquipment;

  /// Currently attached equipment items on this recipe.
  final List<Equipment> selectedEquipment;

  /// Invoked when a compatible equipment item is attached.
  final ValueChanged<EquipmentWithSettings> onAttach;

  /// Invoked when an attached equipment item is removed by ID.
  final ValueChanged<String> onDetach;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('EQUIPMENT', style: AppTypography.microLabel(context)),
            const _CompatibilityHelpButton(),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (selectedEquipment.isNotEmpty) ...[
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final item in selectedEquipment)
                InputChip(
                  avatar: Icon(item.type.icon, size: 16),
                  label: Text(item.name),
                  deleteButtonTooltipMessage: 'Remove ${item.name}',
                  onDeleted: () => onDetach(item.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (availableEquipment.isEmpty)
          HairlineCard(
            backgroundColor: colors.surfaceMuted,
            child: Text('No equipment added yet.', style: textTheme.bodyMedium),
          )
        else
          HairlineCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < availableEquipment.length; i++) ...[
                  if (i > 0) const Divider(),
                  _EquipmentCandidateTile(
                    entry: availableEquipment[i],
                    selectedEquipment: selectedEquipment,
                    onAttach: () => onAttach(availableEquipment[i]),
                    onDetach: () =>
                        onDetach(availableEquipment[i].equipment.id),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _EquipmentCandidateTile extends StatelessWidget {
  const new({
    required this.entry,
    required this.selectedEquipment,
    required this.onAttach,
    required this.onDetach,
  });

  final EquipmentWithSettings entry;
  final List<Equipment> selectedEquipment;
  final VoidCallback onAttach;
  final VoidCallback onDetach;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final eq = entry.equipment;
    final isSelected = selectedEquipment.any((item) => item.id == eq.id);
    final compat = EquipmentCompatibility.checkCandidate(
      selected: selectedEquipment,
      candidate: eq,
    );

    final isDisabled = !isSelected && !compat.isAllowed;

    return ListTile(
      enabled: isSelected || compat.isAllowed,
      tileColor: isDisabled ? colors.surfaceMuted : null,
      leading: Icon(
        eq.type.icon,
        color: isSelected
            ? colors.accent
            : isDisabled
            ? colors.inkTertiary
            : colors.inkPrimary,
      ),
      title: Text(
        eq.name,
        style: isDisabled
            ? textTheme.titleSmall?.copyWith(color: colors.inkSecondary)
            : textTheme.titleSmall,
      ),
      subtitle: Text(
        isSelected
            ? '${eq.type.label} · Attached'
            : isDisabled
            ? compat.blockReason ?? 'Unavailable'
            : eq.type.label,
        style: isDisabled
            ? textTheme.bodySmall?.copyWith(color: colors.warning)
            : textTheme.bodySmall,
      ),
      trailing: isSelected
          ? IconButton(
              onPressed: onDetach,
              tooltip: 'Detach ${eq.name}',
              icon: Icon(Icons.check_circle, color: colors.accent),
            )
          : IconButton(
              onPressed: compat.isAllowed ? onAttach : null,
              tooltip: compat.isAllowed
                  ? 'Attach ${eq.name}'
                  : (compat.blockReason ?? 'Unavailable'),
              icon: Icon(
                Icons.add_circle_outline,
                color: isDisabled ? colors.inkTertiary : null,
              ),
            ),
      onTap: isSelected ? onDetach : (compat.isAllowed ? onAttach : null),
    );
  }
}

class _CompatibilityHelpButton extends StatefulWidget {
  const new();

  @override
  State<_CompatibilityHelpButton> createState() =>
      _CompatibilityHelpButtonState();
}

class _CompatibilityHelpButtonState extends State<_CompatibilityHelpButton> {
  final GlobalKey<TooltipState> _tooltipKey = GlobalKey<TooltipState>();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Tooltip(
      key: _tooltipKey,
      message:
          'One All-in-One, or up to one brew device '
          '(Espresso Machine or Brewer) plus one Grinder.',
      child: IconButton(
        onPressed: () => _tooltipKey.currentState?.ensureTooltipVisible(),
        icon: Icon(
          Icons.help_outline,
          size: 18,
          color: colors.inkSecondary,
          semanticLabel: 'Equipment compatibility rules',
        ),
      ),
    );
  }
}
