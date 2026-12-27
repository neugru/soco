import 'package:flutter_test/flutter_test.dart';
import 'package:soco/src/core/domain/units.dart';

void main() {
  group('Units', () {
    test('calculates and formats ratio for valid positive dose and yield', () {
      expect(Units.calculateRatio(18, 36), 2.0);
      expect(Units.formatRatio(18, 36), '1 : 2.0');
      expect(Units.formatRatio(15, 250), '1 : 16.7');
      expect(Units.formatRatioOrDash(18.5, 40.7), '1 : 2.2');
    });

    test(
      'returns null or dash when dose or yield is null, zero, or negative',
      () {
        expect(Units.calculateRatio(null, 36), isNull);
        expect(Units.calculateRatio(18, null), isNull);
        expect(Units.calculateRatio(null, null), isNull);
        expect(Units.calculateRatio(0, 36), isNull);
        expect(Units.calculateRatio(18, 0), isNull);
        expect(Units.calculateRatio(-18, 36), isNull);
        expect(Units.calculateRatio(18, -36), isNull);
        expect(Units.calculateRatio(double.nan, 36), isNull);
        expect(Units.calculateRatio(18, double.infinity), isNull);

        expect(Units.formatRatio(null, 36), isNull);
        expect(Units.formatRatio(0, 36), isNull);
        expect(Units.emptyDash, '-');
        expect(Units.formatRatioOrDash(null, null), Units.emptyDash);
        expect(Units.formatRatioOrDash(18, 0), Units.emptyDash);
      },
    );

    test('formats grams, bag weights, and seconds cleanly', () {
      expect(Units.formatGrams(18), '18.0 g');
      expect(Units.formatGramsOrDash(null), Units.emptyDash);
      expect(Units.formatBagWeight(250), '250 g');
      expect(Units.formatBagWeight(250.5), '250.5 g');
      expect(Units.formatSeconds(28), '28 s');
      expect(Units.formatSecondsOrDash(null), Units.emptyDash);
    });
  });
}
