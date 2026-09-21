import 'package:ceiling_stare/domain/presets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The preset amounts are checked against the sources they came from, so a
/// value can't be changed without the evidence changing too. Working and links:
/// docs/features/core-screen.md. Verified 2026-09-21.
void main() {
  int mg(String name) => presets.firstWhere((p) => p.name == name).mg;

  // USDA FoodData Central, SR Legacy: caffeine in mg per 100 g.
  const usdaPer100g = {
    'Coffee': 40.0, // 171890, brewed, prepared with tap water
    'Espresso': 212.0, // 171891, brewed, restaurant-prepared
    'Black tea': 20.0, // 173227, brewed, prepared with tap water
    'Green tea': 12.0, // 171917, brewed, regular
  };
  // Serving in ml; a millilitre of these drinks weighs about a gram.
  const servingMl = {
    'Coffee': 240,
    'Espresso': 30, // 1 fl oz, USDA portion 29.6 g
    'Black tea': 240,
    'Green tea': 240,
  };

  group('USDA FoodData Central', () {
    for (final name in usdaPer100g.keys) {
      test('$name is within 1 mg of its USDA figure for the serving', () {
        final expected = usdaPer100g[name]! * servingMl[name]! / 100;
        expect((mg(name) - expected).abs(), lessThanOrEqualTo(1), reason: name);
      });
    }
  });

  group('Mayo Clinic, caffeine content table', () {
    // Per 8 fl oz for the cups, per 1 fl oz for espresso.
    const mayo = {
      'Coffee': 96,
      'Espresso': 63,
      'Black tea': 48,
      'Green tea': 29,
    };
    for (final e in mayo.entries) {
      test('${e.key} is ${e.value} mg', () => expect(mg(e.key), e.value));
    }

    test('energy drink is within 1 mg of Mayo\'s 79 mg per 8 fl oz', () {
      expect((mg('Energy drink') - 79).abs(), lessThanOrEqualTo(1));
    });
  });

  test('energy drink is what Red Bull prints for its 250 ml can', () {
    expect(mg('Energy drink'), 80);
    expect(
      presets.firstWhere((p) => p.name == 'Energy drink').serving,
      '250 ml can',
    );
  });

  group('FDA published ranges (per 12 fl oz, scaled to the serving)', () {
    // Regular brewed coffee 113 to 247 mg per 12 fl oz (355 ml).
    test('coffee sits inside the FDA brewed coffee range', () {
      expect(mg('Coffee'), inInclusiveRange(113 * 240 / 355, 247 * 240 / 355));
    });

    // Energy drinks 41 to 246 mg per 12 fl oz.
    test('the energy drink sits inside the FDA energy drink range', () {
      expect(
        mg('Energy drink'),
        inInclusiveRange(41 * 250 / 355, 246 * 250 / 355),
      );
    });
  });

  test('a shot has a stated volume, because "a shot" is not a size', () {
    expect(
      presets.firstWhere((p) => p.name == 'Espresso').serving,
      '30 ml shot',
    );
  });
}
