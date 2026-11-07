import 'package:drift/drift.dart';

/// Local Drift table for item categories (UC-04).
///
/// @DataClassName avoids a name clash with the domain entity `Category`
/// in lib/features/categories/domain/category.dart.
///
/// Columns map 1-to-1 with the Supabase `categories` table columns, plus
/// a client-side `synced` flag that tracks whether this row has been
/// successfully pushed to Supabase (see CategoryRepository).
@DataClassName('CategoryRow')
class CategoryRows extends Table {
  /// Client-generated UUID (package:uuid). Used as the PK both locally and
  /// in Supabase, so the same ID is used everywhere without a server round-trip.
  TextColumn get id => text()();

  /// Tenant scope — every row belongs to exactly one business (Rule 5).
  TextColumn get businessId => text()();

  TextColumn get name => text()();

  /// false = soft-deleted (UC-04 deactivate). Never hard-delete (Rule 4 analogue).
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// false = not yet pushed to Supabase. Set to true after a successful upsert.
  /// Never overwrite a synced=false row with a server pull (see CategoryRepository).
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
