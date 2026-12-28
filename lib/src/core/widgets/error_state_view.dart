import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Displays a sanitized, user-friendly error state without raw stack traces.
class ErrorStateView extends StatelessWidget {
  /// Creates an error state widget with optional retry action.
  const new({
    required this.message,
    super.key,
    this.title = 'Something went wrong',
    this.onRetry,
  });

  /// Short heading describing the failure.
  final String title;

  /// Human-readable description of what happened.
  final String message;

  /// Optional retry callback.
  final VoidCallback? onRetry;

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
                          color: colors.dangerSubtle,
                          borderRadius: AppRadius.mdAll,
                          border: AppRadius.hairlineBorder(colors.danger),
                        ),
                        child: Icon(Icons.error_outline, color: colors.danger),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        title,
                        style: textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        message,
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      if (onRetry != null) ...[
                        const SizedBox(height: AppSpacing.xl),
                        OutlinedButton.icon(
                          onPressed: onRetry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again'),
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
