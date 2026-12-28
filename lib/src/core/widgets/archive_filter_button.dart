import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';

/// AppBar toggle button for switching between active and archived-only views
/// on list screens.
class ArchiveFilterButton extends StatelessWidget {
  /// Renders an accessible 48x48dp archive view toggle.
  const new({required this.showArchived, required this.onChanged, super.key});

  /// Whether the archived-only view is currently active.
  final bool showArchived;

  /// Invoked with the toggled value when activated.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return IconButton(
      isSelected: showArchived,
      onPressed: () => onChanged(!showArchived),
      tooltip: showArchived ? 'Show active' : 'Show archived',
      style:
          IconButton.styleFrom(
            minimumSize: const Size(
              AppSpacing.minTapTarget,
              AppSpacing.minTapTarget,
            ),
            backgroundColor: showArchived ? colors.accentSubtle : null,
            foregroundColor: showArchived ? colors.accent : colors.inkPrimary,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
          ).copyWith(
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.focused)) {
                return AppRadius.focusSide(colors.focusRing);
              }
              if (showArchived) {
                return AppRadius.hairlineSide(colors.accent);
              }
              return BorderSide.none;
            }),
          ),
      icon: Icon(
        showArchived ? Icons.inventory_2 : Icons.inventory_2_outlined,
        color: showArchived ? colors.accent : colors.inkPrimary,
      ),
    );
  }
}
