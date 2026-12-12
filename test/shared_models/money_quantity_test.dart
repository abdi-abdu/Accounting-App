import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:accountant_app/shared_models/money_quantity.dart';

void main() {
  group('Money.timesQuantity', () {
    test('whole quantities', () {
      const price = Money.fromSantim(1000); // 10.00 Birr
      final qty = Quantity.fromMilli(5000); // 5 units
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 5000); // 50.00 Birr
    });

    test('fractional quantities', () {
      const price = Money.fromSantim(1000); // 10.00 Birr
      final qty = Quantity.fromMilli(2500); // 2.5 units
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 2500); // 25.00 Birr
    });

    test('rounds half-up: exactly 0.5 santim', () {
      // 10.00 Birr * 0.025 units = 0.25 Birr = 25 santim
      // But let's test a case that needs rounding
      // 10.01 Birr (1001 santim) * 0.001 units (1 milli) = 1.001 santim → rounds to 1
      const price = Money.fromSantim(1001);
      final qty = Quantity.fromMilli(1);
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 1); // rounds down (1.001 santim)
    });

    test('rounds half-up: 0.5 santim rounds up', () {
      // Need: santim * milli / 1000 with remainder exactly 500
      // 1500 * 1 / 1000 = 1.5 → rounds to 2
      const price = Money.fromSantim(1500);
      final qty = Quantity.fromMilli(1);
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 2); // rounds up (1.5 santim)
    });

    test('rounds half-up: 0.499 santim rounds down', () {
      // 1499 * 1 / 1000 = 1.499 → rounds to 1
      const price = Money.fromSantim(1499);
      final qty = Quantity.fromMilli(1);
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 1); // rounds down
    });

    test('rounds half-up: 0.501 santim rounds up', () {
      // 1501 * 1 / 1000 = 1.501 → rounds to 2
      const price = Money.fromSantim(1501);
      final qty = Quantity.fromMilli(1);
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 2); // rounds up
    });

    test('zero quantity', () {
      const price = Money.fromSantim(1000); // 10.00 Birr
      final cost = price.timesQuantity(Quantity.zero);
      
      expect(cost.santim, 0);
    });

    test('zero price', () {
      final qty = Quantity.fromMilli(5000);
      final cost = Money.zero.timesQuantity(qty);
      
      expect(cost.santim, 0);
    });

    test('large but plausible case: 1,000,000 units at 10,000.00 Birr', () {
      // 1,000,000 units at 10,000.00 Birr per unit
      // = 10,000,000,000.00 Birr total
      // santim: 1,000,000,000,000 (1 trillion santim)
      // Product: 1,000,000 (qty milli) * 1,000,000,000,000 (price santim) 
      // = 1,000,000,000,000,000,000 (1 quintillion)
      // This exceeds 2^53 (9,007,199,254,740,992), so we test a smaller case
      
      // Let's test 1,000,000 units at 100.00 Birr instead
      // = 100,000,000.00 Birr total
      // Product: 1,000,000,000 (qty milli) * 10,000 (price santim) = 10,000,000,000,000
      // This is > 2^53, still too large
      
      // Test 100,000 units at 100.00 Birr
      // = 10,000,000.00 Birr total
      // Product: 100,000,000 (qty milli) * 10,000 (price santim) = 1,000,000,000,000
      // This is < 2^53 (safe)
      const price = Money.fromSantim(10000); // 100.00 Birr
      final qty = Quantity.fromMilli(100000000); // 100,000 units
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 1000000000); // 10,000,000.00 Birr
    });

    test('practical large case within 2^53 limit', () {
      // 10,000 units at 1,000.00 Birr per unit = 10,000,000.00 Birr
      // Product: 10,000,000 (milli) * 100,000 (santim) = 1,000,000,000,000 < 2^53
      const price = Money.fromSantim(100000); // 1000.00 Birr
      final qty = Quantity.fromMilli(10000000); // 10,000 units
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 1000000000); // 10,000,000.00 Birr
    });

    test('rounding example from real use', () {
      // 15.75 Birr per unit * 3.333 units = 52.49475 Birr → 52.49 (rounds down)
      const price = Money.fromSantim(1575); // 15.75 Birr
      final qty = Quantity.fromMilli(3333); // 3.333 units
      final cost = price.timesQuantity(qty);
      
      // 1575 * 3333 / 1000 = 5,249,475 / 1000 = 5249.475 → 5249 santim
      expect(cost.santim, 5249); // 52.49 Birr (rounds down)
    });

    test('rounding example that rounds up', () {
      // 15.75 Birr per unit * 3.334 units = 52.5105 Birr → 52.51 (rounds up)
      const price = Money.fromSantim(1575); // 15.75 Birr
      final qty = Quantity.fromMilli(3334); // 3.334 units
      final cost = price.timesQuantity(qty);
      
      // 1575 * 3334 / 1000 = 5,251,050 / 1000 = 5251.05 → 5251 santim
      expect(cost.santim, 5251); // 52.51 Birr
    });

    test('throws StateError when product exceeds 2^53', () {
      // 2^53 = 9,007,199,254,740,992
      // To exceed: price.santim * qty.milli >= 2^53
      // Use 100,000,000 santim (1,000,000.00 Birr) * 100,000,000 milli (100,000 units)
      // = 10,000,000,000,000,000 (10 quadrillion) > 2^53
      const price = Money.fromSantim(100000000); // 1,000,000.00 Birr
      final qty = Quantity.fromMilli(100000000); // 100,000 units
      
      expect(
        () => price.timesQuantity(qty),
        throwsStateError,
      );
    });

    test('negative quantity produces negative cost', () {
      // 10.00 Birr * -2.5 units = -25.00 Birr
      const price = Money.fromSantim(1000); // 10.00 Birr
      final qty = Quantity.fromMilli(-2500); // -2.5 units
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, -2500); // -25.00 Birr
    });

    test('negative price produces negative cost', () {
      // -10.00 Birr * 2.5 units = -25.00 Birr
      const price = Money.fromSantim(-1000); // -10.00 Birr
      final qty = Quantity.fromMilli(2500); // 2.5 units
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, -2500); // -25.00 Birr
    });

    test('negative * negative = positive', () {
      // -10.00 Birr * -2.5 units = 25.00 Birr
      const price = Money.fromSantim(-1000); // -10.00 Birr
      final qty = Quantity.fromMilli(-2500); // -2.5 units
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, 2500); // 25.00 Birr
    });

    test('negative rounding: -1.5 rounds to -2 (away from zero)', () {
      // -1500 santim * 1 milli / 1000 = -1.5 santim → rounds to -2
      const price = Money.fromSantim(-1500);
      final qty = Quantity.fromMilli(1);
      final cost = price.timesQuantity(qty);
      
      expect(cost.santim, -2); // rounds away from zero
    });
  });
}
