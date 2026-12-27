import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/config/app_config.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

// TODO(phase-7): Replace placeholder auth views with Supabase auth forms.

/// Guest-safe placeholder view for `/auth/*` routes prior to Supabase cloud
/// auth integration.
class AuthPlaceholderScreen extends StatelessWidget {
  /// Renders an honest "coming soon" status card for [title].
  const new({required this.title, required this.description, super.key});

  /// Screen title (e.g. Sign in, Create account, Reset password).
  final String title;

  /// Context copy explaining the planned cloud action.
  final String description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final configured = AppConfig.isSupabaseConfigured;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        child: PageContainer(
          maxWidth: 560,
          child: HairlineCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SyncStatusBadge(status: SyncStatus.localOnly),
                const SizedBox(height: AppSpacing.lg),
                Text('$title (coming soon)', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(description, style: textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  configured
                      ? 'Cloud account authentication is coming soon in a '
                            'subsequent release.'
                      : 'Supabase cloud credentials are not configured. '
                            'soco runs offline in local-only guest mode so you '
                            'can manage equipment, beans, and recipes without '
                            'an account.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton(
                      onPressed: () => context.go('/recipes'),
                      child: const Text('Continue locally'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/settings/account'),
                      child: const Text('Account status'),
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
