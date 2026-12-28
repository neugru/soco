import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/units.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';

/// Prominent 4-tile Swiss Bento grid displaying permanent recipe core metrics
/// (`DOSE`, `YIELD`, `RATIO`, `TARGET TIME`) with tabular figures.
class RecipeBentoMetrics extends StatelessWidget {
  /// Creates a [RecipeBentoMetrics] grid for [recipe].
  const new({required this.recipe, super.key});

  /// Recipe whose core metrics are displayed.
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final tiles = [
      _MetricTileData(
        label: 'DOSE',
        value: Units.formatGramsOrDash(recipe.doseG),
      ),
      _MetricTileData(
        label: 'YIELD',
        value: Units.formatGramsOrDash(recipe.yieldG),
      ),
      _MetricTileData(
        label: 'RATIO',
        value: Units.formatRatioOrDash(recipe.doseG, recipe.yieldG),
        highlight: Units.calculateRatio(recipe.doseG, recipe.yieldG) != null,
      ),
      _MetricTileData(
        label: 'TARGET TIME',
        value: Units.formatSecondsOrDash(recipe.targetTimeS),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        const gap = AppSpacing.md;
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: tileWidth,
                child: HairlineCard(
                  backgroundColor: tile.highlight
                      ? colors.accentSubtle
                      : colors.surface,
                  borderColor: tile.highlight ? colors.accent : colors.border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tile.label,
                        style: AppTypography.microLabel(
                          context,
                          color: tile.highlight
                              ? colors.accent
                              : colors.inkTertiary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        tile.value,
                        style: AppTypography.metricLarge(
                          context,
                          color: tile.highlight
                              ? colors.accent
                              : colors.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MetricTileData {
  const new({required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;
}
