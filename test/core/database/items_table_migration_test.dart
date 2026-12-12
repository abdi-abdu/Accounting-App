import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:accountant_app/core/database/app_database.dart';
import 'package:accountant_app/shared_models/quantity.dart';

void main() {
  group('Items table migration v3 → v4', () {
    test('converts reorder_threshold from real to integer milli-units', () {
      late final Database db;
      
      try {
        // Try to open in-memory database
        db = sqlite3.openInMemory();
      } catch (e) {
        // FAIL with clear message if native library is missing
        fail('sqlite3 native library is not available. '
             'Install it to run this test:\n'
             '  - Linux: apt-get install libsqlite3-dev\n'
             '  - macOS: sqlite3 is usually pre-installed\n'
             '  - Windows: download sqlite3.dll\n'
             'Error: $e');
      }

      try {
        // Create the v3 schema with reorder_threshold as REAL
        db.execute('''
          CREATE TABLE item_rows (
            id TEXT NOT NULL PRIMARY KEY,
            business_id TEXT NOT NULL,
            category_id TEXT NOT NULL,
            name TEXT NOT NULL,
            unit_of_measure TEXT NOT NULL,
            selling_price_santim INTEGER NOT NULL,
            reorder_threshold REAL NOT NULL DEFAULT 0.0,
            barcode TEXT,
            image_url TEXT,
            is_active INTEGER NOT NULL DEFAULT 1,
            synced INTEGER NOT NULL DEFAULT 0
          );
        ''');

        // Insert test rows with various threshold values
        db.execute('''
          INSERT INTO item_rows (
            id, business_id, category_id, name, unit_of_measure,
            selling_price_santim, reorder_threshold, is_active, synced
          ) VALUES
            ('item-1', 'biz-1', 'cat-1', 'Item 1', 'kg', 1000, 5.0, 1, 1),
            ('item-2', 'biz-1', 'cat-1', 'Item 2', 'liter', 2000, 0.5, 1, 1),
            ('item-3', 'biz-1', 'cat-1', 'Item 3', 'piece', 3000, 0.0, 1, 1);
        ''');

        // Verify old values
        final oldRows = db.select('SELECT id, reorder_threshold FROM item_rows ORDER BY id');
        expect(oldRows[0]['id'], 'item-1');
        expect(oldRows[0]['reorder_threshold'], 5.0);
        expect(oldRows[1]['id'], 'item-2');
        expect(oldRows[1]['reorder_threshold'], 0.5);
        expect(oldRows[2]['id'], 'item-3');
        expect(oldRows[2]['reorder_threshold'], 0.0);

        // Apply the EXACT SAME migration statements used by AppDatabase
        for (final statement in itemsV3ToV4Statements) {
          db.execute(statement);
        }

        // Verify migrated values
        final newRows = db.select('SELECT id, reorder_threshold_milli FROM item_rows ORDER BY id');

        expect(newRows[0]['id'], 'item-1');
        expect(newRows[0]['reorder_threshold_milli'], 5000); // 5.0 * 1000

        expect(newRows[1]['id'], 'item-2');
        expect(newRows[1]['reorder_threshold_milli'], 500); // 0.5 * 1000

        expect(newRows[2]['id'], 'item-3');
        expect(newRows[2]['reorder_threshold_milli'], 0); // 0.0 * 1000

        // Verify values match Quantity expectations
        final quantity1 = Quantity.fromMilli(newRows[0]['reorder_threshold_milli'] as int);
        expect(quantity1.toDisplayString(), '5');
        expect(quantity1.milli, 5000);

        final quantity2 = Quantity.fromMilli(newRows[1]['reorder_threshold_milli'] as int);
        expect(quantity2.toDisplayString(), '0.5');
        expect(quantity2.milli, 500);

        final quantity3 = Quantity.fromMilli(newRows[2]['reorder_threshold_milli'] as int);
        expect(quantity3.toDisplayString(), '0');
        expect(quantity3.milli, 0);

        // Verify old column no longer exists
        expect(
          () => db.select('SELECT reorder_threshold FROM item_rows'),
          throwsA(isA<SqliteException>()),
          reason: 'Old reorder_threshold column should not exist after migration',
        );

        // Verify we can insert new rows without the old column
        db.execute('''
          INSERT INTO item_rows (
            id, business_id, category_id, name, unit_of_measure,
            selling_price_santim, reorder_threshold_milli, is_active, synced
          ) VALUES (
            'item-4', 'biz-1', 'cat-1', 'Item 4', 'gram', 500, 2500, 1, 1
          )
        ''');

        final insertedRow = db.select("SELECT reorder_threshold_milli FROM item_rows WHERE id = 'item-4'");
        expect(insertedRow.first['reorder_threshold_milli'], 2500);
      } finally {
        db.dispose();
      }
    });

    test('all existing data survives the migration', () {
      late final Database db;
      
      try {
        db = sqlite3.openInMemory();
      } catch (e) {
        fail('sqlite3 native library is not available. Error: $e');
      }

      try {
        // Create v3 schema
        db.execute('''
          CREATE TABLE item_rows (
            id TEXT NOT NULL PRIMARY KEY,
            business_id TEXT NOT NULL,
            category_id TEXT NOT NULL,
            name TEXT NOT NULL,
            unit_of_measure TEXT NOT NULL,
            selling_price_santim INTEGER NOT NULL,
            reorder_threshold REAL NOT NULL DEFAULT 0.0,
            barcode TEXT,
            image_url TEXT,
            is_active INTEGER NOT NULL DEFAULT 1,
            synced INTEGER NOT NULL DEFAULT 0
          );
        ''');

        // Insert a row with all fields populated
        db.execute('''
          INSERT INTO item_rows (
            id, business_id, category_id, name, unit_of_measure,
            selling_price_santim, reorder_threshold, barcode, image_url,
            is_active, synced
          ) VALUES (
            'item-1', 'biz-1', 'cat-1', 'Test Item', 'kg',
            1500, 10.75, 'BAR123', 'https://example.com/image.jpg',
            1, 0
          );
        ''');

        // Apply migration
        for (final statement in itemsV3ToV4Statements) {
          db.execute(statement);
        }

        // Verify all data survived
        final row = db.select('SELECT * FROM item_rows WHERE id = ?', ['item-1']).first;

        expect(row['id'], 'item-1');
        expect(row['business_id'], 'biz-1');
        expect(row['category_id'], 'cat-1');
        expect(row['name'], 'Test Item');
        expect(row['unit_of_measure'], 'kg');
        expect(row['selling_price_santim'], 1500);
        expect(row['reorder_threshold_milli'], 10750); // 10.75 * 1000
        expect(row['barcode'], 'BAR123');
        expect(row['image_url'], 'https://example.com/image.jpg');
        expect(row['is_active'], 1);
        expect(row['synced'], 0);
      } finally {
        db.dispose();
      }
    });
  });
}
