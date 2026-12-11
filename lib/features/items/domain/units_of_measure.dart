/// Unit-of-measure normalization and known units (UC-05, Module 3 §2.5).
///
/// No Flutter or Drift imports — pure Dart business logic only.
library;

/// Known unit-of-measure keys. User may enter custom text; these are
/// suggestions/autocomplete candidates only (not an enum).
class KnownUnits {
  const KnownUnits._();

  static const piece = 'piece';
  static const kg = 'kg';
  static const gram = 'gram';
  static const liter = 'liter';
  static const ml = 'ml';
  static const meter = 'meter';
  static const cm = 'cm';
  static const box = 'box';
  static const pack = 'pack';
  static const bag = 'bag';

  /// All known units for autocomplete/dropdown suggestions.
  static const all = [
    piece,
    kg,
    gram,
    liter,
    ml,
    meter,
    cm,
    box,
    pack,
    bag,
  ];
}

/// Normalizes a unit-of-measure string.
///
/// Rules:
/// - Trims whitespace
/// - Converts to lowercase
/// - Maps common aliases to canonical forms:
///   - "pcs", "pc", "unit", "units" → "piece"
///   - "kilogram", "kilos", "kilo" → "kg"
///   - "grams", "gm", "g" → "gram"
///   - "liters", "l", "ltr" → "liter"
///   - "milliliter", "milliliters", "mls" → "ml"
///   - "meters", "m", "mtr" → "meter"
///   - "centimeter", "centimeters", "cms" → "cm"
///   - "boxes" → "box"
///   - "packs", "packet", "packets" → "pack"
///   - "bags" → "bag"
///
/// If the input doesn't match any known alias, returns the trimmed lowercase
/// version as-is (custom units are allowed).
String normalizeUnitOfMeasure(String input) {
  final trimmed = input.trim().toLowerCase();

  switch (trimmed) {
    // Piece aliases
    case 'pcs':
    case 'pc':
    case 'unit':
    case 'units':
      return KnownUnits.piece;

    // Kilogram aliases
    case 'kilogram':
    case 'kilos':
    case 'kilo':
      return KnownUnits.kg;

    // Gram aliases
    case 'grams':
    case 'gm':
    case 'g':
      return KnownUnits.gram;

    // Liter aliases
    case 'liters':
    case 'l':
    case 'ltr':
      return KnownUnits.liter;

    // Milliliter aliases
    case 'milliliter':
    case 'milliliters':
    case 'mls':
      return KnownUnits.ml;

    // Meter aliases
    case 'meters':
    case 'm':
    case 'mtr':
      return KnownUnits.meter;

    // Centimeter aliases
    case 'centimeter':
    case 'centimeters':
    case 'cms':
      return KnownUnits.cm;

    // Box aliases
    case 'boxes':
      return KnownUnits.box;

    // Pack aliases
    case 'packs':
    case 'packet':
    case 'packets':
      return KnownUnits.pack;

    // Bag aliases
    case 'bags':
      return KnownUnits.bag;

    // Not a known alias — return as-is (custom unit).
    default:
      return trimmed;
  }
}
