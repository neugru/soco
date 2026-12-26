import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';

/// Hairline-bordered Swiss panel rendering a single attached equipment item
/// and every configured custom setting on its own clear row.
class RecipeEquipmentPanel extends StatelessWidget {
  /// Creates a [RecipeEquipmentPanel] for [detail].
  const new({required this.detail, super.key, this.onOpenEquipment});

  /// Attached equipment block and configured setting values.
  final RecipeEquipmentDetail detail;

  /// Optional callback to open the equipment detail screen.
  final VoidCallback? onOpenEquipment;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final equipment = detail.equipment;
    final isEquipmentRemoved = equipment == null || equipment.deletedAt != null;

    return HairlineCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: isEquipmentRemoved ? null : onOpenEquipment,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: AppSpacing.xxl + AppSpacing.sm,
                    height: AppSpacing.xxl + AppSpacing.sm,
                    decoration: BoxDecoration(
                      color: colors.surfaceMuted,
                      borderRadius: AppRadius.smAll,
                      border: AppRadius.hairlineBorder(colors.border),
                    ),
                    child: Icon(
                      equipment?.type.icon ?? Icons.coffee_maker_outlined,
                      size: 20,
                      color: colors.inkPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (equipment?.type.label ?? 'Equipment').toUpperCase(),
                          style: AppTypography.microLabel(context),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                equipment?.name ?? 'Removed Equipment',
                                style: textTheme.titleMedium,
                              ),
                            ),
                            if (isEquipmentRemoved) ...[
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '(removed)',
                                style: textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isEquipmentRemoved && onOpenEquipment != null)
                    Icon(Icons.chevron_right, color: colors.inkTertiary),
                ],
              ),
            ),
          ),
          const Divider(),
          if (detail.configuredSettings.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'No custom settings recorded for this equipment.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < detail.configuredSettings.length; i++) ...[
                  if (i > 0) const Divider(),
                  _ConfiguredSettingRow(item: detail.configuredSettings[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _ConfiguredSettingRow extends StatelessWidget {
  const new({required this.item});

  final RecipeConfiguredSetting item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(item.displayName, style: textTheme.bodyLarge),
                if (item.isSettingDeleted)
                  Text(
                    '(removed)',
                    style: textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Text(
            item.formattedValue,
            style: AppTypography.metricMedium(context),
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}
