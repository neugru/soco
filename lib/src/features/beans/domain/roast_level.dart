/// Standardized 1-to-5 coffee roast level scale matching the familiar 5-bean
/// rating printed on espresso and filter bags.
enum RoastLevel {
  /// Level 1 of 5 (light roast).
  light(1, 'Light'),

  /// Level 2 of 5 (light-medium roast).
  lightMedium(2, 'Light-Medium'),

  /// Level 3 of 5 (medium roast).
  medium(3, 'Medium'),

  /// Level 4 of 5 (medium-dark roast).
  mediumDark(4, 'Medium-Dark'),

  /// Level 5 of 5 (dark roast).
  dark(5, 'Dark');

  /// Creates a [RoastLevel] enum entry.
  new(this.value, this.label);

  /// Numeric scale value from `1` (lightest) to `5` (darkest).
  final int value;

  /// Human-readable label shown in forms, cards, and detail views.
  final String label;

  /// Canonical string stored in the existing nullable `roast_level` text
  /// column so no breaking database or export-schema change is required.
  String get storageValue => '$value';

  /// Parses a stored roast level string (`"1"`-`"5"`) or common legacy text
  /// labels (`"Light"`, `"Medium"`, `"Dark"`, etc.).
  ///
  /// Returns `null` when [raw] is empty or does not match a known scale level.
  static RoastLevel? tryParse(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final numeric = int.tryParse(trimmed);
    if (numeric != null && numeric >= 1 && numeric <= values.length) {
      return values[numeric - 1];
    }

    final normalized = trimmed.toLowerCase().replaceAll(RegExp(r'[\s_]+'), '-');
    return switch (normalized) {
      'light' || 'omni-light' || 'blonde' => light,
      'light-medium' || 'medium-light' || 'light-med' => lightMedium,
      'medium' || 'city' || 'medium-roast' => medium,
      'medium-dark' || 'dark-medium' || 'med-dark' || 'full-city' => mediumDark,
      'dark' || 'espresso' || 'french' || 'italian' => dark,
      _ => null,
    };
  }
}
