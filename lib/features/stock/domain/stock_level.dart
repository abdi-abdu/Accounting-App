import '../../../shared_models/quantity.dart';
import 'stock_batch.dart';

/// Stock level classification for an item (UC-12: low stock alerts).
enum StockStatus {
  /// No stock remaining (total == 0).
  outOfStock,
  
  /// Stock is at or below the reorder threshold (threshold > 0 and total <= threshold).
  low,
  
  /// Stock is above the threshold or threshold is zero (no alert).
  ok,
}

/// Calculates the total remaining stock from a list of batches (Rule 1).
///
/// Sums the remaining quantity of all NON-VOIDED batches. Voided batches
/// are excluded from stock calculations — they represent mistaken entries
/// that have been corrected.
Quantity totalStockFor(List<StockBatch> batches) {
  int totalMilli = 0;
  
  for (final batch in batches) {
    if (!batch.isVoided) {
      totalMilli += batch.quantityRemaining.milli;
    }
  }
  
  return Quantity.fromMilli(totalMilli);
}

/// Classifies the stock level for an item based on batches and threshold (UC-12).
///
/// Rules:
/// - OUT_OF_STOCK: total remaining == 0
/// - LOW: threshold > 0 AND total <= threshold
/// - OK: otherwise (includes the case where threshold == 0, which never triggers "low")
StockStatus classifyStockLevel({
  required List<StockBatch> batches,
  required Quantity reorderThreshold,
}) {
  final total = totalStockFor(batches);
  
  // Out of stock
  if (total.isZero) {
    return StockStatus.outOfStock;
  }
  
  // Low stock: threshold must be > 0 and total must be <= threshold
  if (!reorderThreshold.isZero && total.milli <= reorderThreshold.milli) {
    return StockStatus.low;
  }
  
  // Otherwise OK
  return StockStatus.ok;
}
