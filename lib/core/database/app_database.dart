import 'package:drift/drift.dart';

import 'connection/connection_native.dart'
    if (dart.library.js_interop) 'connection/connection_web.dart' as impl;
import 'tables/categories_table.dart';
import 'tables/items_table.dart';
import 'tables/stock_batches_table.dart';

part 'app_database.g.dart';

/// Placeholder table so Drift's code generator has something to build
/// against in Phase 0. Kept here until the first real feature's tables
/// fully replace the need for it (Phase 2+).
class SchemaVersionMeta extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get version => integer()();
}

/// SQL statements for migrating items table from v3 to v4.
///
/// Converts reorder_threshold from REAL to INTEGER (milli-units).
/// This is the single source of truth for the migration, used by both
/// the Drift onUpgrade logic and the test suite.
const List<String> itemsV3ToV4Statements = [
  // Step 1: Add the new integer column for milli-units
  'ALTER TABLE item_rows ADD COLUMN reorder_threshold_milli INTEGER NOT NULL DEFAULT 0',

  // Step 2: Transform data: multiply by 1000 and round
  'UPDATE item_rows SET reorder_threshold_milli = CAST(ROUND(reorder_threshold * 1000) AS INTEGER)',

  // Step 3: Create new table without the old column
  '''
  CREATE TABLE item_rows_new (
    id TEXT NOT NULL PRIMARY KEY,
    business_id TEXT NOT NULL,
    category_id TEXT NOT NULL,
    name TEXT NOT NULL,
    unit_of_measure TEXT NOT NULL,
    selling_price_santim INTEGER NOT NULL,
    reorder_threshold_milli INTEGER NOT NULL DEFAULT 0,
    barcode TEXT,
    image_url TEXT,
    is_active INTEGER NOT NULL DEFAULT 1,
    synced INTEGER NOT NULL DEFAULT 0
  )
  ''',

  // Step 4: Copy all data to new table
  '''
  INSERT INTO item_rows_new SELECT
    id, business_id, category_id, name, unit_of_measure,
    selling_price_santim, reorder_threshold_milli,
    barcode, image_url, is_active, synced
  FROM item_rows
  ''',

  // Step 5: Drop old table
  'DROP TABLE item_rows',

  // Step 6: Rename new table to original name
  'ALTER TABLE item_rows_new RENAME TO item_rows',
];

/// Platform-conditional local database (Module 5, §1a):
/// - Web: Drift over WASM SQLite + OPFS/IndexedDB, no at-rest encryption
///        (accepted limitation — OPFS requires COOP/COEP headers; in dev
///        without those headers, drift falls back to sharedIndexedDb)
/// - Mobile (later): Drift over native SQLite via SQLCipher, fully encrypted
@DriftDatabase(tables: [SchemaVersionMeta, CategoryRows, ItemRows, StockBatchRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(impl.openConnection());

  /// Test-only constructor that accepts an explicit QueryExecutor.
  /// Used by test files with NativeDatabase.memory().
  AppDatabase.withExecutor(super.e);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // v1 → v2: add categories table.
          // Existing local data (SchemaVersionMeta rows) survives untouched.
          if (from < 2) {
            await m.createTable(categoryRows);
          }
          // v2 → v3: add items table.
          if (from < 3) {
            await m.createTable(itemRows);
          }
          // v3 → v4: convert reorder_threshold from real to integer milli-units.
          // Only run when upgrading from exactly v3 (databases coming from v2
          // get the new shape from createTable).
          if (from == 3) {
            for (final statement in itemsV3ToV4Statements) {
              await m.database.customStatement(statement);
            }
          }
          // v4 → v5: add stock_batches table.
          if (from < 5) {
            await m.createTable(stockBatchRows);
          }
          // v5 → v6: add image_path column to items table.
          if (from < 6) {
            await m.database.customStatement(
              'ALTER TABLE item_rows ADD COLUMN image_path TEXT',
            );
          }
        },
      );
}
