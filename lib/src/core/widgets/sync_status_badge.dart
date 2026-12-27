import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Compact rectangular Swiss status indicator for the active [SyncStatus].
class SyncStatusBadge extends StatelessWidget {
  /// Renders a hairline-bordered status tag for [status].
  const new({required this.status, super.key});

  /// Active synchronization state to represent.
  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final (label, dotColor, bgColor, borderColor) = switch (status) {
      SyncStatus.localOnly => (
        'Local only',
        colors.inkTertiary,
        colors.surfaceMuted,
        colors.border,
      ),
      SyncStatus.offline => (
        'Offline',
        colors.warning,
        colors.warningSubtle,
        colors.warning,
      ),
      SyncStatus.syncing => (
        'Syncing',
        colors.accent,
        colors.accentSubtle,
        colors.accent,
      ),
      SyncStatus.synced => (
        'Synced',
        colors.success,
        colors.successSubtle,
        colors.success,
      ),
      SyncStatus.error => (
        'Sync error',
        colors.danger,
        colors.dangerSubtle,
        colors.danger,
      ),
    };

    return Semantics(
      label: 'Sync status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.xsAll,
          border: AppRadius.hairlineBorder(borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(color: colors.inkPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
