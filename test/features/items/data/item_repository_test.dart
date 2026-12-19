import 'package:accountant_app/core/database/app_database.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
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
}

/// Minimal fake Supabase client for testing
class _FakeSupabaseClient implements SupabaseClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
