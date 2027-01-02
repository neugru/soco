import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/presentation/beans_providers.dart';

/// Appearance and per-page display settings screen grouping global theme
/// controls separately from page-specific card layout options.
class AppearanceSettingsScreen extends ConsumerWidget {
  /// Creates the [AppearanceSettingsScreen].
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final beansDetailed = ref.watch(beansCardDetailedControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: SingleChildScrollView(
        child: PageContainer(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('THEME', style: AppTypography.microLabel(context)),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme mode', style: textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compact =
                            constraints.maxWidth < 360 ||
                            MediaQuery.textScalerOf(context).scale(14) >= 18;
                        return SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          expandedInsets: EdgeInsets.zero,
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: const Text(
                                'System',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              icon: compact
                                  ? null
                                  : const Icon(Icons.brightness_auto_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: const Text(
                                'Light',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              icon: compact
                                  ? null
                                  : const Icon(Icons.light_mode_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: const Text(
                                'Dark',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              icon: compact
                                  ? null
                                  : const Icon(Icons.dark_mode_outlined),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (selection) {
                            ref
                                .read(themeModeControllerProvider.notifier)
                                .select(selection.first);
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('BEANS', style: AppTypography.microLabel(context)),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                padding: EdgeInsets.zero,
                child: SwitchListTile(
                  title: const Text('Compact cards'),
                  value: !beansDetailed,
                  onChanged: (compact) => ref
                      .read(beansCardDetailedControllerProvider.notifier)
                      .setDetailed(detailed: !compact),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
