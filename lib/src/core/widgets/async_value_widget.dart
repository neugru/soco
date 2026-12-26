import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/error_state_view.dart';

/// Exhaustively renders a Riverpod [AsyncValue] across loading, error, and
/// data states without leaking raw exceptions to users.
class AsyncValueWidget<T> extends StatelessWidget {
  /// Creates an [AsyncValueWidget] for [value].
  const new({
    required this.value,
    required this.data,
    super.key,
    this.loading,
    this.errorMessage = 'Unable to load data right now.',
    this.onRetry,
  });

  /// The asynchronous state to render.
  final AsyncValue<T> value;

  /// Builder invoked when data is available.
  final Widget Function(T data) data;

  /// Optional custom loading widget.
  final Widget? loading;

  /// Sanitized error copy shown if [value] has an error.
  final String errorMessage;

  /// Optional retry callback forwarded to [ErrorStateView].
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () =>
          loading ??
          Center(
            child: Semantics(
              label: 'Loading',
              child: const SizedBox(
                width: AppSpacing.xl,
                height: AppSpacing.xl,
                child: CircularProgressIndicator(),
              ),
            ),
          ),
      error: (error, _) =>
          ErrorStateView(message: errorMessage, onRetry: onRetry),
    );
  }
}
