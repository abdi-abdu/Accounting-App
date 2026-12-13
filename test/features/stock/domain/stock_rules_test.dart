import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/stock/domain/stock_batch.dart';
import 'package:accountant_app/features/stock/domain/stock_rules.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';

void main() {
  group('validateStockBatch', () {
    test('valid batch passes all checks', () {
      final result = validateStockBatch(
        quantity: Quantity.fromMilli(5000), // 5 units
        costPerUnit: const Money.fromSantim(1000), // 10.00 Birr
        unit: 'piece',
      );

      expect(result, isA<StockBatchValid>());
    });

    test('zero quantity is rejected', () {
      final result = validateStockBatch(
        quantity: Quantity.zero,
        costPerUnit: const Money.fromSantim(1000),
        unit: 'piece',
      );

      expect(result, isA<StockBatchQuantityInvalid>());
    });

    test('negative quantity is rejected', () {
      final result = validateStockBatch(
        quantity: Quantity.fromMilli(-1000),
        costPerUnit: const Money.fromSantim(1000),
        unit: 'piece',
      );

      expect(result, isA<StockBatchQuantityInvalid>());
    });

    test('fractional quantity for countable unit is rejected', () {
      final result = validateStockBatch(
        quantity: Quantity.fromMilli(2500), // 2.5 pieces
        costPerUnit: const Money.fromSantim(1000),
        unit: 'piece',
      );

      expect(result, isA<StockBatchQuantityInvalid>());
    });

    test('fractional quantity for measurable unit is allowed', () {
      final result = validateStockBatch(
        quantity: Quantity.fromMilli(2500), // 2.5 kg
        costPerUnit: const Money.fromSantim(1000),
        unit: 'kg',
      );

      expect(result, isA<StockBatchValid>());
    });

    test('zero cost is rejected', () {
      final result = validateStockBatch(
        quantity: Quantity.fromMilli(5000),
        costPerUnit: Money.zero,
        unit: 'piece',
      );

      expect(result, isA<StockBatchCostInvalid>());
    });

    test('negative cost is rejected', () {
      final result = validateStockBatch(
        quantity: Quantity.fromMilli(5000),
        costPerUnit: const Money.fromSantim(-1000),
        unit: 'piece',
      );

      expect(result, isA<StockBatchCostInvalid>());
    });
  });

  group('canVoidBatch', () {
    test('untouched non-voided batch can be voided', () {
      final batch = StockBatch(
        id: '1',
        businessId: 'biz',
        itemId: 'item',
        quantityReceived: Quantity.fromMilli(10000),
        quantityRemaining: Quantity.fromMilli(10000), // Untouched
        costPerUnit: const Money.fromSantim(1000),
        receivedAt: DateTime.now(),
        createdBy: 'user',
        isVoided: false,
        voidedAt: null,
      );

      final result = canVoidBatch(batch);
      expect(result, isA<CanVoid>());
    });

    test('already voided batch cannot be voided again', () {
      final batch = StockBatch(
        id: '1',
        businessId: 'biz',
        itemId: 'item',
        quantityReceived: Quantity.fromMilli(10000),
        quantityRemaining: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(1000),
        receivedAt: DateTime.now(),
        createdBy: 'user',
        isVoided: true,
        voidedAt: DateTime.now(),
      );

      final result = canVoidBatch(batch);
      expect(result, isA<CannotVoidAlreadyVoided>());
    });

    test('partially consumed batch cannot be voided', () {
      final batch = StockBatch(
        id: '1',
        businessId: 'biz',
        itemId: 'item',
        quantityReceived: Quantity.fromMilli(10000),
        quantityRemaining: Quantity.fromMilli(5000), // Partially consumed
        costPerUnit: const Money.fromSantim(1000),
        receivedAt: DateTime.now(),
        createdBy: 'user',
        isVoided: false,
        voidedAt: null,
      );

      final result = canVoidBatch(batch);
      expect(result, isA<CannotVoidPartiallyConsumed>());
    });

    test('fully consumed batch cannot be voided', () {
      final batch = StockBatch(
        id: '1',
        businessId: 'biz',
        itemId: 'item',
        quantityReceived: Quantity.fromMilli(10000),
        quantityRemaining: Quantity.zero, // Fully consumed
        costPerUnit: const Money.fromSantim(1000),
        receivedAt: DateTime.now(),
        createdBy: 'user',
        isVoided: false,
        voidedAt: null,
      );

      final result = canVoidBatch(batch);
      expect(result, isA<CannotVoidPartiallyConsumed>());
    });
  });
}
