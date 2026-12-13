import '../../../shared_models/money.dart';
import '../../../shared_models/quantity.dart';
import '../../items/domain/units_of_measure.dart';
import 'stock_batch.dart';

/// Validation result for creating a new stock batch.
sealed class StockBatchValidation {}

class StockBatchValid extends StockBatchValidation {}

class StockBatchQuantityInvalid extends StockBatchValidation {
  StockBatchQuantityInvalid(this.reason);
  final String reason;
}

class StockBatchCostInvalid extends StockBatchValidation {}

/// Validates a new stock batch before creation (UC-06).
///
/// Rules:
/// - Quantity must be greater than zero
/// - Quantity must respect the unit's fractional rules (e.g., countable units
///   like "piece" cannot have fractional quantities)
/// - Cost per unit must be greater than zero (this is a choice: we require
///   all batches to have a purchase cost to maintain FIFO costing integrity;
///   a future Staff goods-received workflow will use a separate requests table)
StockBatchValidation validateStockBatch({
  required Quantity quantity,
  required Money costPerUnit,
  required String unit,
}) {
  // Quantity must be positive
  if (quantity.isZero || quantity.isNegative) {
    return StockBatchQuantityInvalid('Quantity must be greater than zero');
  }

  // Quantity must be allowed for the unit (e.g., no fractional pieces)
  if (!quantityAllowedForUnit(quantity, unit)) {
    return StockBatchQuantityInvalid('Fractional quantities not allowed for this unit');
  }

  // Cost per unit must be positive (this is a choice: all batches require cost)
  if (costPerUnit.isZero || costPerUnit.isNegative) {
    return StockBatchCostInvalid();
  }

  return StockBatchValid();
}

/// Voiding validation result.
sealed class CanVoidResult {}

class CanVoid extends CanVoidResult {}

class CannotVoidAlreadyVoided extends CanVoidResult {}

class CannotVoidPartiallyConsumed extends CanVoidResult {}

/// Checks whether a batch can be voided (mistake correction).
///
/// Rules:
/// - Cannot void an already-voided batch
/// - Can only void an untouched batch (remaining == received)
CanVoidResult canVoidBatch(StockBatch batch) {
  if (batch.isVoided) {
    return CannotVoidAlreadyVoided();
  }

  if (batch.isTouched) {
    return CannotVoidPartiallyConsumed();
  }

  return CanVoid();
}
