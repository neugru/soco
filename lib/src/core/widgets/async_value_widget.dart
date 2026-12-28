import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/error_state_view.dart';

/// Exhaustively renders a Riverpod [AsyncValue] across loading, error, and
/// data states without leaking raw exceptions to users.
class AsyncValueWidget<T> extends StatelessWidget {
  /// Renders [value] with sanitized error recovery and reduced-motion-safe
  /// loading feedback.
  const new({
    required this.value,
    required this.data,
    super.key,
    this.loading,
    this.loadingLabel = 'Loading...',
    this.errorMessage = 'Unable to load data right now.',
    this.onRetry,
  });

  /// Asynchronous Riverpod state to render.
  final AsyncValue<T> value;

  /// Builder invoked once [value] resolves with data.
  final Widget Function(T data) data;

  /// Optional custom loading widget overriding the default indicator.
  final Widget? loading;

  /// Visible and screen-reader label describing what is loading.
  final String loadingLabel;

  /// Sanitized error copy shown when [value] fails.
  final String errorMessage;

  /// Optional retry callback forwarded to [ErrorStateView].
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () {
        if (loading != null) return loading!;
        final colors = AppColors.of(context);
        final textTheme = Theme.of(context).textTheme;
        final reduceMotion = MediaQuery.disableAnimationsOf(context);

        return Center(
          child: Semantics(
            label: loadingLabel,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (reduceMotion)
                  Icon(
                    Icons.hourglass_empty,
                    size: AppSpacing.xl,
                    color: colors.inkSecondary,
                  )
                else
                  const SizedBox(
                    width: AppSpacing.xl,
                    height: AppSpacing.xl,
                    child: CircularProgressIndicator(),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(loadingLabel, style: textTheme.bodySmall),
              ],
            ),
          ),
        );
      },
      error: (error, _) =>
          ErrorStateView(message: errorMessage, onRetry: onRetry),
    );
  }
}
