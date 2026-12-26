import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/domain/units.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/presentation/beans_providers.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';
import 'package:soco/src/features/recipes/presentation/recipes_providers.dart';

/// Primary Recipes list screen with search, bean and favorites filters, and
/// compact scannable Swiss recipe cards.
class RecipesListScreen extends ConsumerStatefulWidget {
  /// Creates the recipes list screen.
  const new({super.key});

  @override
  ConsumerState<RecipesListScreen> createState() => _RecipesListScreenState();
}

class _RecipesListScreenState extends ConsumerState<RecipesListScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _favoritesOnly = false;
  String? _beanIdFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(RecipeDetail detail) {
    if (_favoritesOnly && !detail.recipe.favorite) return false;
    if (_beanIdFilter != null && detail.recipe.beanId != _beanIdFilter) {
      return false;
    }

    final needle = _query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    final haystack = [
      detail.recipe.title,
      detail.recipe.notes ?? '',
      detail.bean?.roaster ?? '',
      detail.bean?.name ?? '',
      for (final eq in detail.equipmentDetails) eq.equipment?.name ?? '',
    ].join(' ').toLowerCase();
    return haystack.contains(needle);
  }

  @override
  Widget build(BuildContext context) {
    final recipesAsync = ref.watch(recipeDetailsListProvider);
    final beansAsync = ref.watch(beansListProvider(includeArchived: true));
    final beans = beansAsync.asData?.value ?? const <Bean>[];
    final resolvedBeanFilter = beans.any((b) => b.id == _beanIdFilter)
        ? _beanIdFilter
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [
          const Center(child: SyncStatusBadge(status: SyncStatus.localOnly)),
          const SizedBox(width: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              onPressed: () => context.go('/recipes/new'),
              tooltip: 'New recipe',
              icon: const Icon(Icons.add),
            ),
          ),
        ],
      ),
      body: PageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search recipes, beans, equipment...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                      ),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      key: ValueKey(
                        'recipes-bean-filter-${resolvedBeanFilter ?? 'all'}',
                      ),
                      initialValue: resolvedBeanFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.md,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          child: Text(
                            'All beans',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        for (final bean in beans)
                          DropdownMenuItem<String?>(
                            value: bean.id,
                            child: Text(
                              bean.displayLabel,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: beans.isEmpty
                          ? null
                          : (val) => setState(() => _beanIdFilter = val),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _FavoritesFilterButton(
                    selected: _favoritesOnly,
                    onChanged: (value) =>
                        setState(() => _favoritesOnly = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: AsyncValueWidget<List<RecipeDetail>>(
                value: recipesAsync,
                errorMessage: 'Unable to load recipes.',
                onRetry: () => ref.invalidate(recipeDetailsListProvider),
                data: (recipes) {
                  final filtered = recipes.where(_matches).toList();
                  if (filtered.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.menu_book_outlined,
                      title: recipes.isEmpty
                          ? 'No recipes yet'
                          : 'No matching recipes',
                      subtitle: recipes.isEmpty
                          ? 'Dial in your espresso and filter recipes with '
                                'exact dose, yield, time, and custom equipment '
                                'settings.'
                          : 'Clear or adjust your filters to see other '
                                'recipes.',
                      actionLabel: recipes.isEmpty ? 'Create Recipe' : null,
                      onAction: recipes.isEmpty
                          ? () => context.go('/recipes/new')
                          : null,
                    );
                  }

                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final detail = filtered[index];
                      return _RecipeSummaryCard(
                        detail: detail,
                        onTap: () => context.go('/recipes/${detail.recipe.id}'),
                        onToggleFavorite: () => ref
                            .read(recipeRepositoryProvider)
                            .toggleFavorite(
                              detail.recipe.id,
                              favorite: !detail.recipe.favorite,
                            ),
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

class _RecipeSummaryCard extends StatelessWidget {
  const new({
    required this.detail,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final RecipeDetail detail;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final recipe = detail.recipe;
    final ratio = Units.formatRatioOrDash(recipe.doseG, recipe.yieldG);
    final dose = Units.formatGramsOrDash(recipe.doseG);
    final yieldText = Units.formatGramsOrDash(recipe.yieldG);
    final time = Units.formatSecondsOrDash(recipe.targetTimeS);

    return HairlineCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.title, style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      detail.bean?.displayLabel ?? 'No bean linked',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleFavorite,
                tooltip: recipe.favorite
                    ? 'Remove from favorites'
                    : 'Mark as favorite',
                icon: Icon(
                  recipe.favorite ? Icons.star : Icons.star_outline,
                  color: recipe.favorite ? colors.accent : colors.inkTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$dose → $yieldText',
                style: AppTypography.metricMedium(context),
              ),
              Text(
                ratio,
                style: AppTypography.metricMedium(
                  context,
                  color: colors.accent,
                ),
              ),
              Text(time, style: AppTypography.metricMedium(context)),
              if (detail.equipmentDetails.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in detail.equipmentDetails)
                      if (item.equipment != null)
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: Tooltip(
                            message: item.equipment!.name,
                            child: Icon(
                              item.equipment!.type.icon,
                              size: 18,
                              color: colors.inkSecondary,
                            ),
                          ),
                        ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FavoritesFilterButton extends StatelessWidget {
  const new({required this.selected, required this.onChanged});

  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final foreground = selected ? colors.accent : colors.inkSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: Tooltip(
        message: selected ? 'Show all recipes' : 'Show favorites only',
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTapTarget,
            minHeight: AppSpacing.minTapTarget,
          ),
          child: Material(
            color: selected ? colors.accentSubtle : colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.smAll,
              side: AppRadius.hairlineSide(
                selected ? colors.accent : colors.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onChanged(!selected),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? Icons.star : Icons.star_outline,
                      size: 18,
                      color: foreground,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Favorites',
                      style: textTheme.labelMedium?.copyWith(color: foreground),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
