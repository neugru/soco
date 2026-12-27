import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/app_colors.dart';

/// Swiss typographic scale with tabular figures for precision barista metrics.
///
/// Uses the platform Neo-Grotesk system sans-serif stack (`SF Pro`,
/// `Cantarell`, `Roboto`, `Segoe UI`) with `FontFeature.tabularFigures()` on
/// numerical readouts to stay crisp and offline-native without bundling webfont
/// payloads. [microLabel] is reserved strictly for short fixed instrument
/// headers (e.g. `DOSE`, `YIELD`), never dynamic user-entered names.
abstract final class AppTypography {
  /// Font feature list enforcing fixed-width aligned numerals.
  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  /// Builds the Material [TextTheme] tailored to [colors].
  static TextTheme textTheme(AppColorTokens colors) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        height: 1.15,
        color: colors.inkPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.2,
        color: colors.inkPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.25,
        color: colors.inkPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.3,
        color: colors.inkPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
        color: colors.inkPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.35,
        color: colors.inkPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: colors.inkPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: colors.inkSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: colors.inkTertiary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.2,
        color: colors.inkPrimary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        height: 1.2,
        color: colors.inkSecondary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
        height: 1.2,
        color: colors.inkTertiary,
      ),
    );
  }

  /// Uppercase tracked micro-label style for Swiss metric and section headers.
  static TextStyle microLabel(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.1,
      height: 1.2,
      color: color ?? colors.inkTertiary,
    );
  }

  /// Large tabular numeral style for prominent recipe Bento metrics.
  static TextStyle metricLarge(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      height: 1.15,
      fontFeatures: tabularFeatures,
      color: color ?? colors.inkPrimary,
    );
  }

  /// Medium tabular numeral style for setting values and list metric rows.
  static TextStyle metricMedium(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      height: 1.3,
      fontFeatures: tabularFeatures,
      color: color ?? colors.inkPrimary,
    );
  }

  /// Compact tabular numeral style for inline counts and timestamps.
  static TextStyle metricSmall(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      height: 1.25,
      fontFeatures: tabularFeatures,
      color: color ?? colors.inkSecondary,
    );
  }
}
