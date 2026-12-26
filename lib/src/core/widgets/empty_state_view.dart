import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Displays a clean empty state with icon, title, subtitle, and optional CTA.
class EmptyStateView extends StatelessWidget {
  /// Creates an empty state placeholder view.
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
    this.actionLabel,
    this.onAction,
  });

  /// Icon representing the empty collection.
  final IconData icon;

  /// Short primary message.
  final String title;

  /// Supporting explanation text.
  final String subtitle;

  /// Optional call-to-action button label.
  final String? actionLabel;

  /// Optional call-to-action button callback.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : 0.0;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: AppSpacing.xxxl,
                        height: AppSpacing.xxxl,
                        decoration: BoxDecoration(
                          color: colors.surfaceMuted,
                          borderRadius: AppRadius.mdAll,
                          border: AppRadius.hairlineBorder(colors.border),
                        ),
                        child: Icon(icon, color: colors.inkSecondary),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        title,
                        style: textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        subtitle,
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      if (actionLabel != null && onAction != null) ...[
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton(
                          onPressed: onAction,
                          child: Text(actionLabel!),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
