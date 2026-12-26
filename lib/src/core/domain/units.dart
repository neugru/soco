/// Canonical unit calculations and display formatting helpers for barista
/// metrics (grams, seconds, and brew ratios).
abstract final class Units {
  /// Placeholder rendered when a nullable metric is unset.
  static const String emptyDash = '—';

  /// Calculates the brew ratio (`yieldG / doseG`) when both [doseG] and
  /// [yieldG] are present and strictly positive; otherwise returns `null`.
  static double? calculateRatio(double? doseG, double? yieldG) {
    if (doseG == null || yieldG == null) {
      return null;
    }
    if (!doseG.isFinite || !yieldG.isFinite || doseG <= 0 || yieldG <= 0) {
      return null;
    }
    return yieldG / doseG;
  }

  /// Formats the brew ratio as `1 : X.X` or returns `null` when undefined.
  static String? formatRatio(double? doseG, double? yieldG) {
    final ratio = calculateRatio(doseG, yieldG);
    if (ratio == null) {
      return null;
    }
    return '1 : ${ratio.toStringAsFixed(1)}';
  }

  /// Formats the brew ratio as `1 : X.X` or [emptyDash] when undefined.
  static String formatRatioOrDash(double? doseG, double? yieldG) =>
      formatRatio(doseG, yieldG) ?? emptyDash;

  /// Formats a gram measurement (e.g. `18.0 g`), or returns `null` if unset.
  static String? formatGrams(double? grams, {int fractionDigits = 1}) {
    if (grams == null || !grams.isFinite) {
      return null;
    }
    return '${grams.toStringAsFixed(fractionDigits)} g';
  }

  /// Formats a gram measurement or [emptyDash] when unset.
  static String formatGramsOrDash(double? grams, {int fractionDigits = 1}) =>
      formatGrams(grams, fractionDigits: fractionDigits) ?? emptyDash;

  /// Formats bag weight cleanly (omits `.0` on whole gram counts).
  static String? formatBagWeight(double? grams) {
    if (grams == null || !grams.isFinite) {
      return null;
    }
    if (grams == grams.roundToDouble()) {
      return '${grams.round()} g';
    }
    return '${grams.toStringAsFixed(1)} g';
  }

  /// Formats a duration in seconds (e.g. `28 s`), or returns `null` if unset.
  static String? formatSeconds(int? seconds) {
    if (seconds == null) {
      return null;
    }
    return '$seconds s';
  }

  /// Formats a duration in seconds or [emptyDash] when unset.
  static String formatSecondsOrDash(int? seconds) =>
      formatSeconds(seconds) ?? emptyDash;
}
