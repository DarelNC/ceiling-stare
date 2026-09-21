import '../data/dose.dart';

/// A one-tap drink. Only a template: logging one produces a plain [Dose]
/// with the mg copied in, so editing this list never rewrites history.
class Preset {
  const Preset(this.name, this.source, this.mg, this.serving);

  final String name;
  final DoseSource source;
  final int mg;
  final String serving;
}

/// Verified 2026-09-21 against two independent sources; see
/// docs/features/core-screen.md for the working. These are averages for one
/// serving, not measurements: brand, bean, brew time and cup size move them a
/// lot (the FDA puts regular brewed coffee at 113 to 247 mg per 12 fl oz).
/// Bundled, never fetched.
///
/// - USDA FoodData Central (SR Legacy), caffeine per 100 g: brewed coffee 40,
///   restaurant espresso 212, brewed black tea 20, brewed green tea 12. Times
///   the serving: 240 ml for the cups, 30 ml (1 fl oz) for a shot.
/// - Mayo Clinic, "Caffeine content for coffee, tea, soda and more": per 8 fl oz
///   coffee 96, black tea 48, green tea 29; per 1 fl oz espresso 63.
/// - Energy drink: Red Bull's own page gives 80 mg for the 8.4 fl oz (250 ml)
///   can; Mayo gives 79 mg per 8 fl oz for energy drinks generally.
const presets = [
  Preset('Espresso', DoseSource.coffee, 63, '30 ml shot'),
  Preset('Coffee', DoseSource.coffee, 96, '240 ml'),
  Preset('Black tea', DoseSource.tea, 48, '240 ml'),
  Preset('Green tea', DoseSource.tea, 29, '240 ml'),
  Preset('Energy drink', DoseSource.energyDrink, 80, '250 ml can'),
];

/// Ceiling for a hand-entered dose. Anything above is almost certainly a
/// typo (an extra zero), and a wrong number here skews everything after it.
const maxDoseMg = 1000;
