import '../../../shared_models/money.dart';
import '../../../shared_models/quantity.dart';

/// A single batch of stock received for an item (UC-06, Rule 1 & 2).
///
/// Plain domain entity — no Drift dependencies. Repositories convert between
/// StockBatchRow (Drift) and StockBatch (domain). UI code always works with
/// StockBatch.
class StockBatch {
  const StockBatch({
    required this.id,
    required this.businessId,
    required this.itemId,
    required this.quantityReceived,
    required this.quantityRemaining,
    this.costPerUnit, // Nullable: Staff devices never see/store cost
    required this.receivedAt,
    required this.createdBy,
    required this.isVoided,
    this.voidedAt,
  });

  final String id;
  final String businessId;
  final String itemId;
  final Quantity quantityReceived;
  final Quantity quantityRemaining;
  final Money? costPerUnit; // null for Staff devices (Convention 10)
  final DateTime receivedAt;
  final String createdBy;
  final bool isVoided;
  final DateTime? voidedAt;

  /// Whether this batch has been touched (i.e., some quantity consumed).
  bool get isTouched => quantityRemaining.milli != quantityReceived.milli;

  /// Whether this batch is completely consumed.
  bool get isFullyConsumed => quantityRemaining.milli == 0;

  StockBatch copyWith({
    String? id,
    String? businessId,
    String? itemId,
    Quantity? quantityReceived,
    Quantity? quantityRemaining,
    Money? costPerUnit,
    DateTime? receivedAt,
    String? createdBy,
    bool? isVoided,
    DateTime? voidedAt,
  }) {
    return StockBatch(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      itemId: itemId ?? this.itemId,
      quantityReceived: quantityReceived ?? this.quantityReceived,
      quantityRemaining: quantityRemaining ?? this.quantityRemaining,
      costPerUnit: costPerUnit ?? this.costPerUnit,
      receivedAt: receivedAt ?? this.receivedAt,
      createdBy: createdBy ?? this.createdBy,
      isVoided: isVoided ?? this.isVoided,
      voidedAt: voidedAt ?? this.voidedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockBatch &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          businessId == other.businessId &&
          itemId == other.itemId &&
          quantityReceived == other.quantityReceived &&
          quantityRemaining == other.quantityRemaining &&
          costPerUnit == other.costPerUnit &&
          receivedAt == other.receivedAt &&
          createdBy == other.createdBy &&
          isVoided == other.isVoided &&
          voidedAt == other.voidedAt;

  @override
  int get hashCode => Object.hash(
        id,
        businessId,
        itemId,
        quantityReceived,
        quantityRemaining,
        costPerUnit,
        receivedAt,
        createdBy,
        isVoided,
        voidedAt,
      );

  @override
  String toString() {
    return 'StockBatch(id: $id, itemId: $itemId, '
        'received: $quantityReceived, remaining: $quantityRemaining, '
        'cost: $costPerUnit, receivedAt: $receivedAt, '
        'isVoided: $isVoided)';
  }
}
