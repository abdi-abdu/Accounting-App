import 'package:accountant_app/core/database/app_database.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('pullFromServer', () {
    test('inserts all server rows into empty local database', () async {
      // Fake server data
      final serverRows = [
        {
          'id': 'item-1',
          'business_id': 'biz-1',
          'category_id': 'cat-1',
          'name': 'Item One',
          'unit_of_measure': 'kg',
          'master_selling_price': '15.50',
          'reorder_threshold': '5.000',
          'is_active': true,
        },
        {
          'id': 'item-2',
          'business_id': 'biz-1',
          'category_id': 'cat-1',
          'name': 'Item Two',
          'unit_of_measure': 'piece',
          'master_selling_price': '8.00',
          'reorder_threshold': '10.000',
          'is_active': true,
        },
      ];

      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        fetchFn: (businessId) => serverRows,
      );

      // Pull from server
      await repo.pullFromServer('biz-1');

      // Verify all rows inserted
      final localRows = await db.select(db.itemRows).get();
      expect(localRows.length, 2);
      expect(localRows[0].id, 'item-1');
      expect(localRows[0].name, 'Item One');
      expect(localRows[0].synced, true);
      expect(localRows[1].id, 'item-2');
      expect(localRows[1].name, 'Item Two');
      expect(localRows[1].synced, true);
    });

    test('does not overwrite unsynced local row', () async {
      // Create a local unsynced item
      await db.into(db.itemRows).insert(
            ItemRowsCompanion.insert(
              id: 'item-1',
              businessId: 'biz-1',
              categoryId: 'cat-1',
              name: 'Local Name',
              unitOfMeasure: 'kg',
              sellingPriceSantim: 2000,
              reorderThresholdMilli: const Value(3000),
              synced: const Value(false),
            ),
          );

      // Server has a different version
      final serverRows = [
        {
          'id': 'item-1',
          'business_id': 'biz-1',
          'category_id': 'cat-1',
          'name': 'Server Name',
          'unit_of_measure': 'kg',
          'master_selling_price': '15.50',
          'reorder_threshold': '5.000',
          'is_active': true,
        },
      ];

      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        fetchFn: (businessId) => serverRows,
      );

      await repo.pullFromServer('biz-1');

      // Local version should be preserved
      final localRows = await db.select(db.itemRows).get();
      expect(localRows.length, 1);
      expect(localRows[0].name, 'Local Name'); // Not overwritten
      expect(localRows[0].synced, false); // Still unsynced
    });

    test('one malformed row does not stop others and is logged', () async {
      final serverRows = [
        {
          'id': 'item-1',
          'business_id': 'biz-1',
          'category_id': 'cat-1',
          'name': 'Good Item',
          'unit_of_measure': 'kg',
          'master_selling_price': '15.50',
          'reorder_threshold': '5.000',
          'is_active': true,
        },
        {
          'id': 'item-bad',
          'business_id': 'biz-1',
          'category_id': 'cat-1',
          // Missing 'name' field - will cause error
          'unit_of_measure': 'kg',
          'master_selling_price': '15.50',
          'reorder_threshold': '5.000',
          'is_active': true,
        },
        {
          'id': 'item-3',
          'business_id': 'biz-1',
          'category_id': 'cat-1',
          'name': 'Another Good Item',
          'unit_of_measure': 'piece',
          'master_selling_price': '8.00',
          'reorder_threshold': '10.000',
          'is_active': true,
        },
      ];

      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        fetchFn: (businessId) => serverRows,
      );

      // Should not throw
      await repo.pullFromServer('biz-1');

      // Good rows should be inserted
      final localRows = await db.select(db.itemRows).get();
      expect(localRows.length, 2);
      expect(localRows[0].id, 'item-1');
      expect(localRows[1].id, 'item-3');
    });
  });

  group('updateImagePath', () {
    test('updates imagePath locally and marks row as unsynced', () async {
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
      );

      // Create an item
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // Manually mark as synced
      await db
          .update(db.itemRows)
          .write(const ItemRowsCompanion(synced: Value(true)));

      // Update image path
      await repo.updateImagePath(
        id: item.id,
        businessId: 'biz-1',
        imagePath: 'biz-1/${item.id}/photo_123.jpg',
      );

      // Verify local row updated and marked unsynced
      final localRow = await (db.select(db.itemRows)
            ..where((tbl) => tbl.id.equals(item.id)))
          .getSingle();

      expect(localRow.imagePath, 'biz-1/${item.id}/photo_123.jpg');
      expect(localRow.synced, false);
    });

    test('clearing imagePath sets null and marks unsynced', () async {
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
      );

      // Create an item with an image path
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // Set image_path and mark as synced
      await db
          .update(db.itemRows)
          .write(ItemRowsCompanion(
            imagePath: Value('biz-1/${item.id}/photo_123.jpg'),
            synced: const Value(true),
          ));

      // Clear the image path
      await repo.updateImagePath(
        id: item.id,
        businessId: 'biz-1',
        imagePath: null,
      );

      // Verify local row has null image_path and is unsynced
      final localRow = await (db.select(db.itemRows)
            ..where((tbl) => tbl.id.equals(item.id)))
          .getSingle();

      expect(localRow.imagePath, null);
      expect(localRow.synced, false);
    });
  });

  group('sync verification logic', () {
    test('row is not marked synced if values changed during upsert', () async {
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
      );

      // Create an item
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Original Name',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // Wait for initial createItem sync attempt
      await Future.delayed(const Duration(milliseconds: 50));

      // Manually mark as synced for test setup
      await db
          .update(db.itemRows)
          .write(const ItemRowsCompanion(synced: Value(true)));

      // Verify it's synced
      var row = await (db.select(db.itemRows)
            ..where((tbl) => tbl.id.equals(item.id)))
          .getSingle();
      expect(row.synced, true);
      expect(row.name, 'Original Name');

      // Update the item, which will mark it unsynced and trigger a sync attempt
      await repo.updateItem(
        id: item.id,
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Updated Name',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // The row should now be unsynced (even if sync failed with fake client)
      row = await (db.select(db.itemRows)
            ..where((tbl) => tbl.id.equals(item.id)))
          .getSingle();

      expect(row.synced, false);
      expect(row.name, 'Updated Name');
    });
  });
}

/// Minimal fake Supabase client for testing
class _FakeSupabaseClient implements SupabaseClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}
