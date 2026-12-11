import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/shared_models/money.dart';

void main() {
  group('Money', () {
    group('parse', () {
      test('parses whole birr', () {
        final result = Money.parse('12');
        expect(result, isA<MoneyParseSuccess>());
        final value = (result as MoneyParseSuccess).value;
        expect(value.santim, 1200);
        expect(value.toDisplayString(), '12.00');
      });

      test('parses birr with two decimals', () {
        final result = Money.parse('12.50');
        expect(result, isA<MoneyParseSuccess>());
        final value = (result as MoneyParseSuccess).value;
        expect(value.santim, 1250);
        expect(value.toDisplayString(), '12.50');
      });

      test('parses birr with one decimal', () {
        final result = Money.parse('0.5');
        expect(result, isA<MoneyParseSuccess>());
        final value = (result as MoneyParseSuccess).value;
        expect(value.santim, 50);
        expect(value.toDisplayString(), '0.50');
      });

      test('parses zero', () {
        final result = Money.parse('0');
        expect(result, isA<MoneyParseSuccess>());
        final value = (result as MoneyParseSuccess).value;
        expect(value.santim, 0);
        expect(value.isZero, true);
      });

      test('trims whitespace', () {
        final result = Money.parse('  12.50  ');
        expect(result, isA<MoneyParseSuccess>());
        expect((result as MoneyParseSuccess).value.santim, 1250);
      });

      test('rejects empty string', () {
        expect(Money.parse(''), isA<MoneyParseEmpty>());
        expect(Money.parse('   '), isA<MoneyParseEmpty>());
      });

      test('rejects negative numbers', () {
        expect(Money.parse('-12.50'), isA<MoneyParseNegative>());
      });

      test('rejects commas', () {
        expect(Money.parse('1,250'), isA<MoneyParseInvalidFormat>());
      });

      test('rejects more than 2 decimals', () {
        expect(Money.parse('12.505'), isA<MoneyParseTooManyDecimals>());
      });

      test('rejects multiple dots', () {
        expect(Money.parse('12.50.00'), isA<MoneyParseInvalidFormat>());
      });

      test('rejects non-numeric characters', () {
        expect(Money.parse('12abc'), isA<MoneyParseInvalidFormat>());
        expect(Money.parse('12.5x'), isA<MoneyParseInvalidFormat>());
      });
    });

    group('fromSantim', () {
      test('creates from santim', () {
        const money = Money.fromSantim(1250);
        expect(money.santim, 1250);
        expect(money.toDisplayString(), '12.50');
      });

      test('zero constant', () {
        expect(Money.zero.santim, 0);
        expect(Money.zero.isZero, true);
      });
    });

    group('fromSupabaseNumeric', () {
      test('converts from int', () {
        final money = Money.fromSupabaseNumeric(12);
        expect(money.santim, 1200);
      });

      test('converts from double', () {
        final money = Money.fromSupabaseNumeric(12.50);
        expect(money.santim, 1250);
      });

      test('converts from string', () {
        final money = Money.fromSupabaseNumeric('12.50');
        expect(money.santim, 1250);
      });

      test('rounds to nearest santim', () {
        final money = Money.fromSupabaseNumeric(12.505);
        expect(money.santim, 1251); // rounds up
      });

      test('handles invalid string as zero', () {
        final money = Money.fromSupabaseNumeric('invalid');
        expect(money.santim, 0);
      });

      test('handles null as zero', () {
        final money = Money.fromSupabaseNumeric(null);
        expect(money.santim, 0);
      });
    });

    group('toSupabaseString', () {
      test('produces decimal string with 2 places', () {
        expect(const Money.fromSantim(1250).toSupabaseString(), '12.50');
        expect(const Money.fromSantim(1200).toSupabaseString(), '12.00');
        expect(const Money.fromSantim(5).toSupabaseString(), '0.05');
      });
    });

    group('arithmetic', () {
      test('addition', () {
        const a = Money.fromSantim(1000);
        const b = Money.fromSantim(500);
        final result = a + b;
        expect(result.santim, 1500);
      });

      test('subtraction', () {
        const a = Money.fromSantim(1500);
        const b = Money.fromSantim(500);
        final result = a - b;
        expect(result.santim, 1000);
      });

      test('0.1 + 0.2 stays exact (no floating-point error)', () {
        // In floating-point: 0.1 + 0.2 = 0.30000000000000004
        // With Money: 10 santim + 20 santim = 30 santim exactly
        final a = Money.parse('0.10') as MoneyParseSuccess;
        final b = Money.parse('0.20') as MoneyParseSuccess;
        final result = a.value + b.value;
        expect(result.santim, 30);
        expect(result.toDisplayString(), '0.30');
      });
    });

    group('comparison', () {
      test('equality', () {
        const a = Money.fromSantim(1250);
        const b = Money.fromSantim(1250);
        expect(a, equals(b));
      });

      test('less than', () {
        const a = Money.fromSantim(1000);
        const b = Money.fromSantim(1500);
        expect(a < b, true);
        expect(a <= b, true);
      });

      test('greater than', () {
        const a = Money.fromSantim(1500);
        const b = Money.fromSantim(1000);
        expect(a > b, true);
        expect(a >= b, true);
      });

      test('compareTo', () {
        const a = Money.fromSantim(1000);
        const b = Money.fromSantim(1500);
        expect(a.compareTo(b), lessThan(0));
        expect(b.compareTo(a), greaterThan(0));
        expect(a.compareTo(a), 0);
      });

      test('isNegative', () {
        const positive = Money.fromSantim(1000);
        const negative = Money.fromSantim(-1000);
        expect(positive.isNegative, false);
        expect(negative.isNegative, true);
      });
    });

    group('round trips', () {
      test('parse → toSupabaseString → fromSupabaseNumeric', () {
        const input = '12.50';
        final parsed = Money.parse(input) as MoneyParseSuccess;
        final supabaseString = parsed.value.toSupabaseString();
        final reconstructed = Money.fromSupabaseNumeric(supabaseString);
        expect(reconstructed.santim, parsed.value.santim);
      });

      test('fromSantim → toDisplayString → parse', () {
        const original = Money.fromSantim(1250);
        final displayString = original.toDisplayString();
        final parsed = Money.parse(displayString) as MoneyParseSuccess;
        expect(parsed.value.santim, original.santim);
      });
    });
  });
}
