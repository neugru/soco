import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';
import 'package:soco/src/features/equipment/presentation/equipment_providers.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';

/// Detail screen displaying equipment metadata, its ordered user-defined
/// custom settings, and recipes using this equipment.
class EquipmentDetailScreen extends ConsumerWidget {
  /// Creates an [EquipmentDetailScreen] for [equipmentId].
  const new({required this.equipmentId, super.key});

  /// Equipment UUID from the route path.
  final String equipmentId;

  Future<void> _toggleArchive(
    BuildContext context,
    WidgetRef ref,
    EquipmentWithSettings detail,
  ) async {
    final nextArchived = !detail.equipment.archived;
    try {
      await ref
          .read(equipmentRepositoryProvider)
          .setArchived(equipmentId, archived: nextArchived);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              nextArchived ? 'Equipment archived.' : 'Equipment restored.',
            ),
          ),
        );
      }
    } on AppFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }
  }

  Future<void> _deleteEquipment(
    BuildContext context,
    WidgetRef ref,
    EquipmentWithSettings detail,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete equipment?',
      message:
          'Delete "${detail.equipment.name}"? Existing recipes will keep their '
          'recorded setting snapshots, but this item will no longer appear in '
          'your equipment list.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await ref.read(equipmentRepositoryProvider).softDelete(equipmentId);
      if (context.mounted) {
        context.go('/equipment');
      }
    } on AppFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(equipmentDetailProvider(equipmentId));
    final recipesAsync = ref.watch(recipesForEquipmentProvider(equipmentId));

    return AsyncValueWidget<EquipmentWithSettings?>(
      value: detailAsync,
      loadingLabel: 'Loading equipment...',
      errorMessage: 'Unable to load equipment details.',
      onRetry: () => ref.invalidate(equipmentDetailProvider(equipmentId)),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Equipment')),
            body: EmptyStateView(
              icon: Icons.coffee_maker_outlined,
              title: 'Equipment not found',
              subtitle: 'This equipment item may have been deleted.',
              actionLabel: 'Back to equipment',
              onAction: () => context.go('/equipment'),
            ),
          );
        }

        final eq = detail.equipment;
        final colors = AppColors.of(context);
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(eq.name),
            actions: [
              IconButton(
                onPressed: () => context.go('/equipment/$equipmentId/edit'),
                tooltip: 'Edit equipment',
                icon: const Icon(Icons.edit_outlined),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: PopupMenuButton<_EquipmentMenuAction>(
                  tooltip: 'More options',
                  icon: const Icon(Icons.more_vert),
                  onSelected: (action) async {
                    switch (action) {
                      case _EquipmentMenuAction.toggleArchive:
                        await _toggleArchive(context, ref, detail);
                      case _EquipmentMenuAction.delete:
                        await _deleteEquipment(context, ref, detail);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _EquipmentMenuAction.toggleArchive,
                      child: Row(
                        children: [
                          Icon(
                            eq.archived
                                ? Icons.unarchive_outlined
                                : Icons.archive_outlined,
                            size: 18,
                            color: colors.inkSecondary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            eq.archived ? 'Restore' : 'Archive',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(height: 1),
                    PopupMenuItem(
                      value: _EquipmentMenuAction.delete,
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: colors.danger,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            'Delete',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: PageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HairlineCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(eq.type.icon, color: colors.accent),
                            Text(
                              eq.type.label.toUpperCase(),
                              style: AppTypography.microLabel(
                                context,
                                color: colors.accent,
                              ),
                            ),
                            if (eq.archived)
                              Text(
                                '· ARCHIVED',
                                style: AppTypography.microLabel(context),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(eq.name, style: textTheme.headlineSmall),
                        if (eq.notes != null &&
                            eq.notes!.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(eq.notes!, style: textTheme.bodyLarge),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Text(
                          'CUSTOM SETTINGS',
                          style: AppTypography.microLabel(context),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              context.go('/equipment/$equipmentId/edit'),
                          icon: const Icon(Icons.tune, size: 18),
                          label: const Text('Configure'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (detail.settings.isEmpty)
                    HairlineCard(
                      child: Text(
                        'No custom settings defined.',
                        style: textTheme.bodyMedium,
                      ),
                    )
                  else
                    HairlineCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < detail.settings.length; i++) ...[
                            if (i > 0) const Divider(),
                            _SettingSummaryRow(setting: detail.settings[i]),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'RECIPES USING THIS EQUIPMENT',
                    style: AppTypography.microLabel(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AsyncValueWidget<List<Recipe>>(
                    value: recipesAsync,
                    loadingLabel: 'Loading linked recipes...',
                    errorMessage: 'Unable to load linked recipes.',
                    onRetry: () => ref.invalidate(
                      recipesForEquipmentProvider(equipmentId),
                    ),
                    data: (recipes) {
                      if (recipes.isEmpty) {
                        return HairlineCard(
                          child: Text(
                            'No linked recipes.',
                            style: textTheme.bodyMedium,
                          ),
                        );
                      }
                      return HairlineCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < recipes.length; i++) ...[
                              if (i > 0) const Divider(),
                              ListTile(
                                title: Text(recipes[i].title),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () =>
                                    context.go('/recipes/${recipes[i].id}'),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingSummaryRow extends StatelessWidget {
  const new({required this.setting});

  final EquipmentSetting setting;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final defaultDisplay = switch (setting.defaultValue) {
      null || '' => 'No default',
      'true' when setting.valueType == SettingValueType.boolean =>
        'Default: Yes',
      'false' when setting.valueType == SettingValueType.boolean =>
        'Default: No',
      final val =>
        setting.unit != null && setting.unit!.trim().isNotEmpty
            ? 'Default: $val ${setting.unit}'
            : 'Default: $val',
    };

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(setting.name, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      setting.valueType.label.toUpperCase(),
                      style: AppTypography.microLabel(
                        context,
                        color: colors.inkSecondary,
                      ),
                    ),
                    if (setting.unit != null && setting.unit!.trim().isNotEmpty)
                      Text(
                        'UNIT: ${setting.unit}',
                        style: AppTypography.microLabel(context),
                      ),
                  ],
                ),
                if (setting.valueType == SettingValueType.choice &&
                    setting.options.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Options: ${setting.options.join(', ')}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            defaultDisplay,
            style: AppTypography.metricSmall(context),
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}

enum _EquipmentMenuAction { toggleArchive, delete }
