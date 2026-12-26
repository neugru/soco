import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/app_colors.dart';
import 'package:soco/src/core/theme/app_radius.dart';
import 'package:soco/src/core/theme/app_spacing.dart';
import 'package:soco/src/core/theme/app_typography.dart';

/// Builds Soco's light and dark [ThemeData] using design system tokens.
abstract final class AppTheme {
  /// Crisp Swiss light theme.
  static ThemeData light() => _build(Brightness.light, AppColorTokens.light);

  /// Anodized graphite dark theme.
  static ThemeData dark() => _build(Brightness.dark, AppColorTokens.dark);

  static ThemeData _build(Brightness brightness, AppColorTokens colors) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.onAccent,
      primaryContainer: colors.accentSubtle,
      onPrimaryContainer: colors.accent,
      secondary: colors.inkPrimary,
      onSecondary: colors.surface,
      secondaryContainer: colors.surfaceMuted,
      onSecondaryContainer: colors.inkPrimary,
      error: colors.danger,
      onError: colors.surface,
      errorContainer: colors.dangerSubtle,
      onErrorContainer: colors.danger,
      surface: colors.surface,
      onSurface: colors.inkPrimary,
      onSurfaceVariant: colors.inkSecondary,
      outline: colors.border,
      outlineVariant: colors.border,
    );

    final textTheme = AppTypography.textTheme(colors);
    const minTarget = Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      hoverColor: colors.hoverOverlay,
      focusColor: colors.focusRing.withValues(alpha: 0.14),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: AppRadius.hairline,
        space: AppRadius.hairline,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: colors.background,
        foregroundColor: colors.inkPrimary,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(bottom: AppRadius.hairlineSide(colors.border)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        color: colors.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: AppRadius.hairlineSide(colors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: AppRadius.hairlineSide(colors.border),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: colors.surface,
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: AppRadius.hairlineSide(colors.border),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(color: colors.inkPrimary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          minimumSize: minTarget,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          minimumSize: minTarget,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
          foregroundColor: colors.inkPrimary,
          side: AppRadius.hairlineSide(colors.border),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minTarget,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
          foregroundColor: colors.inkPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: minTarget,
          foregroundColor: colors.inkPrimary,
        ),
      ),
      chipTheme: ChipThemeData(
        elevation: 0,
        pressElevation: 0,
        surfaceTintColor: Colors.transparent,
        showCheckmark: false,
        backgroundColor: colors.surface,
        selectedColor: colors.accentSubtle,
        secondarySelectedColor: colors.accentSubtle,
        disabledColor: colors.surfaceMuted,
        iconTheme: IconThemeData(color: colors.inkSecondary, size: 16),
        deleteIconColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.inkTertiary;
          }
          if (states.contains(WidgetState.selected)) {
            return colors.accent;
          }
          return colors.inkSecondary;
        }),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.inkTertiary;
            }
            if (states.contains(WidgetState.selected)) {
              return colors.accent;
            }
            return colors.inkSecondary;
          }),
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colors.accent,
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppRadius.hairlineSide(colors.accent);
          }
          return AppRadius.hairlineSide(colors.border);
        }),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.inkTertiary),
        border: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: AppRadius.hairlineSide(colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: AppRadius.hairlineSide(colors.border),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: AppRadius.hairlineSide(colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: AppRadius.focusSide(colors.borderStrong),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: AppRadius.hairlineSide(colors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: AppRadius.focusSide(colors.danger),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.accentSubtle,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? colors.accent : colors.inkSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: isSelected ? colors.accent : colors.inkSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        elevation: 0,
        backgroundColor: colors.surface,
        indicatorColor: colors.accentSubtle,
        selectedIconTheme: IconThemeData(color: colors.accent),
        unselectedIconTheme: IconThemeData(color: colors.inkSecondary),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.accent,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.inkSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inkPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.surface),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),
      extensions: [colors],
    );
  }
}
