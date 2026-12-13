import 'package:drift/drift.dart';

/// Stock batches table (UC-06, Rule 1 & 2: stock is a ledger, FIFO costing).
///
/// Each row represents a single batch of stock received, with its purchase cost
/// locked at time of entry. Current stock for an item = SUM(quantity_remaining)
/// across all non-voided batches for that item — never a stored quantity on items.
///
/// Owner-only writes (Convention 10): Staff devices never store or read cost.
@DataClassName('StockBatchRow')
class StockBatchRows extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get itemId => text()();
  
  /// Quantity originally received (in milli-units: 1 unit = 1000 milli).
  IntColumn get quantityReceivedMilli => integer()();
  
  /// Quantity remaining (in milli-units). Decrements as sales consume this batch.
  /// Can only decrease, never increase (enforced by Supabase trigger).
  IntColumn get quantityRemainingMilli => integer()();
  
  /// Purchase cost per unit (in santim: 1 Birr = 100 santim).
  /// NULLABLE: Staff devices store null here (they never see cost).
  /// Owner devices store the actual cost. The Supabase table is NOT NULL,
  /// but Staff reads come from stock_batches_staff_view which omits this column.
  IntColumn get purchaseCostSantim => integer().nullable()();
  
  DateTimeColumn get receivedAt => dateTime()();
  TextColumn get createdBy => text()();
  
  /// Marks this batch as voided (mistake correction). Voided batches are excluded
  /// from stock calculations and hidden from Staff via the staff view.
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
  
  DateTimeColumn get voidedAt => dateTime().nullable()();
  
  /// Whether this row has been synced to Supabase (false = pending sync).
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
