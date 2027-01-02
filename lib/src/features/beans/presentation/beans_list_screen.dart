import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/units.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/domain/roast_level.dart';
import 'package:soco/src/features/beans/presentation/beans_providers.dart';
import 'package:soco/src/features/beans/presentation/widgets/roast_level_widgets.dart';

/// Separate Beans list screen with instant search and active/archived toggle.
class BeansListScreen extends ConsumerStatefulWidget {
  /// Creates the beans list screen.
  const new({super.key});

  @override
  ConsumerState<BeansListScreen> createState() => _BeansListScreenState();
}

class _BeansListScreenState extends ConsumerState<BeansListScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _showArchived = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesQuery(Bean bean) {
    final needle = _query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    final parsedRoast = RoastLevel.tryParse(bean.roastLevel);
    final haystack = [
      bean.roaster,
      bean.name,
      bean.origin ?? '',
      bean.process ?? '',
      bean.roastLevel ?? '',
      parsedRoast?.label ?? '',
      bean.notes ?? '',
    ].join(' ').toLowerCase();
    return haystack.contains(needle);
  }

  @override
  Widget build(BuildContext context) {
    final beansAsync = ref.watch(
      beansListProvider(includeArchived: _showArchived),
    );
    final showDetails = ref.watch(beansCardDetailedControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_showArchived ? 'Archived beans' : 'Beans'),
        actions: [
          ArchiveFilterButton(
            showArchived: _showArchived,
            onChanged: (value) => setState(() => _showArchived = value),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              onPressed: () => context.go('/beans/new'),
              tooltip: 'Add bean',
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
                hintText: 'Search roaster, bean, origin, process...',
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
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: AsyncValueWidget<List<Bean>>(
                value: beansAsync,
                loadingLabel: 'Loading beans...',
                errorMessage: 'Unable to load beans.',
                onRetry: () => ref.invalidate(
                  beansListProvider(includeArchived: _showArchived),
                ),
                data: (beans) {
                  final scoped = _showArchived
                      ? beans.where((b) => b.archived).toList()
                      : beans;
                  final filtered = scoped.where(_matchesQuery).toList();
                  if (filtered.isEmpty) {
                    if (_showArchived) {
                      return EmptyStateView(
                        icon: scoped.isEmpty
                            ? Icons.inventory_2_outlined
                            : Icons.grain_outlined,
                        title: scoped.isEmpty
                            ? 'No archived beans'
                            : 'No matching archived beans',
                        subtitle: scoped.isEmpty
                            ? 'Archived beans will appear here.'
                            : 'Try a different search term.',
                        actionLabel: scoped.isEmpty ? 'Show active' : null,
                        onAction: scoped.isEmpty
                            ? () => setState(() => _showArchived = false)
                            : null,
                      );
                    }

                    return EmptyStateView(
                      icon: Icons.grain_outlined,
                      title: scoped.isEmpty
                          ? 'No beans yet'
                          : 'No matching beans',
                      subtitle: scoped.isEmpty
                          ? 'Track roasters, origins, roast dates, and bag '
                                'weights to reuse across your recipes.'
                          : 'Try a different search term.',
                      actionLabel: scoped.isEmpty ? 'Add bean' : null,
                      onAction: scoped.isEmpty
                          ? () => context.go('/beans/new')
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
                            final bean = filtered[index];
                            return _BeanCard(
                              bean: bean,
                              showDetails: showDetails,
                              onTap: () => context.go('/beans/${bean.id}'),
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
                                  child: _BeanCard(
                                    bean: left,
                                    showDetails: showDetails,
                                    onTap: () =>
                                        context.go('/beans/${left.id}'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: right == null
                                      ? const SizedBox.shrink()
                                      : _BeanCard(
                                          bean: right,
                                          showDetails: showDetails,
                                          onTap: () =>
                                              context.go('/beans/${right.id}'),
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

class _BeanCard extends StatelessWidget {
  const new({
    required this.bean,
    required this.showDetails,
    required this.onTap,
  });

  final Bean bean;
  final bool showDetails;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final dateFmt = DateFormat.yMMMd();
    final originProcess = <String>[
      if (bean.origin != null && bean.origin!.trim().isNotEmpty) bean.origin!,
      if (bean.process != null && bean.process!.trim().isNotEmpty)
        bean.process!,
    ];
    final parsedRoast = RoastLevel.tryParse(bean.roastLevel);
    final rawRoast = bean.roastLevel?.trim();
    final hasLegacyRoast =
        parsedRoast == null && rawRoast != null && rawRoast.isNotEmpty;
    final weight = Units.formatBagWeight(bean.weightG);
    final hasDetails =
        showDetails &&
        (originProcess.isNotEmpty ||
            parsedRoast != null ||
            hasLegacyRoast ||
            weight != null ||
            bean.roastDate != null);

    return HairlineCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bean.roaster,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.accent,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(bean.name, style: textTheme.titleMedium),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right, color: colors.inkTertiary),
            ],
          ),
          if (hasDetails) ...[
            if (parsedRoast != null ||
                originProcess.isNotEmpty ||
                hasLegacyRoast) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (parsedRoast != null)
                    RoastLevelIndicator(level: parsedRoast),
                  if (originProcess.isNotEmpty || hasLegacyRoast)
                    Text(
                      [
                        ...originProcess,
                        if (hasLegacyRoast) rawRoast,
                      ].join(' · '),
                      style: textTheme.bodyMedium,
                    ),
                ],
              ),
            ],
            if (weight != null || bean.roastDate != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (weight != null)
                    Text(weight, style: AppTypography.metricSmall(context)),
                  if (bean.roastDate != null)
                    Text(
                      'Roasted '
                      '${dateFmt.format(bean.roastDate!.toLocal())}',
                      style: AppTypography.metricSmall(context),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
