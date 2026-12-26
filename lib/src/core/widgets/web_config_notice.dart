import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/config/app_config.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Displays a graceful configuration notice on Web when Supabase credentials
/// are not provided via `--dart-define-from-file`.
class WebConfigNotice extends StatelessWidget {
  /// Creates a Web cloud-configuration notice banner.
  const new({super.key, this.forceVisible = false});

  /// Forces rendering in tests regardless of [kIsWeb].
  final bool forceVisible;

  @override
  Widget build(BuildContext context) {
    final shouldShow =
        forceVisible || (kIsWeb && !AppConfig.isSupabaseConfigured);
    if (!shouldShow) {
      return const SizedBox.shrink();
    }

    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.warningSubtle,
        border: Border(bottom: AppRadius.hairlineSide(colors.warning)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: colors.warning),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Cloud sync is not configured for this Web build. '
              'Changes stay in this browser session only.',
              style: textTheme.bodySmall?.copyWith(color: colors.inkPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
