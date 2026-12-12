import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/items/domain/units_of_measure.dart';
import 'package:accountant_app/shared_models/quantity.dart';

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

    test('normalizes bottle aliases', () {
      expect(normalizeUnitOfMeasure('bottles'), 'bottle');
      expect(normalizeUnitOfMeasure('Bottle'), 'bottle');
    });

    test('normalizes dozen aliases', () {
      expect(normalizeUnitOfMeasure('dozens'), 'dozen');
      expect(normalizeUnitOfMeasure('Dozen'), 'dozen');
    });

    test('preserves custom units as-is (lowercased)', () {
      expect(normalizeUnitOfMeasure('Container'), 'container');
      expect(normalizeUnitOfMeasure('Barrel'), 'barrel');
    });

    test('known units list', () {
      expect(KnownUnits.all, contains('piece'));
      expect(KnownUnits.all, contains('kg'));
      expect(KnownUnits.all, contains('liter'));
      expect(KnownUnits.all, contains('bottle'));
      expect(KnownUnits.all, contains('dozen'));
      expect(KnownUnits.all.length, 12);
    });
  });

  group('allowsFractions', () {
    test('countable units do not allow fractions', () {
      expect(allowsFractions('piece'), false);
      expect(allowsFractions('box'), false);
      expect(allowsFractions('pack'), false);
      expect(allowsFractions('bottle'), false);
      expect(allowsFractions('dozen'), false);
    });

    test('measurable units allow fractions', () {
      expect(allowsFractions('kg'), true);
      expect(allowsFractions('gram'), true);
      expect(allowsFractions('liter'), true);
      expect(allowsFractions('ml'), true);
      expect(allowsFractions('meter'), true);
      expect(allowsFractions('cm'), true);
    });

    test('custom units allow fractions', () {
      expect(allowsFractions('container'), true);
      expect(allowsFractions('barrel'), true);
      expect(allowsFractions('custom_unit'), true);
    });

    test('normalization is applied', () {
      expect(allowsFractions('Piece'), false);
      expect(allowsFractions('PCS'), false);
      expect(allowsFractions('KG'), true);
      expect(allowsFractions('Liters'), true);
    });
  });

  group('quantityAllowedForUnit', () {
    test('fractional quantity allowed for measurable units', () {
      final qty = Quantity.fromMilli(2500); // 2.5
      expect(quantityAllowedForUnit(qty, 'kg'), true);
      expect(quantityAllowedForUnit(qty, 'liter'), true);
      expect(quantityAllowedForUnit(qty, 'meter'), true);
    });

    test('fractional quantity NOT allowed for countable units', () {
      final qty = Quantity.fromMilli(2500); // 2.5
      expect(quantityAllowedForUnit(qty, 'piece'), false);
      expect(quantityAllowedForUnit(qty, 'box'), false);
      expect(quantityAllowedForUnit(qty, 'bottle'), false);
      expect(quantityAllowedForUnit(qty, 'dozen'), false);
    });

    test('whole quantity allowed for all units', () {
      final qty = Quantity.fromMilli(5000); // 5
      expect(quantityAllowedForUnit(qty, 'piece'), true);
      expect(quantityAllowedForUnit(qty, 'box'), true);
      expect(quantityAllowedForUnit(qty, 'kg'), true);
      expect(quantityAllowedForUnit(qty, 'liter'), true);
    });

    test('zero quantity allowed for all units', () {
      expect(quantityAllowedForUnit(Quantity.zero, 'piece'), true);
      expect(quantityAllowedForUnit(Quantity.zero, 'kg'), true);
    });

    test('fractional quantity allowed for custom units', () {
      final qty = Quantity.fromMilli(2500); // 2.5
      expect(quantityAllowedForUnit(qty, 'custom_unit'), true);
      expect(quantityAllowedForUnit(qty, 'container'), true);
    });
  });
}
