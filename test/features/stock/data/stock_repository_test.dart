import 'package:accountant_app/core/database/app_database.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/stock/data/stock_repository.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart' hide isNotNull;
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late AppDatabase db;
  late ItemRepository itemRepo;
  
  // Shared fake Supabase functions for all tests
  Future<void> noOpInsert(String table, Map<String, dynamic> data) async {}
  Future<void> noOpUpdate(String table, String id, Map<String, dynamic> data) async {}
  Future<List<Map<String, dynamic>>> emptyFetchTable(String table, String businessId) async => [];
  Future<List<Map<String, dynamic>>> emptyFetchStaffView(String businessId) async => [];

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    
    // ItemRepository with no-op fake Supabase
    // Note: ItemRepository doesn't have injectable Supabase functions like StockRepository.
    // Refactoring it would require changes beyond the scope of this test cleanup.
    // The fake client returns empty results for all operations, which is sufficient
    // for these tests since they focus on StockRepository behavior.
    itemRepo = ItemRepository(
      db: db,
      supabase: _FakeSupabaseClient(),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('addBatch', () {
    test('writes a local row, stock level includes it, remote insert receives exact payload', () async {
      // Create an item first
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // Track the insert call
      Map<String, dynamic>? insertedData;
      
      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: (table, data) async {
          insertedData = data;
        },
      );

      // Add a batch
      final result = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000), // 10.000
        costPerUnit: const Money.fromSantim(500), // 5.00
        currentUserId: 'user-1',
      );

      expect(result, isA<AddBatchSuccess>());
      final batch = (result as AddBatchSuccess).batch;

      // Check local row was written
      final rows = await db.select(db.stockBatchRows).get();
      expect(rows.length, 1);
      expect(rows.first.quantityReceivedMilli, 10000);
      expect(rows.first.quantityRemainingMilli, 10000);
      expect(rows.first.purchaseCostSantim, 500);
      expect(rows.first.synced, false);

      // Check stock level includes it
      final stockLevels = await repo.watchStockLevels('biz-1').first;
      expect(stockLevels[item.id]!.milli, 10000);

      // Check remote insert received exact payload
      expect(insertedData != null, true);
      expect(insertedData!['id'], batch.id);
      expect(insertedData!['business_id'], 'biz-1');
      expect(insertedData!['item_id'], item.id);
      expect(insertedData!['quantity_received'], '10.000'); // 3 decimals
      expect(insertedData!['quantity_remaining'], '10.000'); // 3 decimals
      expect(insertedData!['purchase_cost_per_unit'], '5.00'); // decimal string
      expect(insertedData!['created_by'], 'user-1');
      expect(insertedData!['is_voided'], false);
      expect(insertedData!['received_at'], isA<String>()); // UTC ISO
    });

    test('rejects fractional quantity for piece item', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: noOpInsert,
        updateFn: noOpUpdate,
        fetchTableFn: emptyFetchTable,
        fetchStaffViewFn: emptyFetchStaffView,
      );

      final result = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(2500), // 2.5 pieces
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );

      expect(result, isA<AddBatchValidationFailed>());
      
      // Nothing was written
      final rows = await db.select(db.stockBatchRows).get();
      expect(rows.length, 0);
    });

    test('rejects cost zero', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: noOpInsert,
        updateFn: noOpUpdate,
        fetchTableFn: emptyFetchTable,
        fetchStaffViewFn: emptyFetchStaffView,
      );

      final result = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: Money.zero,
        currentUserId: 'user-1',
      );

      expect(result, isA<AddBatchValidationFailed>());
      
      // Nothing was written
      final rows = await db.select(db.stockBatchRows).get();
      expect(rows.length, 0);
    });

    test('rejects inactive item', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );
      await itemRepo.deactivateItem(item.id, 'biz-1');

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: noOpInsert,
        updateFn: noOpUpdate,
        fetchTableFn: emptyFetchTable,
        fetchStaffViewFn: emptyFetchStaffView,
      );

      final result = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );

      expect(result, isA<AddBatchItemInactive>());
      
      // Nothing was written
      final rows = await db.select(db.stockBatchRows).get();
      expect(rows.length, 0);
    });

    test('remote failure leaves synced=false and local row intact', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: (table, data) async {
          throw Exception('Network error');
        },
      );

      final result = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );

      expect(result, isA<AddBatchSuccess>());

      // Local row exists with synced=false
      final rows = await db.select(db.stockBatchRows).get();
      expect(rows.length, 1);
      expect(rows.first.synced, false);
      expect(rows.first.quantityReceivedMilli, 10000);
    });

    test('duplicate-key remote error (23505) marks row synced', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: (table, data) async {
          throw const PostgrestException(code: '23505', message: 'duplicate key');
        },
      );

      final result = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );

      expect(result, isA<AddBatchSuccess>());

      // Give the async sync a moment
      await Future.delayed(const Duration(milliseconds: 100));

      // Local row exists with synced=true (duplicate treated as success)
      final rows = await db.select(db.stockBatchRows).get();
      expect(rows.length, 1);
      expect(rows.first.synced, true);
    });
  });

  group('voidBatch', () {
    test('accepts untouched batch', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: noOpInsert,
        updateFn: noOpUpdate,
        fetchTableFn: emptyFetchTable,
        fetchStaffViewFn: emptyFetchStaffView,
      );

      final addResult = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );
      final batch = (addResult as AddBatchSuccess).batch;

      // Void it
      final voidResult = await repo.voidBatch(batch.id, 'biz-1');
      expect(voidResult, isA<VoidBatchSuccess>());

      // Check it's voided locally
      final row = await (db.select(db.stockBatchRows)
            ..where((tbl) => tbl.id.equals(batch.id)))
          .getSingle();
      expect(row.isVoided, true);
      expect(row.voidedAt != null, true);
      expect(row.synced, false);
    });

    test('rejects batch whose remaining is less than received', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: noOpInsert,
        updateFn: noOpUpdate,
        fetchTableFn: emptyFetchTable,
        fetchStaffViewFn: emptyFetchStaffView,
      );

      final addResult = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );
      final batch = (addResult as AddBatchSuccess).batch;

      // Manually reduce remaining (simulating consumption)
      await (db.update(db.stockBatchRows)
            ..where((tbl) => tbl.id.equals(batch.id)))
          .write(const StockBatchRowsCompanion(
        quantityRemainingMilli: Value(5000),
      ));

      // Try to void — should fail
      final voidResult = await repo.voidBatch(batch.id, 'biz-1');
      expect(voidResult, isA<VoidBatchCannotVoid>());
    });

    test('voided batch no longer counts in stock level', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: noOpInsert,
        updateFn: noOpUpdate,
        fetchTableFn: emptyFetchTable,
        fetchStaffViewFn: emptyFetchStaffView,
      );

      final addResult = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );
      final batch = (addResult as AddBatchSuccess).batch;

      // Initial stock level
      var stockLevels = await repo.watchStockLevels('biz-1').first;
      expect(stockLevels[item.id]!.milli, 10000);

      // Void the batch
      await repo.voidBatch(batch.id, 'biz-1');

      // Stock level should be zero
      stockLevels = await repo.watchStockLevels('biz-1').first;
      expect(stockLevels[item.id]?.milli ?? 0, 0);
    });

    test('voidBatch remote update receives only batch id, is_voided, and voided_at', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // Track the update call
      String? updatedId;
      Map<String, dynamic>? updatedData;
      
      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        insertFn: noOpInsert,
        updateFn: (table, id, data) async {
          updatedId = id;
          updatedData = data;
        },
        fetchTableFn: emptyFetchTable,
        fetchStaffViewFn: emptyFetchStaffView,
      );

      final addResult = await repo.addBatch(
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceived: Quantity.fromMilli(10000),
        costPerUnit: const Money.fromSantim(500),
        currentUserId: 'user-1',
      );
      final batch = (addResult as AddBatchSuccess).batch;

      // Void it
      await repo.voidBatch(batch.id, 'biz-1');
      
      // Wait for async sync operation to complete
      await Future.delayed(const Duration(milliseconds: 100));

      // Check remote update received only void-related fields
      expect(updatedId, batch.id);
      expect(updatedData != null, true);
      expect(updatedData!.keys.length, 2); // Only is_voided and voided_at
      expect(updatedData!['is_voided'], true);
      expect(updatedData!['voided_at'], isA<String>()); // UTC ISO timestamp
      
      // Verify no cost, quantity, or voided_by fields
      expect(updatedData!.containsKey('purchase_cost_per_unit'), false);
      expect(updatedData!.containsKey('quantity_received'), false);
      expect(updatedData!.containsKey('quantity_remaining'), false);
      expect(updatedData!.containsKey('voided_by'), false);
      expect(updatedData!.containsKey('created_by'), false);
    });
  });

  group('pullFromServer', () {
    test('Owner pull reads table version and stores cost', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        fetchTableFn: (table, businessId) async {
          return [
            {
              'id': 'batch-server',
              'business_id': businessId,
              'item_id': item.id,
              'quantity_received': '5.000',
              'quantity_remaining': '5.000',
              'purchase_cost_per_unit': '10.00',
              'received_at': DateTime.now().toIso8601String(),
              'created_by': 'user-1',
              'is_voided': false,
            }
          ];
        },
      );

      await repo.pullFromServer('biz-1', isOwner: true);

      // Check the batch was inserted with cost
      final row = await (db.select(db.stockBatchRows)
            ..where((tbl) => tbl.id.equals('batch-server')))
          .getSingle();
      expect(row.purchaseCostSantim, 1000); // 10.00 Birr
      expect(row.quantityReceivedMilli, 5000);
      expect(row.synced, true);
    });

    test('Staff pull reads VIEW version, stores null cost, never overwrites synced=false', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // Insert a local unsynced row
      await db.into(db.stockBatchRows).insert(StockBatchRowsCompanion.insert(
        id: 'batch-local-unsynced',
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceivedMilli: 15000,
        quantityRemainingMilli: 15000,
        purchaseCostSantim: const Value(null), // Staff device
        receivedAt: DateTime.now(),
        createdBy: 'user-1',
        synced: const Value(false), // Not synced
      ));

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        fetchStaffViewFn: (businessId) async {
          return [
            {
              'id': 'batch-local-unsynced', // Same ID as local
              'business_id': businessId,
              'item_id': item.id,
              'quantity_received': '20.000', // Different value from server
              'quantity_remaining': '20.000',
              'received_at': DateTime.now().toIso8601String(),
              'created_by': 'user-1',
              // No cost field in staff view
            },
            {
              'id': 'batch-server',
              'business_id': businessId,
              'item_id': item.id,
              'quantity_received': '5.000',
              'quantity_remaining': '5.000',
              'received_at': DateTime.now().toIso8601String(),
              'created_by': 'user-1',
              // No cost field in staff view
            }
          ];
        },
      );

      await repo.pullFromServer('biz-1', isOwner: false);

      // Check local unsynced row was NOT overwritten
      final localRow = await (db.select(db.stockBatchRows)
            ..where((tbl) => tbl.id.equals('batch-local-unsynced')))
          .getSingle();
      expect(localRow.quantityReceivedMilli, 15000); // Original value preserved
      expect(localRow.synced, false);

      // Check new server batch was inserted with null cost
      final serverRow = await (db.select(db.stockBatchRows)
            ..where((tbl) => tbl.id.equals('batch-server')))
          .getSingle();
      expect(serverRow.purchaseCostSantim, null); // Staff devices store null
      expect(serverRow.quantityReceivedMilli, 5000);
      expect(serverRow.synced, true);
    });

    test('Staff pull marks locally-synced but server-absent batches as voided', () async {
      final item = await itemRepo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      // Insert a local synced row that will be absent from server
      await db.into(db.stockBatchRows).insert(StockBatchRowsCompanion.insert(
        id: 'batch-voided-on-server',
        businessId: 'biz-1',
        itemId: item.id,
        quantityReceivedMilli: 10000,
        quantityRemainingMilli: 10000,
        purchaseCostSantim: const Value(null),
        receivedAt: DateTime.now(),
        createdBy: 'user-1',
        synced: const Value(true), // Synced
      ));

      final repo = StockRepository(
        db: db,
        itemRepository: itemRepo,
        fetchStaffViewFn: (businessId) async {
          // Server returns empty (the batch was voided by Owner)
          return [];
        },
      );

      await repo.pullFromServer('biz-1', isOwner: false);

      // Check the local row was marked as voided
      final row = await (db.select(db.stockBatchRows)
            ..where((tbl) => tbl.id.equals('batch-voided-on-server')))
          .getSingle();
      expect(row.isVoided, true); // Marked as voided
    });
  });
}

/// Minimal no-op fake Supabase client for ItemRepository.
/// ItemRepository doesn't have injectable Supabase functions like StockRepository does.
/// Refactoring it to add injectable functions would require changes beyond the scope
/// of this test cleanup task. This fake returns empty/no-op results for all operations,
/// which is sufficient since these tests focus on StockRepository behavior, not ItemRepository.
class _FakeSupabaseClient implements SupabaseClient {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    // Return a fake query builder that returns empty results
    return _FakeQueryBuilder();
  }
}

class _FakeQueryBuilder {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    // For method chains, return self
    if (invocation.memberName == #select ||
        invocation.memberName == #from ||
        invocation.memberName == #eq ||
        invocation.memberName == #update ||
        invocation.memberName == #insert ||
        invocation.memberName == #upsert) {
      return this;
    }
    // For terminal operations, return empty list (most common case for ItemRepository.syncFromSupabase)
    return <Map<String, dynamic>>[];
  }
}
