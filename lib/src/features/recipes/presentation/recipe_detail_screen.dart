import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';
import 'package:soco/src/features/recipes/presentation/recipes_providers.dart';
import 'package:soco/src/features/recipes/presentation/widgets/recipe_bento_metrics.dart';
import 'package:soco/src/features/recipes/presentation/widgets/recipe_equipment_panel.dart';

/// Dedicated full-page Swiss / Bento Recipe detail screen designed for
/// effortless readability at the espresso bar.
class RecipeDetailScreen extends ConsumerWidget {
  /// Creates a [RecipeDetailScreen] for [recipeId].
  const new({required this.recipeId, super.key});

  /// Recipe UUID from the route path.
  final String recipeId;

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    RecipeDetail detail,
  ) async {
    try {
      await ref
          .read(recipeRepositoryProvider)
          .toggleFavorite(detail.recipe.id, favorite: !detail.recipe.favorite);
    } on AppFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }
  }

  Future<void> _duplicate(BuildContext context, WidgetRef ref) async {
    try {
      final newId = await ref
          .read(recipeRepositoryProvider)
          .duplicateRecipe(recipeId);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Recipe duplicated.')));
        context.go('/recipes/$newId');
      }
    } on AppFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    RecipeDetail detail,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete recipe?',
      message: 'Delete "${detail.recipe.title}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await ref.read(recipeRepositoryProvider).softDelete(recipeId);
      if (context.mounted) {
        context.go('/recipes');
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
    final detailAsync = ref.watch(recipeDetailProvider(recipeId));

    return AsyncValueWidget<RecipeDetail?>(
      value: detailAsync,
      loadingLabel: 'Loading recipe...',
      errorMessage: 'Unable to load recipe details.',
      onRetry: () => ref.invalidate(recipeDetailProvider(recipeId)),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Recipe')),
            body: EmptyStateView(
              icon: Icons.menu_book_outlined,
              title: 'Recipe not found',
              subtitle: 'This recipe may have been deleted.',
              actionLabel: 'Back to recipes',
              onAction: () => context.go('/recipes'),
            ),
          );
        }

        final recipe = detail.recipe;
        final colors = AppColors.of(context);
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                onPressed: () => _toggleFavorite(context, ref, detail),
                tooltip: recipe.favorite
                    ? 'Remove from favorites'
                    : 'Mark as favorite',
                icon: Icon(
                  recipe.favorite ? Icons.star : Icons.star_outline,
                  color: recipe.favorite ? colors.accent : colors.inkPrimary,
                ),
              ),
              IconButton(
                onPressed: () => context.go('/recipes/$recipeId/edit'),
                tooltip: 'Edit recipe',
                icon: const Icon(Icons.edit_outlined),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: PopupMenuButton<_RecipeMenuAction>(
                  tooltip: 'More options',
                  icon: const Icon(Icons.more_vert),
                  onSelected: (action) async {
                    switch (action) {
                      case _RecipeMenuAction.duplicate:
                        await _duplicate(context, ref);
                      case _RecipeMenuAction.delete:
                        await _delete(context, ref, detail);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _RecipeMenuAction.duplicate,
                      child: Row(
                        children: [
                          Icon(
                            Icons.copy_outlined,
                            size: 18,
                            color: colors.inkSecondary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            'Duplicate',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(height: 1),
                    PopupMenuItem(
                      value: _RecipeMenuAction.delete,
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
                  Text('CORE RECIPE', style: AppTypography.microLabel(context)),
                  const SizedBox(height: AppSpacing.sm),
                  RecipeBentoMetrics(recipe: recipe),
                  if (detail.bean != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text('BEAN', style: AppTypography.microLabel(context)),
                    const SizedBox(height: AppSpacing.sm),
                    HairlineCard(
                      onTap: () => context.go('/beans/${detail.bean!.id}'),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.bean!.roaster,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.accent,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  detail.bean!.name,
                                  style: textTheme.titleMedium,
                                ),
                                if (detail.bean!.origin != null ||
                                    detail.bean!.process != null) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    [
                                      if (detail.bean!.origin != null)
                                        detail.bean!.origin!,
                                      if (detail.bean!.process != null)
                                        detail.bean!.process!,
                                    ].join(' · '),
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: colors.inkTertiary),
                        ],
                      ),
                    ),
                  ],
                  if (detail.equipmentDetails.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'EQUIPMENT & SETTINGS',
                      style: AppTypography.microLabel(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (
                      var i = 0;
                      i < detail.equipmentDetails.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md),
                      RecipeEquipmentPanel(
                        detail: detail.equipmentDetails[i],
                        onOpenEquipment:
                            detail.equipmentDetails[i].equipment == null
                            ? null
                            : () => context.go(
                                '/equipment/'
                                '${detail.equipmentDetails[i].equipment!.id}',
                              ),
                      ),
                    ],
                  ],
                  if (detail.extraFields.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'EXTRA DETAILS',
                      style: AppTypography.microLabel(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    HairlineCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < detail.extraFields.length;
                            i++
                          ) ...[
                            if (i > 0) const Divider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.md,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Expanded(
                                    child: Text(
                                      detail.extraFields[i].label,
                                      style: textTheme.bodyLarge,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.lg),
                                  Flexible(
                                    child: Text(
                                      detail.extraFields[i].value,
                                      style: AppTypography.metricMedium(
                                        context,
                                      ),
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (recipe.notes != null &&
                      recipe.notes!.trim().isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text('NOTES', style: AppTypography.microLabel(context)),
                    const SizedBox(height: AppSpacing.sm),
                    HairlineCard(
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(recipe.notes!, style: textTheme.bodyLarge),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

enum _RecipeMenuAction { duplicate, delete }
