import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/config/app_config.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

/// Account and synchronization status screen degrading gracefully into
/// local-only mode when signed out or when Supabase is unconfigured.
class AccountSettingsScreen extends ConsumerWidget {
  /// Renders account sync state and local-mode details.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final configured = AppConfig.isSupabaseConfigured;
    final syncStatus = ref.watch(syncStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Account & sync')),
      body: SingleChildScrollView(
        child: PageContainer(
          maxWidth: 640,
          child: HairlineCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SyncStatusBadge(status: syncStatus),
                const SizedBox(height: AppSpacing.lg),
                Text('Local-only mode', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  configured
                      ? 'You are currently using soco locally without signing '
                            'in. Cloud sync will become available once '
                            'authentication is enabled.'
                      : 'Supabase cloud credentials are not configured in this '
                            'build. Your equipment, beans, and recipes stay '
                            'offline on your device, and you can export JSON '
                            'backups anytime.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                // TODO(phase-7): Wire Supabase email/password sign-in and
                // sign-up flows once cloud auth is implemented.
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.go('/auth/sign-in'),
                      child: const Text('Sign in (coming soon)'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/auth/sign-up'),
                      child: const Text('Create account (coming soon)'),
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
