import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Constrains page content to [AppSpacing.maxContentWidth] with [SafeArea].
class PageContainer extends StatelessWidget {
  /// Creates a centered responsive page container.
  const new({
    required this.child,
    super.key,
    this.padding,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  /// Content placed inside the constrained width.
  final Widget child;

  /// Optional padding override (defaults to [AppSpacing.pagePadding]).
  final EdgeInsetsGeometry? padding;

  /// Maximum content width on wide viewports.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: padding ?? AppSpacing.pagePadding(context),
            child: child,
          ),
        ),
      ),
    );
  }
}
