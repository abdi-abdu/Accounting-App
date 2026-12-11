/// Immutable monetary value stored as integer santim (1 Birr = 100 santim).
///
/// No floating-point arithmetic — all operations stay exact. Parsing from
/// user text accepts at most 2 decimal places; display always shows 2.
///
/// Convention: every monetary value in the app uses this type (never double
/// or num) and converts only at the Supabase boundary (see Convention 8 in
/// .kiro/steering/structure.md).
class Money implements Comparable<Money> {
  const Money._(this._santim);

  final int _santim;

  /// Gets the value in santim (1 Birr = 100 santim).
  int get santim => _santim;

  /// Creates from whole santim (1 Birr = 100 santim).
  /// Example: `Money.fromSantim(1250)` → 12.50 Birr.
  const Money.fromSantim(int santim) : _santim = santim;

  /// Zero value.
  static const zero = Money._(0);

  /// Parses user input (e.g. "12.50", "0.5", "7").
  /// Accepts:
  ///   - Digits only (whole birr)
  ///   - Digits + dot + 1 or 2 decimal digits
  ///   - Leading/trailing whitespace is trimmed
  /// Rejects:
  ///   - Empty string or whitespace-only
  ///   - Commas, negative signs, multiple dots, more than 2 decimals
  ///   - Any non-digit character other than a single dot
  ///
  /// Returns [MoneyParseResult] — pattern-match to handle success/failure.
  static MoneyParseResult parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return const MoneyParseEmpty();

    // Check for disallowed characters upfront.
    if (trimmed.contains(',')) return const MoneyParseInvalidFormat();
    if (trimmed.startsWith('-')) return const MoneyParseNegative();

    final parts = trimmed.split('.');
    if (parts.length > 2) return const MoneyParseInvalidFormat();

    final wholePart = parts[0];
    if (wholePart.isEmpty || !_isAllDigits(wholePart)) {
      return const MoneyParseInvalidFormat();
    }

    final wholeBirr = int.tryParse(wholePart);
    if (wholeBirr == null) return const MoneyParseInvalidFormat();

    int santimPart = 0;
    if (parts.length == 2) {
      final decimals = parts[1];
      if (decimals.length > 2) return const MoneyParseTooManyDecimals();
      if (decimals.isEmpty || !_isAllDigits(decimals)) {
        return const MoneyParseInvalidFormat();
      }
      // "0.5" → 50 santim, "0.05" → 5 santim
      santimPart = int.parse(decimals.padRight(2, '0'));
    }

    final totalSantim = wholeBirr * 100 + santimPart;
    return MoneyParseSuccess(Money._(totalSantim));
  }

  /// Converts from a Supabase numeric value (num or String).
  /// Uses rounding to the nearest santim — never plain double arithmetic.
  /// Example: `Money.fromSupabaseNumeric(12.50)` → Money(1250).
  factory Money.fromSupabaseNumeric(dynamic value) {
    if (value is int) return Money._(value * 100);
    if (value is num) {
      // Round to nearest santim.
      return Money._((value * 100).round());
    }
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed == null) return Money.zero;
      return Money._((parsed * 100).round());
    }
    return Money.zero;
  }

  /// Produces the exact decimal string to send to Supabase (always 2 decimals).
  /// Example: `Money.fromSantim(1250).toSupabaseString()` → "12.50"
  String toSupabaseString() {
    final birr = _santim ~/ 100;
    final santim = _santim.abs() % 100;
    return '$birr.${santim.toString().padLeft(2, '0')}';
  }

  /// User-facing display string (always 2 decimals).
  /// Example: `Money.fromSantim(1250).toDisplayString()` → "12.50"
  String toDisplayString() => toSupabaseString();

  Money operator +(Money other) => Money._(_santim + other._santim);
  Money operator -(Money other) => Money._(_santim - other._santim);

  bool get isZero => _santim == 0;
  bool get isNegative => _santim < 0;

  @override
  int compareTo(Money other) => _santim.compareTo(other._santim);

  bool operator <(Money other) => _santim < other._santim;
  bool operator <=(Money other) => _santim <= other._santim;
  bool operator >(Money other) => _santim > other._santim;
  bool operator >=(Money other) => _santim >= other._santim;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money && runtimeType == other.runtimeType && _santim == other._santim;

  @override
  int get hashCode => _santim.hashCode;

  @override
  String toString() => 'Money(${toDisplayString()})';

  static bool _isAllDigits(String s) {
    for (var i = 0; i < s.length; i++) {
      if (s.codeUnitAt(i) < 0x30 || s.codeUnitAt(i) > 0x39) return false;
    }
    return true;
  }
}

/// Parse result — pattern-match on this, never catch exceptions.
sealed class MoneyParseResult {
  const MoneyParseResult();
}

final class MoneyParseSuccess extends MoneyParseResult {
  const MoneyParseSuccess(this.value);
  final Money value;
}

final class MoneyParseEmpty extends MoneyParseResult {
  const MoneyParseEmpty();
}

final class MoneyParseInvalidFormat extends MoneyParseResult {
  const MoneyParseInvalidFormat();
}

final class MoneyParseNegative extends MoneyParseResult {
  const MoneyParseNegative();
}

final class MoneyParseTooManyDecimals extends MoneyParseResult {
  const MoneyParseTooManyDecimals();
}
