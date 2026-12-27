import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Soco's Swiss / Industrial Minimal design system.
///
/// Full-alpha text pairs meet WCAG AA (>= 4.5:1) and interactive control
/// borders ([controlBorder]) and focus rings ([focusRing], [borderStrong])
/// meet WCAG 1.4.11 (>= 3:1) across both light and dark themes.
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  /// Defines the complete palette for one brightness mode.
  const new({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.border,
    required this.controlBorder,
    required this.borderStrong,
    required this.accent,
    required this.onAccent,
    required this.accentSubtle,
    required this.success,
    required this.successSubtle,
    required this.warning,
    required this.warningSubtle,
    required this.danger,
    required this.dangerSubtle,
    required this.hoverOverlay,
    required this.focusRing,
  });

  /// Light Swiss paper palette inspired by Braun / Fellow precision hardware.
  static const light = AppColorTokens(
    background: Color(0xFFF7F6F3),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEFEDE8),
    inkPrimary: Color(0xFF141413),
    inkSecondary: Color(0xFF4F4E4A),
    inkTertiary: Color(0xFF66645E),
    border: Color(0xFFD8D5CE),
    controlBorder: Color(0xFF85827B),
    borderStrong: Color(0xFF141413),
    accent: Color(0xFFC2410C),
    onAccent: Color(0xFFFFFFFF),
    accentSubtle: Color(0xFFFFF1EB),
    success: Color(0xFF166534),
    successSubtle: Color(0xFFECFDF3),
    warning: Color(0xFF92400E),
    warningSubtle: Color(0xFFFFFBEB),
    danger: Color(0xFFB91C1C),
    dangerSubtle: Color(0xFFFEF2F2),
    hoverOverlay: Color(0x0D141413),
    focusRing: Color(0xFFC2410C),
  );

  /// Dark anodized graphite palette for low-glare espresso bar legibility.
  static const dark = AppColorTokens(
    background: Color(0xFF111110),
    surface: Color(0xFF1A1A18),
    surfaceMuted: Color(0xFF242421),
    inkPrimary: Color(0xFFF2F0EB),
    inkSecondary: Color(0xFFB8B5AD),
    inkTertiary: Color(0xFF8F8C84),
    border: Color(0xFF2E2E2A),
    controlBorder: Color(0xFF76746C),
    borderStrong: Color(0xFFF2F0EB),
    accent: Color(0xFFF97316),
    onAccent: Color(0xFF111110),
    accentSubtle: Color(0xFF2B180D),
    success: Color(0xFF4ADE80),
    successSubtle: Color(0xFF12261A),
    warning: Color(0xFFFBBF24),
    warningSubtle: Color(0xFF2B210E),
    danger: Color(0xFFF87171),
    dangerSubtle: Color(0xFF2D1515),
    hoverOverlay: Color(0x14F2F0EB),
    focusRing: Color(0xFFF97316),
  );

  /// Page canvas background color.
  final Color background;

  /// Primary card/panel surface color.
  final Color surface;

  /// Muted secondary surface for metric wells, chips, and subtle fills.
  final Color surfaceMuted;

  /// Highest-emphasis text and primary icon color.
  final Color inkPrimary;

  /// Secondary body text and metadata label color.
  final Color inkSecondary;

  /// Muted uppercase micro-labels and secondary hints.
  final Color inkTertiary;

  /// Passive 1px hairline border for structural containers and dividers.
  final Color border;

  /// Interactive control outline meeting WCAG 1.4.11 (>= 3:1) on surfaces.
  final Color controlBorder;

  /// High-contrast border for active selections and focused controls.
  final Color borderStrong;

  /// Restrained industrial accent color (burnt orange / crema amber).
  final Color accent;

  /// High-contrast foreground rendered on top of [accent].
  final Color onAccent;

  /// Soft accent tint background for selected pills and callouts.
  final Color accentSubtle;

  /// Semantic success foreground.
  final Color success;

  /// Semantic success soft fill.
  final Color successSubtle;

  /// Semantic warning foreground.
  final Color warning;

  /// Semantic warning soft fill.
  final Color warningSubtle;

  /// Semantic danger/destructive foreground.
  final Color danger;

  /// Semantic danger/destructive soft fill.
  final Color dangerSubtle;

  /// Pointer hover overlay tint for Web and Desktop interactivity.
  final Color hoverOverlay;

  /// Keyboard focus outline color.
  final Color focusRing;

  @override
  AppColorTokens copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? border,
    Color? controlBorder,
    Color? borderStrong,
    Color? accent,
    Color? onAccent,
    Color? accentSubtle,
    Color? success,
    Color? successSubtle,
    Color? warning,
    Color? warningSubtle,
    Color? danger,
    Color? dangerSubtle,
    Color? hoverOverlay,
    Color? focusRing,
  }) {
    return AppColorTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      border: border ?? this.border,
      controlBorder: controlBorder ?? this.controlBorder,
      borderStrong: borderStrong ?? this.borderStrong,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      success: success ?? this.success,
      successSubtle: successSubtle ?? this.successSubtle,
      warning: warning ?? this.warning,
      warningSubtle: warningSubtle ?? this.warningSubtle,
      danger: danger ?? this.danger,
      dangerSubtle: dangerSubtle ?? this.dangerSubtle,
      hoverOverlay: hoverOverlay ?? this.hoverOverlay,
      focusRing: focusRing ?? this.focusRing,
    );
  }

  @override
  AppColorTokens lerp(AppColorTokens? other, double t) {
    if (other == null) {
      return this;
    }
    return AppColorTokens(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      border: Color.lerp(border, other.border, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSubtle: Color.lerp(accentSubtle, other.accentSubtle, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSubtle: Color.lerp(successSubtle, other.successSubtle, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSubtle: Color.lerp(warningSubtle, other.warningSubtle, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSubtle: Color.lerp(dangerSubtle, other.dangerSubtle, t)!,
      hoverOverlay: Color.lerp(hoverOverlay, other.hoverOverlay, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    );
  }
}

/// Convenience accessor for Soco's theme color tokens.
abstract final class AppColors {
  /// Returns the active [AppColorTokens] for [context], falling back to the
  /// matching brightness preset if not registered on the theme.
  static AppColorTokens of(BuildContext context) {
    final extension = Theme.of(context).extension<AppColorTokens>();
    if (extension != null) {
      return extension;
    }
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark
        ? AppColorTokens.dark
        : AppColorTokens.light;
  }
}
