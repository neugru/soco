import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/web_config_notice.dart';

/// Primary navigation destinations for the 4 core tabs in Soco.
enum SocoNavTab {
  /// Recipes library tab.
  recipes('Recipes', Icons.menu_book_outlined, Icons.menu_book),

  /// Equipment & custom settings tab.
  equipment('Equipment', Icons.coffee_maker_outlined, Icons.coffee_maker),

  /// Coffee beans library tab.
  beans('Beans', Icons.grain_outlined, Icons.grain),

  /// Settings & data ownership tab.
  settings('Settings', Icons.tune_outlined, Icons.tune);

  new(this.label, this.icon, this.selectedIcon);

  /// User-facing tab label.
  final String label;

  /// Unselected tab icon.
  final IconData icon;

  /// Selected tab icon.
  final IconData selectedIcon;
}

/// Responsive shell switching between a bottom [NavigationBar] on narrow
/// screens (< 720px) and a side [NavigationRail] + centered content on wide
/// screens (>= 720px).
class AppShellScaffold extends StatelessWidget {
  /// Creates the responsive application navigation shell.
  const new({required this.navigationShell, super.key});

  /// Active stateful shell managed by `go_router`.
  final StatefulNavigationShell navigationShell;

  void _onSelectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isWide = AppSpacing.isWide(context);

    if (isWide) {
      return Scaffold(
        body: Column(
          children: [
            const WebConfigNotice(),
            Expanded(
              child: Row(
                children: [
                  SafeArea(
                    right: false,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: NavigationRail(
                                selectedIndex: navigationShell.currentIndex,
                                onDestinationSelected: _onSelectTab,
                                labelType: NavigationRailLabelType.all,
                                leading: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.lg,
                                  ),
                                  child: Text(
                                    'SOCO',
                                    style: AppTypography.microLabel(
                                      context,
                                      color: colors.inkPrimary,
                                    ),
                                  ),
                                ),
                                destinations: [
                                  for (final tab in SocoNavTab.values)
                                    NavigationRailDestination(
                                      icon: Icon(tab.icon),
                                      selectedIcon: Icon(tab.selectedIcon),
                                      label: Text(tab.label),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  VerticalDivider(
                    width: AppRadius.hairline,
                    thickness: AppRadius.hairline,
                    color: colors.border,
                  ),
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          const WebConfigNotice(),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: AppRadius.hairlineSide(colors.border)),
        ),
        child: DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onSelectTab,
            destinations: [
              for (final tab in SocoNavTab.values)
                NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
