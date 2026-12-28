import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Hairline-bordered Swiss container with zero drop shadow.
class HairlineCard extends StatelessWidget {
  /// Renders [child] inside a 1px hairline panel; becomes focusable when
  /// [onTap] is provided.
  const new({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  /// Content rendered inside the card.
  final Widget child;

  /// Internal inset around [child].
  final EdgeInsetsGeometry padding;

  /// Optional surface background override (defaults to `colors.surface`).
  final Color? backgroundColor;

  /// Optional border color override (defaults to `colors.border`).
  final Color? borderColor;

  /// Optional tap callback enabling hover, pointer, and keyboard focus states.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bg = backgroundColor ?? colors.surface;
    final border = borderColor ?? colors.border;

    if (onTap == null) {
      return Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: AppRadius.hairlineSide(border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      );
    }

    return _InteractiveHairlineCard(
      backgroundColor: bg,
      borderColor: border,
      padding: padding,
      onTap: onTap!,
      child: child,
    );
  }
}

class _InteractiveHairlineCard extends StatefulWidget {
  const new({
    required this.backgroundColor,
    required this.borderColor,
    required this.padding,
    required this.onTap,
    required this.child,
  });

  final Color backgroundColor;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_InteractiveHairlineCard> createState() =>
      _InteractiveHairlineCardState();
}

class _InteractiveHairlineCardState extends State<_InteractiveHairlineCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final side = _focused
        ? AppRadius.focusSide(colors.focusRing)
        : AppRadius.hairlineSide(widget.borderColor);

    return Material(
      color: widget.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll, side: side),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        hoverColor: colors.hoverOverlay,
        onFocusChange: (focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
  }
}
