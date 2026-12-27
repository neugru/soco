import 'package:material_ui/material_ui.dart';

/// Strict 4pt / 8pt spacing scale and responsive layout constants.
abstract final class AppSpacing {
  /// 2dp micro spacing.
  static const double xxs = 2;

  /// 4dp extra-small spacing.
  static const double xs = 4;

  /// 8dp small spacing.
  static const double sm = 8;

  /// 12dp medium spacing.
  static const double md = 12;

  /// 16dp standard spacing.
  static const double lg = 16;

  /// 24dp section spacing.
  static const double xl = 24;

  /// 32dp large page spacing.
  static const double xxl = 32;

  /// 48dp touch-target / hero spacing.
  static const double xxxl = 48;

  /// Minimum interactive tap target dimension (48x48dp accessibility rule).
  static const double minTapTarget = 48;

  /// Breakpoint switching list screens from single-column stack to 2-column
  /// card grids.
  static const double gridBreakpoint = 680;

  /// Breakpoint switching from bottom `NavigationBar` to side `NavigationRail`.
  static const double wideBreakpoint = 720;

  /// Desktop breakpoint for wider horizontal gutters.
  static const double desktopBreakpoint = 1040;

  /// Maximum readable content width centered on wide screens.
  static const double maxContentWidth = 1040;

  /// Returns whether the current viewport uses the wide rail layout.
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;

  /// Returns responsive horizontal page padding based on viewport width.
  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= desktopBreakpoint
        ? xxl
        : width >= wideBreakpoint
        ? xl
        : lg;
    return EdgeInsets.symmetric(horizontal: horizontal, vertical: lg);
  }
}
