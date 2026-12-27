import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/app_colors.dart';
import 'package:soco/src/core/theme/app_radius.dart';
import 'package:soco/src/core/theme/app_spacing.dart';
import 'package:soco/src/core/theme/app_typography.dart';

/// Builds soco's light and dark [ThemeData] using design system tokens.
abstract final class AppTheme {
  /// Crisp Swiss light theme.
  static ThemeData light() => _build(Brightness.light, AppColorTokens.light);

  /// Anodized graphite dark theme.
  static ThemeData dark() => _build(Brightness.dark, AppColorTokens.dark);

  /// Edge-to-edge system bar icon/background styling matching [brightness] on
  /// Android and iOS, even when the user overrides the OS theme in Settings.
  static SystemUiOverlayStyle systemOverlayStyleFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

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
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      hoverColor: colors.hoverOverlay,
      highlightColor: colors.hoverOverlay,
      focusColor: colors.focusRing.withValues(alpha: 0.16),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accent,
        selectionColor: colors.accentSubtle,
        selectionHandleColor: colors.accent,
      ),
      scrollbarTheme: ScrollbarThemeData(
        radius: Radius.zero,
        thickness: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return AppSpacing.sm;
          }
          return AppSpacing.xs;
        }),
        crossAxisMargin: AppSpacing.xxs,
        mainAxisMargin: AppSpacing.xs,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.dragged) ||
              states.contains(WidgetState.hovered)) {
            return colors.borderStrong.withValues(alpha: 0.72);
          }
          return colors.inkTertiary.withValues(alpha: 0.48);
        }),
        trackColor: WidgetStatePropertyAll(colors.surfaceMuted),
        trackBorderColor: WidgetStatePropertyAll(colors.border),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accent,
        strokeWidth: AppSpacing.xxs,
        circularTrackColor: colors.border,
        linearTrackColor: colors.surfaceMuted,
        linearMinHeight: AppSpacing.xxs,
      ),
      tooltipTheme: TooltipThemeData(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.xl + AppSpacing.xs,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: colors.inkPrimary,
          borderRadius: AppRadius.smAll,
        ),
        textStyle: textTheme.labelMedium?.copyWith(color: colors.surface),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: AppSpacing.minTapTarget,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        iconColor: colors.inkSecondary,
        textColor: colors.inkPrimary,
        selectedColor: colors.accent,
        selectedTileColor: colors.accentSubtle,
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          color: colors.inkSecondary,
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          side: WidgetStatePropertyAll(AppRadius.hairlineSide(colors.border)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          ),
        ),
      ),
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
        systemOverlayStyle: systemOverlayStyleFor(brightness),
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
      datePickerTheme: DatePickerThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: colors.surface,
        dividerColor: colors.border,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: AppRadius.hairlineSide(colors.border),
        ),
        headerBackgroundColor: colors.surface,
        headerForegroundColor: colors.inkPrimary,
        subHeaderForegroundColor: colors.inkSecondary,
        headerHelpStyle: textTheme.labelSmall?.copyWith(
          color: colors.inkTertiary,
        ),
        headerHeadlineStyle: textTheme.headlineSmall?.copyWith(
          fontFeatures: AppTypography.tabularFeatures,
        ),
        weekdayStyle: textTheme.labelMedium?.copyWith(
          color: colors.inkTertiary,
          fontFeatures: AppTypography.tabularFeatures,
        ),
        dayStyle: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          fontFeatures: AppTypography.tabularFeatures,
        ),
        yearStyle: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          fontFeatures: AppTypography.tabularFeatures,
        ),
        dayShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        ),
        yearShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.inkTertiary;
          }
          if (states.contains(WidgetState.selected)) {
            return colors.onAccent;
          }
          return colors.inkPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.accent;
          }
          return null;
        }),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.onAccent;
          }
          return colors.accent;
        }),
        todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.accent;
          }
          return Colors.transparent;
        }),
        todayBorder: AppRadius.hairlineSide(colors.accent),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.inkTertiary;
          }
          if (states.contains(WidgetState.selected)) {
            return colors.onAccent;
          }
          return colors.inkPrimary;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.accent;
          }
          return null;
        }),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: colors.inkSecondary,
          splashFactory: NoSplash.splashFactory,
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: colors.accent,
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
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
              splashFactory: NoSplash.splashFactory,
            ).copyWith(
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.focused)) {
                  return AppRadius.focusSide(colors.borderStrong);
                }
                return BorderSide.none;
              }),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              elevation: 0,
              minimumSize: minTarget,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
              foregroundColor: colors.inkPrimary,
              side: AppRadius.hairlineSide(colors.controlBorder),
              textStyle: textTheme.labelLarge,
              splashFactory: NoSplash.splashFactory,
            ).copyWith(
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.focused)) {
                  return AppRadius.focusSide(colors.focusRing);
                }
                if (states.contains(WidgetState.disabled)) {
                  return AppRadius.hairlineSide(colors.border);
                }
                return AppRadius.hairlineSide(colors.controlBorder);
              }),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              minimumSize: minTarget,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
              foregroundColor: colors.inkPrimary,
              textStyle: textTheme.labelLarge,
              splashFactory: NoSplash.splashFactory,
            ).copyWith(
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.focused)) {
                  return AppRadius.focusSide(colors.focusRing);
                }
                return BorderSide.none;
              }),
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style:
            IconButton.styleFrom(
              minimumSize: minTarget,
              foregroundColor: colors.inkPrimary,
              splashFactory: NoSplash.splashFactory,
            ).copyWith(
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.focused)) {
                  return AppRadius.focusSide(colors.focusRing);
                }
                return BorderSide.none;
              }),
            ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style:
            SegmentedButton.styleFrom(
              elevation: 0,
              minimumSize: minTarget,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              backgroundColor: colors.surface,
              foregroundColor: colors.inkSecondary,
              selectedBackgroundColor: colors.accentSubtle,
              selectedForegroundColor: colors.accent,
              disabledBackgroundColor: colors.surfaceMuted,
              disabledForegroundColor: colors.inkTertiary,
              side: AppRadius.hairlineSide(colors.controlBorder),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
              textStyle: textTheme.labelMedium,
              splashFactory: NoSplash.splashFactory,
            ).copyWith(
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.focused)) {
                  return AppRadius.focusSide(colors.focusRing);
                }
                return AppRadius.hairlineSide(colors.controlBorder);
              }),
              iconColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled)) {
                  return colors.inkTertiary;
                }
                if (states.contains(WidgetState.selected)) {
                  return colors.accent;
                }
                return colors.inkSecondary;
              }),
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
          if (states.contains(WidgetState.focused)) {
            return AppRadius.focusSide(colors.focusRing);
          }
          if (states.contains(WidgetState.selected)) {
            return AppRadius.hairlineSide(colors.accent);
          }
          return AppRadius.hairlineSide(colors.controlBorder);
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
          borderSide: AppRadius.hairlineSide(colors.controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: AppRadius.hairlineSide(colors.controlBorder),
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
        indicatorShape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return colors.focusRing.withValues(alpha: 0.16);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return colors.hoverOverlay;
          }
          return Colors.transparent;
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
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
            letterSpacing: 0,
            overflow: TextOverflow.ellipsis,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        elevation: 0,
        backgroundColor: colors.surface,
        indicatorColor: colors.accentSubtle,
        indicatorShape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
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
