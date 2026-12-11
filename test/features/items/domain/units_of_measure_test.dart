import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/items/domain/units_of_measure.dart';

void main() {
  group('normalizeUnitOfMeasure', () {
    test('trims and lowercases', () {
      expect(normalizeUnitOfMeasure('  Piece  '), 'piece');
      expect(normalizeUnitOfMeasure('KG'), 'kg');
    });

    test('normalizes piece aliases', () {
      expect(normalizeUnitOfMeasure('pcs'), 'piece');
      expect(normalizeUnitOfMeasure('pc'), 'piece');
      expect(normalizeUnitOfMeasure('unit'), 'piece');
      expect(normalizeUnitOfMeasure('units'), 'piece');
      expect(normalizeUnitOfMeasure('Piece'), 'piece');
    });

    test('normalizes kilogram aliases', () {
      expect(normalizeUnitOfMeasure('kilogram'), 'kg');
      expect(normalizeUnitOfMeasure('kilos'), 'kg');
      expect(normalizeUnitOfMeasure('kilo'), 'kg');
      expect(normalizeUnitOfMeasure('KG'), 'kg');
    });

    test('normalizes gram aliases', () {
      expect(normalizeUnitOfMeasure('grams'), 'gram');
      expect(normalizeUnitOfMeasure('gm'), 'gram');
      expect(normalizeUnitOfMeasure('g'), 'gram');
      expect(normalizeUnitOfMeasure('Gram'), 'gram');
    });

    test('normalizes liter aliases', () {
      expect(normalizeUnitOfMeasure('liters'), 'liter');
      expect(normalizeUnitOfMeasure('l'), 'liter');
      expect(normalizeUnitOfMeasure('ltr'), 'liter');
      expect(normalizeUnitOfMeasure('Liter'), 'liter');
    });

    test('normalizes milliliter aliases', () {
      expect(normalizeUnitOfMeasure('milliliter'), 'ml');
      expect(normalizeUnitOfMeasure('milliliters'), 'ml');
      expect(normalizeUnitOfMeasure('mls'), 'ml');
      expect(normalizeUnitOfMeasure('ML'), 'ml');
    });

    test('normalizes meter aliases', () {
      expect(normalizeUnitOfMeasure('meters'), 'meter');
      expect(normalizeUnitOfMeasure('m'), 'meter');
      expect(normalizeUnitOfMeasure('mtr'), 'meter');
      expect(normalizeUnitOfMeasure('Meter'), 'meter');
    });

    test('normalizes centimeter aliases', () {
      expect(normalizeUnitOfMeasure('centimeter'), 'cm');
      expect(normalizeUnitOfMeasure('centimeters'), 'cm');
      expect(normalizeUnitOfMeasure('cms'), 'cm');
      expect(normalizeUnitOfMeasure('CM'), 'cm');
    });

    test('normalizes box aliases', () {
      expect(normalizeUnitOfMeasure('boxes'), 'box');
      expect(normalizeUnitOfMeasure('Box'), 'box');
    });

    test('normalizes pack aliases', () {
      expect(normalizeUnitOfMeasure('packs'), 'pack');
      expect(normalizeUnitOfMeasure('packet'), 'pack');
      expect(normalizeUnitOfMeasure('packets'), 'pack');
      expect(normalizeUnitOfMeasure('Pack'), 'pack');
    });

    test('normalizes bag aliases', () {
      expect(normalizeUnitOfMeasure('bags'), 'bag');
      expect(normalizeUnitOfMeasure('Bag'), 'bag');
    });

    test('preserves custom units as-is (lowercased)', () {
      expect(normalizeUnitOfMeasure('dozen'), 'dozen');
      expect(normalizeUnitOfMeasure('Container'), 'container');
      expect(normalizeUnitOfMeasure('Barrel'), 'barrel');
    });

    test('known units list', () {
      expect(KnownUnits.all, contains('piece'));
      expect(KnownUnits.all, contains('kg'));
      expect(KnownUnits.all, contains('liter'));
      expect(KnownUnits.all.length, 10);
    });
  });
}
