import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('Items table migration v5 → v6 (add image_path)', () {
    test('adds image_path column to existing items table', () {
      late final Database db;

      try {
        db = sqlite3.openInMemory();
      } catch (e) {
        fail('sqlite3 native library is not available. '
             'Install it to run this test:\n'
             '  - Linux: apt-get install libsqlite3-dev\n'
             '  - macOS: sqlite3 is usually pre-installed\n'
             '  - Windows: download sqlite3.dll\n'
             'Error: $e');
      }

      try {
        // Create the v5 schema (without image_path)
        db.execute('''
          CREATE TABLE item_rows (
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
          );
        ''');

        // Insert test rows without image_path
        db.execute('''
          INSERT INTO item_rows (
            id, business_id, category_id, name, unit_of_measure,
            selling_price_santim, reorder_threshold_milli, image_url,
            is_active, synced
          ) VALUES
            ('item-1', 'biz-1', 'cat-1', 'Item 1', 'kg', 1000, 5000,
             'https://legacy.example.com/photo.jpg', 1, 1),
            ('item-2', 'biz-1', 'cat-1', 'Item 2', 'liter', 2000, 500, NULL, 1, 1);
        ''');

        // Verify old schema (image_path should not exist yet)
        expect(
          () => db.select('SELECT image_path FROM item_rows'),
          throwsA(isA<SqliteException>()),
          reason: 'image_path column should not exist in v5 schema',
        );

        // Apply the v5 → v6 migration
        db.execute('ALTER TABLE item_rows ADD COLUMN image_path TEXT');

        // Verify new column exists and defaults to NULL
        final rows = db.select(
          'SELECT id, image_url, image_path FROM item_rows ORDER BY id',
        );

        expect(rows.length, 2);

        // Item 1 has legacy image_url, but no image_path yet
        expect(rows[0]['id'], 'item-1');
        expect(rows[0]['image_url'], 'https://legacy.example.com/photo.jpg');
        expect(rows[0]['image_path'], isNull);

        // Item 2 has neither
        expect(rows[1]['id'], 'item-2');
        expect(rows[1]['image_url'], isNull);
        expect(rows[1]['image_path'], isNull);

        // Verify we can insert new rows with image_path
        db.execute('''
          INSERT INTO item_rows (
            id, business_id, category_id, name, unit_of_measure,
            selling_price_santim, reorder_threshold_milli,
            image_path, is_active, synced
          ) VALUES (
            'item-3', 'biz-1', 'cat-1', 'Item 3', 'piece', 500, 1000,
            'biz-1/item-3/photo_abc123.jpg', 1, 1
          )
        ''');

        final newRow = db.select(
          "SELECT image_path FROM item_rows WHERE id = 'item-3'",
        );
        expect(newRow.first['image_path'], 'biz-1/item-3/photo_abc123.jpg');

        // Verify we can update existing rows with image_path
        db.execute('''
          UPDATE item_rows
          SET image_path = 'biz-1/item-1/photo_xyz789.jpg'
          WHERE id = 'item-1'
        ''');

        final updatedRow = db.select(
          "SELECT image_url, image_path FROM item_rows WHERE id = 'item-1'",
        );

        // Both columns coexist (image_url preserved as legacy)
        expect(updatedRow.first['image_url'], 'https://legacy.example.com/photo.jpg');
        expect(updatedRow.first['image_path'], 'biz-1/item-1/photo_xyz789.jpg');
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
        // Create v5 schema
        db.execute('''
          CREATE TABLE item_rows (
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
          );
        ''');

        // Insert a row with all existing fields populated
        db.execute('''
          INSERT INTO item_rows (
            id, business_id, category_id, name, unit_of_measure,
            selling_price_santim, reorder_threshold_milli, barcode, image_url,
            is_active, synced
          ) VALUES (
            'item-1', 'biz-1', 'cat-1', 'Test Item', 'kg',
            1500, 10750, 'BAR123', 'https://example.com/image.jpg',
            1, 0
          );
        ''');

        // Apply migration
        db.execute('ALTER TABLE item_rows ADD COLUMN image_path TEXT');

        // Verify all existing data survived unchanged
        final row = db.select('SELECT * FROM item_rows WHERE id = ?', ['item-1']).first;

        expect(row['id'], 'item-1');
        expect(row['business_id'], 'biz-1');
        expect(row['category_id'], 'cat-1');
        expect(row['name'], 'Test Item');
        expect(row['unit_of_measure'], 'kg');
        expect(row['selling_price_santim'], 1500);
        expect(row['reorder_threshold_milli'], 10750);
        expect(row['barcode'], 'BAR123');
        expect(row['image_url'], 'https://example.com/image.jpg');
        expect(row['is_active'], 1);
        expect(row['synced'], 0);
        expect(row['image_path'], isNull); // New column defaults to NULL
      } finally {
        db.dispose();
      }
    });

    test('image_path and image_url coexist independently', () {
      late final Database db;

      try {
        db = sqlite3.openInMemory();
      } catch (e) {
        fail('sqlite3 native library is not available. Error: $e');
      }

      try {
        // Create v6 schema (after migration)
        db.execute('''
          CREATE TABLE item_rows (
            id TEXT NOT NULL PRIMARY KEY,
            business_id TEXT NOT NULL,
            category_id TEXT NOT NULL,
            name TEXT NOT NULL,
            unit_of_measure TEXT NOT NULL,
            selling_price_santim INTEGER NOT NULL,
            reorder_threshold_milli INTEGER NOT NULL DEFAULT 0,
            barcode TEXT,
            image_url TEXT,
            image_path TEXT,
            is_active INTEGER NOT NULL DEFAULT 1,
            synced INTEGER NOT NULL DEFAULT 0
          );
        ''');

        // Insert rows with different combinations
        db.execute('''
          INSERT INTO item_rows (
            id, business_id, category_id, name, unit_of_measure,
            selling_price_santim, reorder_threshold_milli,
            image_url, image_path, is_active, synced
          ) VALUES
            ('item-1', 'biz-1', 'cat-1', 'Legacy only', 'kg', 1000, 0,
             'https://legacy.com/a.jpg', NULL, 1, 1),
            ('item-2', 'biz-1', 'cat-1', 'New only', 'kg', 1000, 0,
             NULL, 'biz-1/item-2/photo_abc.jpg', 1, 1),
            ('item-3', 'biz-1', 'cat-1', 'Both', 'kg', 1000, 0,
             'https://legacy.com/c.jpg', 'biz-1/item-3/photo_xyz.jpg', 1, 1),
            ('item-4', 'biz-1', 'cat-1', 'Neither', 'kg', 1000, 0,
             NULL, NULL, 1, 1);
        ''');

        final rows = db.select(
          'SELECT id, image_url, image_path FROM item_rows ORDER BY id',
        );

        expect(rows.length, 4);

        // Legacy only
        expect(rows[0]['id'], 'item-1');
        expect(rows[0]['image_url'], 'https://legacy.com/a.jpg');
        expect(rows[0]['image_path'], isNull);

        // New only
        expect(rows[1]['id'], 'item-2');
        expect(rows[1]['image_url'], isNull);
        expect(rows[1]['image_path'], 'biz-1/item-2/photo_abc.jpg');

        // Both (coexist independently)
        expect(rows[2]['id'], 'item-3');
        expect(rows[2]['image_url'], 'https://legacy.com/c.jpg');
        expect(rows[2]['image_path'], 'biz-1/item-3/photo_xyz.jpg');

        // Neither
        expect(rows[3]['id'], 'item-4');
        expect(rows[3]['image_url'], isNull);
        expect(rows[3]['image_path'], isNull);
      } finally {
        db.dispose();
      }
    });
  });
}
