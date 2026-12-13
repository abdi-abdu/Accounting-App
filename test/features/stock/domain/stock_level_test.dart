import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/stock/domain/stock_batch.dart';
import 'package:accountant_app/features/stock/domain/stock_level.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';

void main() {
  group('totalStockFor', () {
    test('sums remaining quantities from non-voided batches', () {
      final batches = [
        StockBatch(
          id: '1',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(10000),
          quantityRemaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
        StockBatch(
          id: '2',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(8000),
          quantityRemaining: Quantity.fromMilli(3000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
      ];

      final total = totalStockFor(batches);
      expect(total.milli, 8000); // 5000 + 3000
    });

    test('excludes voided batches from sum', () {
      final batches = [
        StockBatch(
          id: '1',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(10000),
          quantityRemaining: Quantity.fromMilli(10000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: true, // Voided
          voidedAt: DateTime.now(),
        ),
        StockBatch(
          id: '2',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(5000),
          quantityRemaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
      ];

      final total = totalStockFor(batches);
      expect(total.milli, 5000); // Only the non-voided batch
    });

    test('returns zero when all batches are voided', () {
      final batches = [
        StockBatch(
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
        ),
      ];

      final total = totalStockFor(batches);
      expect(total.isZero, true);
    });

    test('returns zero when list is empty', () {
      final total = totalStockFor([]);
      expect(total.isZero, true);
    });
  });

  group('classifyStockLevel', () {
    test('classifies as outOfStock when total is zero', () {
      final batches = [
        StockBatch(
          id: '1',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(10000),
          quantityRemaining: Quantity.zero,
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
      ];

      final status = classifyStockLevel(
        batches: batches,
        reorderThreshold: Quantity.fromMilli(2000),
      );

      expect(status, StockStatus.outOfStock);
    });

    test('classifies as low when threshold > 0 and total <= threshold', () {
      final batches = [
        StockBatch(
          id: '1',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(10000),
          quantityRemaining: Quantity.fromMilli(2000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
      ];

      final status = classifyStockLevel(
        batches: batches,
        reorderThreshold: Quantity.fromMilli(2000),
      );

      expect(status, StockStatus.low);
    });

    test('classifies as low when total exactly equals threshold', () {
      final batches = [
        StockBatch(
          id: '1',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(10000),
          quantityRemaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
      ];

      final status = classifyStockLevel(
        batches: batches,
        reorderThreshold: Quantity.fromMilli(5000), // Exactly at threshold
      );

      expect(status, StockStatus.low);
    });

    test('classifies as ok when total > threshold', () {
      final batches = [
        StockBatch(
          id: '1',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(10000),
          quantityRemaining: Quantity.fromMilli(6000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
      ];

      final status = classifyStockLevel(
        batches: batches,
        reorderThreshold: Quantity.fromMilli(5000),
      );

      expect(status, StockStatus.ok);
    });

    test('classifies as ok when threshold is zero (never low)', () {
      final batches = [
        StockBatch(
          id: '1',
          businessId: 'biz',
          itemId: 'item',
          quantityReceived: Quantity.fromMilli(10000),
          quantityRemaining: Quantity.fromMilli(1000),
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime.now(),
          createdBy: 'user',
          isVoided: false,
          voidedAt: null,
        ),
      ];

      final status = classifyStockLevel(
        batches: batches,
        reorderThreshold: Quantity.zero, // Zero threshold never triggers low
      );

      expect(status, StockStatus.ok);
    });
  });
}
