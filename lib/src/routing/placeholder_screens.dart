import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/widgets/widgets.dart';

/// Temporary Phase 2 placeholder screen replaced by full feature screens in
/// Phase 5.
class RoutePlaceholderScreen extends StatelessWidget {
  /// Creates a placeholder view for [title].
  const new({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
    this.showSyncBadge = false,
  });

  /// AppBar and section title.
  final String title;

  /// Descriptive copy for the route.
  final String subtitle;

  /// Icon shown in the empty state panel.
  final IconData icon;

  /// Whether to render the compact sync status badge in the app bar.
  final bool showSyncBadge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (showSyncBadge)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SyncStatusBadge(status: SyncStatus.localOnly),
              ),
            ),
        ],
      ),
      body: PageContainer(
        child: EmptyStateView(icon: icon, title: title, subtitle: subtitle),
      ),
    );
  }
}
