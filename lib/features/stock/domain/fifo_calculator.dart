/// FIFO (First-In, First-Out) allocation calculator for stock batches.
///
/// No Flutter or Drift imports — pure Dart business logic only.
library;

import '../../../shared_models/money.dart';
import '../../../shared_models/money_quantity.dart';
import '../../../shared_models/quantity.dart';

/// A batch available for FIFO allocation.
class FifoBatch {
  const FifoBatch({
    required this.id,
    required this.remaining,
    required this.costPerUnit,
    required this.receivedAt,
  });

  final String id;
  final Quantity remaining;
  final Money costPerUnit;
  final DateTime receivedAt;
}

/// A single allocation from a batch.
class FifoAllocation {
  const FifoAllocation({
    required this.batchId,
    required this.quantity,
    required this.costPerUnit,
    required this.lineCost,
  });

  final String batchId;
  final Quantity quantity;
  final Money costPerUnit;
  final Money lineCost;
}

/// Result of FIFO allocation.
sealed class FifoAllocationResult {}

/// Successful allocation with detailed line items.
///
/// Each allocation's lineCost is calculated using Money.timesQuantity (which
/// rounds half-up per allocation), then all lineCosts are summed to produce
/// the totalCost. This means rounding happens at the allocation level, not
/// at the final total.
final class FifoAllocated extends FifoAllocationResult {
  FifoAllocated({
    required this.allocations,
    required this.totalCost,
  });

  final List<FifoAllocation> allocations;
  final Money totalCost;
}

/// Insufficient stock to fulfill the request.
final class FifoInsufficientStock extends FifoAllocationResult {
  FifoInsufficientStock({
    required this.available,
    required this.shortfall,
  });

  final Quantity available;
  final Quantity shortfall;
}

/// Invalid request (zero or negative quantity).
final class FifoInvalidRequest extends FifoAllocationResult {}

/// Allocates a requested quantity from batches using FIFO.
///
/// Rules:
/// - Oldest receivedAt first; ties broken by id for determinism
/// - Batches with zero remaining are skipped
/// - Caller must exclude voided batches before calling this function
/// - Sum of allocated quantities equals requested quantity exactly
///
/// Returns:
/// - FifoAllocated: list of allocations and total cost
/// - FifoInsufficientStock: available quantity and shortfall
/// - FifoInvalidRequest: when requested quantity is zero or negative
FifoAllocationResult allocateFifo({
  required List<FifoBatch> batches,
  required Quantity requested,
}) {
  // Validate request
  if (requested.isZero || requested.isNegative) {
    return FifoInvalidRequest();
  }

  // Filter out batches with zero remaining and sort by FIFO order
  final availableBatches = batches
      .where((b) => !b.remaining.isZero && b.remaining > Quantity.zero)
      .toList()
    ..sort((a, b) {
      final dateCompare = a.receivedAt.compareTo(b.receivedAt);
      if (dateCompare != 0) return dateCompare;
      // Tie-breaker: sort by id for determinism
      return a.id.compareTo(b.id);
    });

  // Calculate total available
  var totalAvailable = Quantity.zero;
  for (final batch in availableBatches) {
    totalAvailable = totalAvailable + batch.remaining;
  }

  // Check if sufficient stock
  if (totalAvailable < requested) {
    final shortfall = requested - totalAvailable;
    return FifoInsufficientStock(
      available: totalAvailable,
      shortfall: shortfall,
    );
  }

  // Allocate from batches in FIFO order
  final allocations = <FifoAllocation>[];
  var remaining = requested;

  for (final batch in availableBatches) {
    if (remaining.isZero) break;

    final toAllocate = remaining <= batch.remaining ? remaining : batch.remaining;
    
    // Calculate line cost using Money.timesQuantity (rounds per allocation)
    final lineCost = batch.costPerUnit.timesQuantity(toAllocate);
    
    allocations.add(FifoAllocation(
      batchId: batch.id,
      quantity: toAllocate,
      costPerUnit: batch.costPerUnit,
      lineCost: lineCost,
    ));

    remaining = remaining - toAllocate;
  }

  // Sum all line costs for total
  var totalCost = Money.zero;
  for (final allocation in allocations) {
    totalCost = totalCost + allocation.lineCost;
  }

  return FifoAllocated(
    allocations: allocations,
    totalCost: totalCost,
  );
}
