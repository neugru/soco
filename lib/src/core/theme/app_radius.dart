import 'package:material_ui/material_ui.dart';

/// Restrained industrial corner radii and hairline stroke constants.
abstract final class AppRadius {
  /// 4dp subtle corner radius for tags and micro-badges.
  static const double xs = 4;

  /// 6dp corner radius for inputs and buttons.
  static const double sm = 6;

  /// 8dp standard corner radius for hairline cards and panels.
  static const double md = 8;

  /// 10dp corner radius for modal sheets and dialogs.
  static const double lg = 10;

  /// 12dp desktop window corner radius matching GNOME client-side decorations.
  static const double windowCorner = 12;

  /// Full pill radius for compact status pills.
  static const double pill = 999;

  /// Standard Swiss hairline border width (1px).
  static const double hairline = 1;

  /// Emphasized focus/active border width (1.5px).
  static const double focusStroke = 1.5;

  /// Border radius preset for compact status tags and micro-badges.
  static final BorderRadius xsAll = BorderRadius.circular(xs);

  /// Border radius preset for small elements.
  static final BorderRadius smAll = BorderRadius.circular(sm);

  /// Border radius preset for standard cards.
  static final BorderRadius mdAll = BorderRadius.circular(md);

  /// Border radius preset for dialogs.
  static final BorderRadius lgAll = BorderRadius.circular(lg);

  /// Bottom-only 12dp [BorderRadius] used to clip the Linux desktop viewport.
  static const BorderRadius linuxWindowBottom = BorderRadius.vertical(
    bottom: Radius.circular(windowCorner),
  );

  /// Border radius preset for pill badges.
  static final BorderRadius pillAll = BorderRadius.circular(pill);

  /// Standard 1px Swiss hairline [BorderSide] in [color].
  static BorderSide hairlineSide(Color color) => BorderSide(color: color);

  /// Emphasized focus [BorderSide] in [color].
  static BorderSide focusSide(Color color) =>
      BorderSide(color: color, width: focusStroke);

  /// Standard 1px Swiss hairline uniform [Border] in [color].
  static Border hairlineBorder(Color color) => Border.all(color: color);
}
