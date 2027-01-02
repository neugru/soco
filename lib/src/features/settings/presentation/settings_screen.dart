import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

/// Top-level Settings hub where every row navigates to a dedicated sub-page.
class SettingsScreen extends ConsumerWidget {
  /// Creates the [SettingsScreen].
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncStatus = ref.watch(syncStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        child: PageContainer(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PREFERENCES', style: AppTypography.microLabel(context)),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Appearance'),
                  subtitle: const Text('Theme mode, card layout'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/settings/appearance'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('DATA & BACKUP', style: AppTypography.microLabel(context)),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.storage_outlined),
                  title: const Text('Data & backup'),
                  subtitle: const Text('Export, import, local storage'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/settings/data'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'ACCOUNT & PRIVACY',
                style: AppTypography.microLabel(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.sync_outlined),
                      title: const Text('Account & sync'),
                      subtitle: Text(
                        syncStatus == SyncStatus.localOnly
                            ? 'Local-only mode'
                            : 'Cloud sync enabled',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SyncStatusBadge(status: syncStatus),
                          const SizedBox(width: AppSpacing.xs),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () => context.go('/settings/account'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy policy & Impressum'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go('/settings/privacy'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
