import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/domain/units.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/domain/roast_level.dart';
import 'package:soco/src/features/beans/presentation/beans_providers.dart';
import 'package:soco/src/features/beans/presentation/widgets/roast_level_widgets.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';

/// Detail view for a coffee bean displaying metadata, tasting notes, linked
/// recipes, and a quick action to start a new recipe with these beans.
class BeanDetailScreen extends ConsumerWidget {
  /// Creates a [BeanDetailScreen] for [beanId].
  const new({required this.beanId, super.key});

  /// Bean UUID from the route path.
  final String beanId;

  String _recipeSummary(Recipe recipe) {
    final dose = Units.formatGramsOrDash(recipe.doseG);
    final yieldText = Units.formatGramsOrDash(recipe.yieldG);
    return '$dose → $yieldText';
  }

  Future<void> _toggleArchive(
    BuildContext context,
    WidgetRef ref,
    Bean bean,
  ) async {
    final next = !bean.archived;
    try {
      await ref
          .read(beanRepositoryProvider)
          .setArchived(bean.id, archived: next);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next ? 'Bean archived.' : 'Bean restored.')),
        );
      }
    } on AppFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }
  }

  Future<void> _deleteBean(
    BuildContext context,
    WidgetRef ref,
    Bean bean,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete bean?',
      message:
          'Delete "${bean.displayLabel}"? Recipes linked to these beans will '
          'remain intact without a bean reference.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await ref.read(beanRepositoryProvider).softDelete(bean.id);
      if (context.mounted) {
        context.go('/beans');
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
    final beanAsync = ref.watch(beanDetailProvider(beanId));
    final recipesAsync = ref.watch(recipesForBeanProvider(beanId));

    return AsyncValueWidget<Bean?>(
      value: beanAsync,
      loadingLabel: 'Loading bean...',
      errorMessage: 'Unable to load bean details.',
      onRetry: () => ref.invalidate(beanDetailProvider(beanId)),
      data: (bean) {
        if (bean == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Bean')),
            body: EmptyStateView(
              icon: Icons.grain_outlined,
              title: 'Bean not found',
              subtitle: 'This coffee bean may have been deleted.',
              actionLabel: 'Back to beans',
              onAction: () => context.go('/beans'),
            ),
          );
        }

        final colors = AppColors.of(context);
        final textTheme = Theme.of(context).textTheme;
        final dateFmt = DateFormat.yMMMd();

        return Scaffold(
          appBar: AppBar(
            title: Text(bean.name),
            actions: [
              IconButton(
                onPressed: () => context.go('/beans/$beanId/edit'),
                tooltip: 'Edit bean',
                icon: const Icon(Icons.edit_outlined),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: PopupMenuButton<_BeanMenuAction>(
                  tooltip: 'More options',
                  icon: const Icon(Icons.more_vert),
                  onSelected: (action) async {
                    switch (action) {
                      case _BeanMenuAction.toggleArchive:
                        await _toggleArchive(context, ref, bean);
                      case _BeanMenuAction.delete:
                        await _deleteBean(context, ref, bean);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _BeanMenuAction.toggleArchive,
                      child: Row(
                        children: [
                          Icon(
                            bean.archived
                                ? Icons.unarchive_outlined
                                : Icons.archive_outlined,
                            size: 18,
                            color: colors.inkSecondary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            bean.archived ? 'Restore' : 'Archive',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(height: 1),
                    PopupMenuItem(
                      value: _BeanMenuAction.delete,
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
                        Text(
                          bean.roaster,
                          style: textTheme.labelLarge?.copyWith(
                            color: colors.accent,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(bean.name, style: textTheme.headlineSmall),
                        const SizedBox(height: AppSpacing.lg),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            const gap = AppSpacing.lg;
                            final columns = constraints.maxWidth >= 600
                                ? 3
                                : constraints.maxWidth >= 240
                                ? 2
                                : 1;
                            final itemWidth =
                                (constraints.maxWidth - gap * (columns - 1)) /
                                columns;
                            final parsedRoast = RoastLevel.tryParse(
                              bean.roastLevel,
                            );
                            return Wrap(
                              spacing: gap,
                              runSpacing: AppSpacing.md,
                              children: [
                                _MetaField(
                                  width: itemWidth,
                                  label: 'ORIGIN',
                                  value: bean.origin ?? Units.emptyDash,
                                ),
                                _MetaField(
                                  width: itemWidth,
                                  label: 'PROCESS',
                                  value: bean.process ?? Units.emptyDash,
                                ),
                                _MetaField(
                                  width: itemWidth,
                                  label: 'ROAST LEVEL',
                                  value: bean.roastLevel ?? Units.emptyDash,
                                  customChild: parsedRoast == null
                                      ? null
                                      : RoastLevelIndicator(
                                          level: parsedRoast,
                                          showLabel: true,
                                        ),
                                ),
                                _MetaField(
                                  width: itemWidth,
                                  label: 'ROAST DATE',
                                  value: bean.roastDate == null
                                      ? Units.emptyDash
                                      : dateFmt.format(
                                          bean.roastDate!.toLocal(),
                                        ),
                                  tabular: true,
                                ),
                                _MetaField(
                                  width: itemWidth,
                                  label: 'BAG WEIGHT',
                                  value:
                                      Units.formatBagWeight(bean.weightG) ??
                                      Units.emptyDash,
                                  tabular: true,
                                ),
                              ],
                            );
                          },
                        ),
                        if (bean.notes != null &&
                            bean.notes!.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.lg),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'TASTING NOTES',
                            style: AppTypography.microLabel(context),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(bean.notes!, style: textTheme.bodyLarge),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton.icon(
                          onPressed: () =>
                              context.go('/recipes/new?beanId=${bean.id}'),
                          icon: const Icon(Icons.add),
                          label: const Text('New recipe with these beans'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'LINKED RECIPES',
                    style: AppTypography.microLabel(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AsyncValueWidget<List<Recipe>>(
                    value: recipesAsync,
                    loadingLabel: 'Loading linked recipes...',
                    errorMessage: 'Unable to load linked recipes.',
                    onRetry: () =>
                        ref.invalidate(recipesForBeanProvider(beanId)),
                    data: (recipes) {
                      if (recipes.isEmpty) {
                        return HairlineCard(
                          child: Text(
                            'No recipes use these beans yet.',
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
                                subtitle: Text(
                                  _recipeSummary(recipes[i]),
                                  style: AppTypography.metricSmall(context),
                                ),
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

class _MetaField extends StatelessWidget {
  const new({
    required this.width,
    required this.label,
    required this.value,
    this.tabular = false,
    this.customChild,
  });

  final double width;
  final String label;
  final String value;
  final bool tabular;
  final Widget? customChild;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.microLabel(context)),
          const SizedBox(height: AppSpacing.xs),
          customChild ??
              Text(
                value,
                style: tabular
                    ? AppTypography.metricMedium(context)
                    : textTheme.bodyLarge,
              ),
        ],
      ),
    );
  }
}

enum _BeanMenuAction { toggleArchive, delete }
