import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';
import 'package:soco/src/features/equipment/presentation/equipment_providers.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';

/// Separate Equipment list screen filterable by all 4 equipment types and
/// active/archived status.
class EquipmentListScreen extends ConsumerStatefulWidget {
  /// Creates the equipment list screen.
  const new({super.key});

  @override
  ConsumerState<EquipmentListScreen> createState() =>
      _EquipmentListScreenState();
}

class _EquipmentListScreenState extends ConsumerState<EquipmentListScreen> {
  EquipmentType? _selectedType;
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final asyncItems = ref.watch(
      equipmentListWithSettingsProvider(includeArchived: _showArchived),
    );
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment'),
        actions: [
          ArchiveFilterButton(
            showArchived: _showArchived,
            onChanged: (value) => setState(() => _showArchived = value),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              onPressed: () => context.go('/equipment/new'),
              tooltip: 'Add equipment',
              icon: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: PageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _EquipmentFilterBar(
              selectedType: _selectedType,
              onTypeChanged: (type) => setState(() => _selectedType = type),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: AsyncValueWidget<List<EquipmentWithSettings>>(
                value: asyncItems,
                loadingLabel: 'Loading equipment...',
                errorMessage: 'Unable to load equipment.',
                onRetry: () => ref.invalidate(
                  equipmentListWithSettingsProvider(
                    includeArchived: _showArchived,
                  ),
                ),
                data: (items) {
                  final filtered = _selectedType == null
                      ? items
                      : items
                            .where((e) => e.equipment.type == _selectedType)
                            .toList();

                  if (filtered.isEmpty) {
                    return EmptyStateView(
                      icon: _selectedType?.icon ?? Icons.coffee_maker_outlined,
                      title: items.isEmpty
                          ? 'No equipment yet'
                          : 'No matching equipment',
                      subtitle: items.isEmpty
                          ? 'Add your machines, grinders, or brewers and '
                                'define only the custom settings you use.'
                          : 'Try selecting another type filter or showing '
                                'archived equipment.',
                      actionLabel: items.isEmpty ? 'Add equipment' : null,
                      onAction: items.isEmpty
                          ? () => context.go('/equipment/new')
                          : null,
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final useGrid =
                          constraints.maxWidth >= AppSpacing.gridBreakpoint;
                      if (!useGrid) {
                        return ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final entry = filtered[index];
                            return _EquipmentCard(
                              entry: entry,
                              accentColor: colors.accent,
                              onTap: () => context.go(
                                '/equipment/${entry.equipment.id}',
                              ),
                            );
                          },
                        );
                      }

                      final rowCount = (filtered.length + 1) ~/ 2;
                      return ListView.separated(
                        itemCount: rowCount,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, rowIndex) {
                          final left = filtered[rowIndex * 2];
                          final rightIndex = rowIndex * 2 + 1;
                          final right = rightIndex < filtered.length
                              ? filtered[rightIndex]
                              : null;
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _EquipmentCard(
                                    entry: left,
                                    accentColor: colors.accent,
                                    onTap: () => context.go(
                                      '/equipment/${left.equipment.id}',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: right == null
                                      ? const SizedBox.shrink()
                                      : _EquipmentCard(
                                          entry: right,
                                          accentColor: colors.accent,
                                          onTap: () => context.go(
                                            '/equipment/${right.equipment.id}',
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EquipmentFilterBar extends StatelessWidget {
  const new({required this.selectedType, required this.onTypeChanged});

  final EquipmentType? selectedType;
  final ValueChanged<EquipmentType?> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: selectedType == null,
          onSelected: (_) => onTypeChanged(null),
        ),
        for (final type in EquipmentType.values)
          ChoiceChip(
            avatar: Icon(
              type.icon,
              size: 16,
              color: selectedType == type ? colors.accent : colors.inkSecondary,
            ),
            label: Text(type.label),
            selected: selectedType == type,
            onSelected: (_) =>
                onTypeChanged(selectedType == type ? null : type),
          ),
      ],
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  const new({
    required this.entry,
    required this.accentColor,
    required this.onTap,
  });

  final EquipmentWithSettings entry;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final eq = entry.equipment;
    final count = entry.settings.length;
    final settingLabel = count == 1 ? '1 setting' : '$count settings';

    return HairlineCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSpacing.xxxl,
            height: AppSpacing.xxxl,
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: AppRadius.smAll,
            ),
            child: Icon(eq.type.icon, color: colors.inkPrimary),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      eq.type.label.toUpperCase(),
                      style: AppTypography.microLabel(context),
                    ),
                    if (eq.archived)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceMuted,
                          borderRadius: AppRadius.smAll,
                          border: AppRadius.hairlineBorder(colors.border),
                        ),
                        child: Text(
                          'ARCHIVED',
                          style: AppTypography.microLabel(context),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(eq.name, style: textTheme.titleMedium),
                if (eq.notes != null && eq.notes!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    eq.notes!,
                    style: textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  settingLabel,
                  style: AppTypography.metricSmall(
                    context,
                    color: count > 0 ? accentColor : colors.inkTertiary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: colors.inkTertiary),
        ],
      ),
    );
  }
}
