import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Compact Swiss hairline badge displaying the current [SyncStatus].
class SyncStatusBadge extends StatelessWidget {
  /// Creates a sync status badge.
  const new({required this.status, super.key});

  /// Status to display.
  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (label, dotColor, bgColor, borderColor) = switch (status) {
      SyncStatus.localOnly => (
        'LOCAL ONLY',
        colors.inkTertiary,
        colors.surfaceMuted,
        colors.border,
      ),
      SyncStatus.offline => (
        'OFFLINE',
        colors.warning,
        colors.warningSubtle,
        colors.warning,
      ),
      SyncStatus.syncing => (
        'SYNCING',
        colors.accent,
        colors.accentSubtle,
        colors.accent,
      ),
      SyncStatus.synced => (
        'SYNCED',
        colors.success,
        colors.successSubtle,
        colors.success,
      ),
      SyncStatus.error => (
        'SYNC ERROR',
        colors.danger,
        colors.dangerSubtle,
        colors.danger,
      ),
    };

    return Semantics(
      label: 'Sync status: $label',
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: AppRadius.pillAll,
            border: AppRadius.hairlineBorder(borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSpacing.sm,
                height: AppSpacing.sm,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.microLabel(
                  context,
                  color: colors.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
