/// Immutable quantity value stored as whole thousandths (integer milli-units).
///
/// Example: 2.5 kg = 2500 milli (2500 thousandths).
///
/// Never uses floating-point arithmetic for storage or computation — only for
/// parsing and display. All internal calculations use exact integer arithmetic.
library;

/// Result of parsing a quantity string.
sealed class QuantityParseResult {}

final class QuantityParseSuccess extends QuantityParseResult {
  QuantityParseSuccess(this.value);
  final Quantity value;
}

final class QuantityParseEmpty extends QuantityParseResult {}

final class QuantityParseInvalidFormat extends QuantityParseResult {}

final class QuantityParseNegative extends QuantityParseResult {}

final class QuantityParseTooManyDecimals extends QuantityParseResult {}

/// An exact quantity stored as integer thousandths.
class Quantity implements Comparable<Quantity> {
  const Quantity._(this.milli);

  /// The quantity in thousandths (milli-units).
  final int milli;

  /// Creates a quantity from thousandths.
  factory Quantity.fromMilli(int milli) => Quantity._(milli);

  /// Zero quantity.
  static const zero = Quantity._(0);

  /// Parses a user-input string into a Quantity.
  ///
  /// Accepts:
  /// - Digits with optional decimal point
  /// - At most 3 decimal places
  /// - Non-negative values only
  ///
  /// Rejects:
  /// - Empty strings
  /// - Commas
  /// - Negative values
  /// - More than 3 decimal places
  /// - Invalid formats
  static QuantityParseResult parse(String input) {
    final trimmed = input.trim();
    
    if (trimmed.isEmpty) {
      return QuantityParseEmpty();
    }

    // Reject negative values
    if (trimmed.startsWith('-')) {
      return QuantityParseNegative();
    }

    // Reject commas
    if (trimmed.contains(',')) {
      return QuantityParseInvalidFormat();
    }

    // Check for decimal point
    final parts = trimmed.split('.');
    
    if (parts.length > 2) {
      return QuantityParseInvalidFormat();
    }

    // Parse integer part
    final intPart = int.tryParse(parts[0]);
    if (intPart == null) {
      return QuantityParseInvalidFormat();
    }

    if (parts.length == 1) {
      // No decimal part
      return QuantityParseSuccess(Quantity._(intPart * 1000));
    }

    // Parse decimal part
    final decimalPart = parts[1];
    
    // Reject more than 3 decimal places
    if (decimalPart.length > 3) {
      return QuantityParseTooManyDecimals();
    }

    // Pad with zeros to get exactly 3 digits
    final paddedDecimal = decimalPart.padRight(3, '0');
    final decimalValue = int.tryParse(paddedDecimal);
    
    if (decimalValue == null) {
      return QuantityParseInvalidFormat();
    }

    final totalMilli = intPart * 1000 + decimalValue;
    return QuantityParseSuccess(Quantity._(totalMilli));
  }

  /// Parses a Supabase numeric value (num or String) to Quantity.
  ///
  /// Rounds to the nearest thousandth using round-half-up. Never uses
  /// floating-point arithmetic for the final value.
  factory Quantity.fromSupabaseNumeric(dynamic value) {
    if (value == null) {
      return Quantity.zero;
    }

    if (value is int) {
      return Quantity._(value * 1000);
    }

    if (value is num) {
      // Convert to string to avoid double arithmetic precision issues
      value = value.toString();
    }

    if (value is String) {
      final parts = value.split('.');
      final intPart = int.parse(parts[0]);
      
      if (parts.length == 1) {
        return Quantity._(intPart * 1000);
      }

      // Take up to 4 decimal places for rounding
      final decimalStr = parts[1].padRight(4, '0').substring(0, 4);
      final first3 = int.parse(decimalStr.substring(0, 3));
      final fourth = int.parse(decimalStr.substring(3, 4));
      
      // Round half up
      final rounded = fourth >= 5 ? first3 + 1 : first3;
      
      return Quantity._(intPart * 1000 + rounded);
    }

    throw ArgumentError('Invalid Supabase numeric value: $value');
  }

  /// Converts to a display string, dropping needless trailing zeros.
  ///
  /// Examples: "2.5", "3", "0.123"
  String toDisplayString() {
    final intPart = milli ~/ 1000;
    final fractionalPart = milli % 1000;

    if (fractionalPart == 0) {
      return intPart.toString();
    }

    // Format with 3 decimals then remove trailing zeros
    final decimal = fractionalPart.toString().padLeft(3, '0');
    final trimmed = decimal.replaceAll(RegExp(r'0+$'), '');
    
    return '$intPart.$trimmed';
  }

  /// Converts to the exact Supabase string format (3 decimal places).
  String toSupabaseString() {
    final intPart = milli ~/ 1000;
    final fractionalPart = milli % 1000;
    final decimal = fractionalPart.toString().padLeft(3, '0');
    return '$intPart.$decimal';
  }

  /// Addition
  Quantity operator +(Quantity other) => Quantity._(milli + other.milli);

  /// Subtraction
  Quantity operator -(Quantity other) => Quantity._(milli - other.milli);

  /// Equality
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quantity && runtimeType == other.runtimeType && milli == other.milli;

  @override
  int get hashCode => milli.hashCode;

  /// Comparison
  @override
  int compareTo(Quantity other) => milli.compareTo(other.milli);

  bool operator <(Quantity other) => milli < other.milli;
  bool operator <=(Quantity other) => milli <= other.milli;
  bool operator >(Quantity other) => milli > other.milli;
  bool operator >=(Quantity other) => milli >= other.milli;

  /// True if quantity is zero
  bool get isZero => milli == 0;

  /// True if quantity is negative
  bool get isNegative => milli < 0;

  /// True if quantity is a whole number (no fractional part)
  bool get isWhole => milli % 1000 == 0;

  @override
  String toString() => 'Quantity(${toDisplayString()})';
}
