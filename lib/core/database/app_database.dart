import 'package:drift/drift.dart';

import 'connection/connection_native.dart'
    if (dart.library.js_interop) 'connection/connection_web.dart' as impl;
import 'tables/categories_table.dart';
import 'tables/items_table.dart';

part 'app_database.g.dart';

/// Placeholder table so Drift's code generator has something to build
/// against in Phase 0. Kept here until the first real feature's tables
/// fully replace the need for it (Phase 2+).
class SchemaVersionMeta extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get version => integer()();
}

/// Platform-conditional local database (Module 5, §1a):
/// - Web: Drift over WASM SQLite + OPFS/IndexedDB, no at-rest encryption
///        (accepted limitation — OPFS requires COOP/COEP headers; in dev
///        without those headers, drift falls back to sharedIndexedDb)
/// - Mobile (later): Drift over native SQLite via SQLCipher, fully encrypted
@DriftDatabase(tables: [SchemaVersionMeta, CategoryRows, ItemRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(impl.openConnection());

  @override
  int get schemaVersion => 3;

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
        },
      );
}
