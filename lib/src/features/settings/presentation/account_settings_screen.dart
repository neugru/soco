import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/config/app_config.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

/// Account and synchronization status screen degrading gracefully into
/// local-only mode when signed out or when Supabase is unconfigured.
class AccountSettingsScreen extends StatelessWidget {
  /// Creates an [AccountSettingsScreen].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final configured = AppConfig.isSupabaseConfigured;

    return Scaffold(
      appBar: AppBar(title: const Text('Account & Sync')),
      body: SingleChildScrollView(
        child: PageContainer(
          maxWidth: 640,
          child: HairlineCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SyncStatusBadge(status: SyncStatus.localOnly),
                const SizedBox(height: AppSpacing.lg),
                Text('Local-only mode', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  configured
                      ? 'You are currently using Soco locally without signing '
                            'in. Cloud sync will become available once '
                            'authentication is enabled.'
                      : 'Supabase cloud credentials are not configured in this '
                            'build. Your equipment, beans, and recipes stay '
                            'offline on your device, and you can export JSON '
                            'backups anytime.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.go('/auth/sign-in'),
                      child: const Text('Sign In'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/auth/sign-up'),
                      child: const Text('Create Account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
