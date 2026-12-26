import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';

/// A Swiss / Industrial Minimal hairline-bordered container with zero shadow.
class HairlineCard extends StatelessWidget {
  /// Creates a hairline-bordered card panel.
  const new({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  /// Panel body widget.
  final Widget child;

  /// Internal padding around [child].
  final EdgeInsetsGeometry padding;

  /// Optional surface background override (defaults to `colors.surface`).
  final Color? backgroundColor;

  /// Optional border color override (defaults to `colors.border`).
  final Color? borderColor;

  /// Optional tap callback enabling hover and ink feedback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bg = backgroundColor ?? colors.surface;
    final border = borderColor ?? colors.border;

    final decoration = BoxDecoration(
      color: bg,
      borderRadius: AppRadius.mdAll,
      border: AppRadius.hairlineBorder(border),
    );

    if (onTap == null) {
      return Container(decoration: decoration, padding: padding, child: child);
    }

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: AppRadius.hairlineSide(border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: colors.hoverOverlay,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
