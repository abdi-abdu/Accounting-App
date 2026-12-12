import 'money.dart';
import 'quantity.dart';

/// Extension on Money for multiplying by a Quantity.
extension MoneyQuantity on Money {
  /// Calculates the cost of a quantity at this per-unit price.
  ///
  /// Uses exact integer arithmetic: cost = round-half-up(santim * milli / 1000).
  ///
  /// Asserts that the intermediate product (santim * milli) stays below 2^53
  /// because Dart web integers are doubles (exact only to 2^53).
  Money timesQuantity(Quantity quantity) {
    final product = santim * quantity.milli;
    
    // Safety check: ensure the product fits in a safe integer range for web
    assert(
      product.abs() < 9007199254740992, // 2^53
      'Intermediate product $product exceeds safe integer range for Dart web. '
      'Consider breaking large calculations into smaller parts.',
    );

    // Integer division with round-half-up
    // If remainder >= 500, round up; otherwise round down
    final quotient = product ~/ 1000;
    final remainder = product.remainder(1000).abs();
    
    final rounded = remainder >= 500 ? quotient + product.sign : quotient;
    
    return Money.fromSantim(rounded);
  }
}
