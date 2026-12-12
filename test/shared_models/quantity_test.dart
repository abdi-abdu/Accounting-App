import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/shared_models/quantity.dart';

void main() {
  group('Quantity parsing', () {
    test('parses whole numbers', () {
      final result = Quantity.parse('5');
      expect(result, isA<QuantityParseSuccess>());
      expect((result as QuantityParseSuccess).value.milli, 5000);
    });

    test('parses decimal with 1 place', () {
      final result = Quantity.parse('2.5');
      expect(result, isA<QuantityParseSuccess>());
      expect((result as QuantityParseSuccess).value.milli, 2500);
    });

    test('parses decimal with 2 places', () {
      final result = Quantity.parse('3.25');
      expect(result, isA<QuantityParseSuccess>());
      expect((result as QuantityParseSuccess).value.milli, 3250);
    });

    test('parses decimal with 3 places', () {
      final result = Quantity.parse('1.125');
      expect(result, isA<QuantityParseSuccess>());
      expect((result as QuantityParseSuccess).value.milli, 1125);
    });

    test('parses zero', () {
      final result = Quantity.parse('0');
      expect(result, isA<QuantityParseSuccess>());
      expect((result as QuantityParseSuccess).value.milli, 0);
    });

    test('parses decimal zero', () {
      final result = Quantity.parse('0.0');
      expect(result, isA<QuantityParseSuccess>());
      expect((result as QuantityParseSuccess).value.milli, 0);
    });

    test('rejects empty string', () {
      expect(Quantity.parse(''), isA<QuantityParseEmpty>());
      expect(Quantity.parse('  '), isA<QuantityParseEmpty>());
    });

    test('rejects negative values', () {
      expect(Quantity.parse('-5'), isA<QuantityParseNegative>());
      expect(Quantity.parse('-0.5'), isA<QuantityParseNegative>());
    });

    test('rejects commas', () {
      expect(Quantity.parse('1,000'), isA<QuantityParseInvalidFormat>());
      expect(Quantity.parse('1,000.5'), isA<QuantityParseInvalidFormat>());
    });

    test('rejects more than 3 decimal places', () {
      expect(Quantity.parse('1.1234'), isA<QuantityParseTooManyDecimals>());
      expect(Quantity.parse('0.12345'), isA<QuantityParseTooManyDecimals>());
    });

    test('rejects invalid formats', () {
      expect(Quantity.parse('abc'), isA<QuantityParseInvalidFormat>());
      expect(Quantity.parse('1.2.3'), isA<QuantityParseInvalidFormat>());
      expect(Quantity.parse('1..2'), isA<QuantityParseInvalidFormat>());
    });
  });

  group('Quantity display', () {
    test('displays whole numbers without decimals', () {
      expect(Quantity.fromMilli(5000).toDisplayString(), '5');
      expect(Quantity.fromMilli(100000).toDisplayString(), '100');
    });

    test('displays with 1 decimal place when needed', () {
      expect(Quantity.fromMilli(2500).toDisplayString(), '2.5');
      expect(Quantity.fromMilli(10).toDisplayString(), '0.01');
    });

    test('displays with 2 decimal places when needed', () {
      expect(Quantity.fromMilli(3250).toDisplayString(), '3.25');
      expect(Quantity.fromMilli(120).toDisplayString(), '0.12');
    });

    test('displays with 3 decimal places when needed', () {
      expect(Quantity.fromMilli(1125).toDisplayString(), '1.125');
      expect(Quantity.fromMilli(123).toDisplayString(), '0.123');
    });

    test('drops trailing zeros', () {
      expect(Quantity.fromMilli(2500).toDisplayString(), '2.5');
      expect(Quantity.fromMilli(3200).toDisplayString(), '3.2');
      expect(Quantity.fromMilli(5000).toDisplayString(), '5');
    });
  });

  group('Quantity round trips', () {
    test('parse → display round trip', () {
      final inputs = ['5', '2.5', '3.25', '1.125', '0', '0.1', '100.001'];
      for (final input in inputs) {
        final result = Quantity.parse(input);
        expect(result, isA<QuantityParseSuccess>());
        final quantity = (result as QuantityParseSuccess).value;
        expect(quantity.toDisplayString(), input);
      }
    });

    test('Supabase round trip', () {
      final quantity = Quantity.fromMilli(2500); // 2.5
      final supabaseStr = quantity.toSupabaseString();
      expect(supabaseStr, '2.500');
      
      final parsed = Quantity.fromSupabaseNumeric(supabaseStr);
      expect(parsed.milli, 2500);
    });
  });

  group('Quantity exact arithmetic', () {
    test('0.1 + 0.2 stays exact', () {
      final a = Quantity.parse('0.1') as QuantityParseSuccess;
      final b = Quantity.parse('0.2') as QuantityParseSuccess;
      final sum = a.value + b.value;
      
      expect(sum.milli, 300); // Exactly 0.3
      expect(sum.toDisplayString(), '0.3');
    });

    test('subtraction stays exact', () {
      final a = Quantity.parse('1.0') as QuantityParseSuccess;
      final b = Quantity.parse('0.3') as QuantityParseSuccess;
      final diff = a.value - b.value;
      
      expect(diff.milli, 700); // Exactly 0.7
      expect(diff.toDisplayString(), '0.7');
    });

    test('repeated additions stay exact', () {
      var sum = Quantity.zero;
      for (var i = 0; i < 10; i++) {
        final val = Quantity.parse('0.1') as QuantityParseSuccess;
        sum = sum + val.value;
      }
      
      expect(sum.milli, 1000); // Exactly 1.0
      expect(sum.toDisplayString(), '1');
    });
  });

  group('Quantity from Supabase values', () {
    test('converts integer', () {
      expect(Quantity.fromSupabaseNumeric(5).milli, 5000);
      expect(Quantity.fromSupabaseNumeric(0).milli, 0);
    });

    test('converts numeric string', () {
      expect(Quantity.fromSupabaseNumeric('2.5').milli, 2500);
      expect(Quantity.fromSupabaseNumeric('3.250').milli, 3250);
      expect(Quantity.fromSupabaseNumeric('1.125').milli, 1125);
    });

    test('converts double (via string)', () {
      expect(Quantity.fromSupabaseNumeric(2.5).milli, 2500);
      expect(Quantity.fromSupabaseNumeric(3.25).milli, 3250);
    });

    test('rounds to nearest thousandth (half-up)', () {
      expect(Quantity.fromSupabaseNumeric('1.2345').milli, 1235); // rounds up
      expect(Quantity.fromSupabaseNumeric('1.2344').milli, 1234); // rounds down
      expect(Quantity.fromSupabaseNumeric('1.2335').milli, 1234); // rounds up
    });

    test('handles null as zero', () {
      expect(Quantity.fromSupabaseNumeric(null).milli, 0);
    });
  });

  group('Quantity comparisons', () {
    test('equality', () {
      expect(Quantity.fromMilli(1000), equals(Quantity.fromMilli(1000)));
      expect(Quantity.fromMilli(1000) == Quantity.fromMilli(1001), false);
    });

    test('less than', () {
      expect(Quantity.fromMilli(500) < Quantity.fromMilli(1000), true);
      expect(Quantity.fromMilli(1000) < Quantity.fromMilli(500), false);
      expect(Quantity.fromMilli(1000) < Quantity.fromMilli(1000), false);
    });

    test('greater than', () {
      expect(Quantity.fromMilli(1000) > Quantity.fromMilli(500), true);
      expect(Quantity.fromMilli(500) > Quantity.fromMilli(1000), false);
      expect(Quantity.fromMilli(1000) > Quantity.fromMilli(1000), false);
    });

    test('compareTo', () {
      expect(Quantity.fromMilli(500).compareTo(Quantity.fromMilli(1000)), -1);
      expect(Quantity.fromMilli(1000).compareTo(Quantity.fromMilli(500)), 1);
      expect(Quantity.fromMilli(1000).compareTo(Quantity.fromMilli(1000)), 0);
    });
  });

  group('Quantity properties', () {
    test('isZero', () {
      expect(Quantity.zero.isZero, true);
      expect(Quantity.fromMilli(0).isZero, true);
      expect(Quantity.fromMilli(1).isZero, false);
    });

    test('isNegative', () {
      expect(Quantity.fromMilli(-1).isNegative, true);
      expect(Quantity.fromMilli(0).isNegative, false);
      expect(Quantity.fromMilli(1).isNegative, false);
    });

    test('isWhole', () {
      expect(Quantity.fromMilli(5000).isWhole, true);
      expect(Quantity.fromMilli(0).isWhole, true);
      expect(Quantity.fromMilli(2500).isWhole, false);
      expect(Quantity.fromMilli(1001).isWhole, false);
    });
  });

  group('Quantity Supabase string format', () {
    test('always has exactly 3 decimal places', () {
      expect(Quantity.fromMilli(5000).toSupabaseString(), '5.000');
      expect(Quantity.fromMilli(2500).toSupabaseString(), '2.500');
      expect(Quantity.fromMilli(3250).toSupabaseString(), '3.250');
      expect(Quantity.fromMilli(1125).toSupabaseString(), '1.125');
      expect(Quantity.fromMilli(0).toSupabaseString(), '0.000');
    });
  });
}
