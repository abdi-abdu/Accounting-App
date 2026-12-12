import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/stock/domain/fifo_calculator.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';

void main() {
  group('FIFO allocation', () {
    test('single batch - full allocation', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(10000), // 10 units
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(5000), // 5 units
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      expect(allocated.allocations.length, 1);
      expect(allocated.allocations[0].batchId, 'batch1');
      expect(allocated.allocations[0].quantity.milli, 5000);
      expect(allocated.allocations[0].costPerUnit.santim, 500);
      expect(allocated.totalCost.santim, 2500); // 5 * 5.00 = 25.00
    });

    test('single batch - exact exhaustion', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(5000), // 5 units
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime(2024, 1, 1),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(5000), // 5 units
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      expect(allocated.allocations.length, 1);
      expect(allocated.allocations[0].quantity.milli, 5000);
      expect(allocated.totalCost.santim, 5000); // 5 * 10.00 = 50.00
    });

    test('spanning two batches', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(3000), // 3 units
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
        FifoBatch(
          id: 'batch2',
          remaining: Quantity.fromMilli(5000), // 5 units
          costPerUnit: const Money.fromSantim(600),
          receivedAt: DateTime(2024, 1, 2),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(5000), // 5 units
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      expect(allocated.allocations.length, 2);
      
      // First 3 from batch1
      expect(allocated.allocations[0].batchId, 'batch1');
      expect(allocated.allocations[0].quantity.milli, 3000);
      expect(allocated.allocations[0].lineCost.santim, 1500); // 3 * 5.00
      
      // Next 2 from batch2
      expect(allocated.allocations[1].batchId, 'batch2');
      expect(allocated.allocations[1].quantity.milli, 2000);
      expect(allocated.allocations[1].lineCost.santim, 1200); // 2 * 6.00
      
      // Total: 15.00 + 12.00 = 27.00
      expect(allocated.totalCost.santim, 2700);
    });

    test('spanning three batches', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(2000), // 2 units
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
        FifoBatch(
          id: 'batch2',
          remaining: Quantity.fromMilli(3000), // 3 units
          costPerUnit: const Money.fromSantim(600),
          receivedAt: DateTime(2024, 1, 2),
        ),
        FifoBatch(
          id: 'batch3',
          remaining: Quantity.fromMilli(5000), // 5 units
          costPerUnit: const Money.fromSantim(700),
          receivedAt: DateTime(2024, 1, 3),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(8000), // 8 units
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      expect(allocated.allocations.length, 3);
      expect(allocated.allocations[0].quantity.milli, 2000); // from batch1
      expect(allocated.allocations[1].quantity.milli, 3000); // from batch2
      expect(allocated.allocations[2].quantity.milli, 3000); // from batch3
      
      // Total: (2*5) + (3*6) + (3*7) = 10 + 18 + 21 = 49.00
      expect(allocated.totalCost.santim, 4900);
    });

    test('insufficient stock', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(3000), // 3 units
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(5000), // 5 units
      );

      expect(result, isA<FifoInsufficientStock>());
      final insufficient = result as FifoInsufficientStock;
      
      expect(insufficient.available.milli, 3000);
      expect(insufficient.shortfall.milli, 2000);
    });

    test('zero-remaining batches are skipped', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.zero,
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
        FifoBatch(
          id: 'batch2',
          remaining: Quantity.fromMilli(5000), // 5 units
          costPerUnit: const Money.fromSantim(600),
          receivedAt: DateTime(2024, 1, 2),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(3000), // 3 units
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      expect(allocated.allocations.length, 1);
      expect(allocated.allocations[0].batchId, 'batch2');
    });

    test('unsorted input list is sorted by FIFO', () {
      final batches = [
        FifoBatch(
          id: 'batch3',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(700),
          receivedAt: DateTime(2024, 1, 3),
        ),
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
        FifoBatch(
          id: 'batch2',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(600),
          receivedAt: DateTime(2024, 1, 2),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(10000), // 10 units
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      // Should allocate from oldest first
      expect(allocated.allocations[0].batchId, 'batch1');
      expect(allocated.allocations[1].batchId, 'batch2');
    });

    test('equal receivedAt dates use id as tie-breaker', () {
      final sameDate = DateTime(2024, 1, 1);
      final batches = [
        FifoBatch(
          id: 'batch-c',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(700),
          receivedAt: sameDate,
        ),
        FifoBatch(
          id: 'batch-a',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(500),
          receivedAt: sameDate,
        ),
        FifoBatch(
          id: 'batch-b',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(600),
          receivedAt: sameDate,
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(10000), // 10 units
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      // Should allocate by id order (alphabetical)
      expect(allocated.allocations[0].batchId, 'batch-a');
      expect(allocated.allocations[1].batchId, 'batch-b');
    });

    test('fractional quantities', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(2500), // 2.5 kg
          costPerUnit: const Money.fromSantim(1000),
          receivedAt: DateTime(2024, 1, 1),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(1250), // 1.25 kg
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      expect(allocated.allocations[0].quantity.milli, 1250);
      expect(allocated.totalCost.santim, 1250); // 1.25 * 10.00 = 12.50
    });

    test('rounding across allocations - each allocation rounds separately', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(1), // 0.001 units
          costPerUnit: const Money.fromSantim(1001), // 10.01 Birr
          receivedAt: DateTime(2024, 1, 1),
        ),
        FifoBatch(
          id: 'batch2',
          remaining: Quantity.fromMilli(1000), // 1 unit
          costPerUnit: const Money.fromSantim(1001), // 10.01 Birr
          receivedAt: DateTime(2024, 1, 2),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(2), // 0.002 units - must span both batches
      );

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      expect(allocated.allocations.length, 2);
      // First allocation: 1001 santim * 1 milli / 1000 = 1.001 → rounds to 1
      expect(allocated.allocations[0].lineCost.santim, 1);
      // Second allocation: 1001 santim * 1 milli / 1000 = 1.001 → rounds to 1
      expect(allocated.allocations[1].lineCost.santim, 1);
      expect(allocated.totalCost.santim, 2); // Sum of rounded values
    });

    test('zero request is invalid', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.zero,
      );

      expect(result, isA<FifoInvalidRequest>());
    });

    test('negative request is invalid', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(5000),
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
      ];

      final result = allocateFifo(
        batches: batches,
        requested: Quantity.fromMilli(-1000),
      );

      expect(result, isA<FifoInvalidRequest>());
    });

    test('allocated quantities sum exactly to requested', () {
      final batches = [
        FifoBatch(
          id: 'batch1',
          remaining: Quantity.fromMilli(3333), // 3.333 units
          costPerUnit: const Money.fromSantim(500),
          receivedAt: DateTime(2024, 1, 1),
        ),
        FifoBatch(
          id: 'batch2',
          remaining: Quantity.fromMilli(6667), // 6.667 units
          costPerUnit: const Money.fromSantim(600),
          receivedAt: DateTime(2024, 1, 2),
        ),
      ];

      final requested = Quantity.fromMilli(8000); // 8 units
      final result = allocateFifo(batches: batches, requested: requested);

      expect(result, isA<FifoAllocated>());
      final allocated = result as FifoAllocated;
      
      // Sum all allocated quantities
      var sum = Quantity.zero;
      for (final alloc in allocated.allocations) {
        sum = sum + alloc.quantity;
      }
      
      expect(sum.milli, requested.milli);
    });
  });

  group('FIFO property-based tests', () {
    test('random batch sets always allocate exactly the requested amount', () {
      final random = Random(42); // Fixed seed for reproducibility
      
      for (var testCase = 0; testCase < 50; testCase++) {
        // Generate 1-10 random batches
        final batchCount = 1 + random.nextInt(10);
        final batches = <FifoBatch>[];
        
        var totalAvailable = 0;
        for (var i = 0; i < batchCount; i++) {
          final remaining = 1000 + random.nextInt(10000); // 1-11 units (in milli)
          totalAvailable += remaining;
          
          batches.add(FifoBatch(
            id: 'batch-$i',
            remaining: Quantity.fromMilli(remaining),
            costPerUnit: Money.fromSantim(100 + random.nextInt(10000)), // 1-100 Birr
            receivedAt: DateTime(2024, 1, 1 + i),
          ));
        }
        
        // Request a random amount that's available
        final requestedMilli = 1 + random.nextInt(totalAvailable);
        final requested = Quantity.fromMilli(requestedMilli);
        
        final result = allocateFifo(batches: batches, requested: requested);
        
        expect(result, isA<FifoAllocated>(), 
            reason: 'Test case $testCase should allocate successfully');
        
        final allocated = result as FifoAllocated;
        
        // Verify sum equals request
        var sum = Quantity.zero;
        for (final alloc in allocated.allocations) {
          sum = sum + alloc.quantity;
        }
        
        expect(sum.milli, requested.milli,
            reason: 'Test case $testCase: allocated sum must equal request');
        
        // Verify no allocation exceeds its batch's remaining
        for (final alloc in allocated.allocations) {
          final batch = batches.firstWhere((b) => b.id == alloc.batchId);
          expect(alloc.quantity.milli <= batch.remaining.milli, true,
              reason: 'Test case $testCase: allocation cannot exceed batch remaining');
        }
      }
    });

    test('random insufficient stock cases return correct shortfall', () {
      final random = Random(43); // Different seed
      
      for (var testCase = 0; testCase < 20; testCase++) {
        // Generate batches with known total
        final batchCount = 1 + random.nextInt(5);
        final batches = <FifoBatch>[];
        
        var totalAvailable = 0;
        for (var i = 0; i < batchCount; i++) {
          final remaining = 1000 + random.nextInt(5000);
          totalAvailable += remaining;
          
          batches.add(FifoBatch(
            id: 'batch-$i',
            remaining: Quantity.fromMilli(remaining),
            costPerUnit: const Money.fromSantim(500),
            receivedAt: DateTime(2024, 1, 1 + i),
          ));
        }
        
        // Request more than available
        final requestedMilli = totalAvailable + 1 + random.nextInt(5000);
        final requested = Quantity.fromMilli(requestedMilli);
        
        final result = allocateFifo(batches: batches, requested: requested);
        
        expect(result, isA<FifoInsufficientStock>(),
            reason: 'Test case $testCase should report insufficient stock');
        
        final insufficient = result as FifoInsufficientStock;
        
        expect(insufficient.available.milli, totalAvailable);
        expect(insufficient.shortfall.milli, requestedMilli - totalAvailable);
      }
    });
  });
}
