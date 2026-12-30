import 'package:drift/drift.dart';

/// Local Drift table for inventory items (UC-05).
///
/// @DataClassName avoids a name clash with the domain entity `Item`
/// in lib/features/items/domain/item.dart.
///
/// Columns map 1-to-1 with the Supabase `items` table columns (Module 4 §2.7),
/// plus a client-side `synced` flag that tracks whether this row has been
/// successfully pushed to Supabase (see ItemRepository).
@DataClassName('ItemRow')
class ItemRows extends Table {
  /// Client-generated UUID (package:uuid). Used as the PK both locally and
  /// in Supabase.
  TextColumn get id => text()();

  /// Tenant scope — every row belongs to exactly one business (Rule 5).
  TextColumn get businessId => text()();

  /// FK to categories. Category may be deactivated, but the item keeps the reference.
  TextColumn get categoryId => text()();

  TextColumn get name => text()();

  /// Unit of measure: either a known key ('piece', 'kg', etc.) or custom text.
  TextColumn get unitOfMeasure => text()();

  /// Selling price stored as integer santim (1 Birr = 100 santim).
  /// Never double or num — always Money.fromSantim (Convention 8).
  IntColumn get sellingPriceSantim => integer()();

  /// For low-stock alerts (FR-10.1). Stored as integer milli-units (thousandths).
  /// Never double or num — always Quantity.fromMilli (Convention 9).
  IntColumn get reorderThresholdMilli => integer().withDefault(const Constant(0))();

  /// Reserved field — not exposed in the UI for UC-05 (Phase 2).
  TextColumn get barcode => text().nullable()();

  /// Legacy field — reserved, not exposed in the UI for UC-05 (Phase 2).
  TextColumn get imageUrl => text().nullable()();

  /// Supabase Storage object path for the item's photo.
  /// Format: business_id/item_id/photo_<unique-id>.jpg
  /// Null if no photo uploaded. Photos remain online-only (never synced offline).
  TextColumn get imagePath => text().nullable()();

  /// false = soft-deleted (UC-05 deactivate). Never hard-delete (Rule 4 analogue).
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// false = not yet pushed to Supabase. Set to true after a successful upsert.
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
