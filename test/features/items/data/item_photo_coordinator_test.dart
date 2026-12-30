import 'package:accountant_app/core/database/app_database.dart';
import 'package:accountant_app/features/items/data/item_photo_coordinator.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/items/data/item_storage_service.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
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

  group('uploadAndSetPhoto', () {
    test('successful upload and database update', () async {
      final fakeStorage = _FakeStorageService(
        uploadResult: StorageUploadSuccess('biz-1/item-1/photo_new.jpg'),
      );
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          // Success — do nothing
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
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

      // Wait for initial sync attempt
      await Future.delayed(const Duration(milliseconds: 50));

      // Manually mark as synced
      await db
          .update(db.itemRows)
          .write(const ItemRowsCompanion(synced: Value(true)));

      // Upload and set photo
      final result = await coordinator.uploadAndSetPhoto(
        businessId: 'biz-1',
        itemId: item.id,
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Verify success
      expect(result, isA<PhotoCoordinationSuccess>());
      final success = result as PhotoCoordinationSuccess;
      expect(success.storagePath, 'biz-1/item-1/photo_new.jpg');

      // Verify database updated
      final updatedItem = await repo.getItemById(item.id, 'biz-1');
      expect(updatedItem!.imagePath, 'biz-1/item-1/photo_new.jpg');

      // Verify synced (confirmed update)
      final row = await (db.select(db.itemRows)
            ..where((tbl) => tbl.id.equals(item.id)))
          .getSingle();
      expect(row.synced, true);
    });

    test('failed database update after upload triggers compensation', () async {
      final fakeStorage = _FakeStorageService(
        uploadResult: StorageUploadSuccess('biz-1/item-1/photo_new.jpg'),
        deleteSuccess: true,
      );
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          throw Exception('Simulated database error');
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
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

      await Future.delayed(const Duration(milliseconds: 50));

      // Manually mark as synced
      await db
          .update(db.itemRows)
          .write(const ItemRowsCompanion(synced: Value(true)));

      // Upload and set photo (will fail on database update)
      final result = await coordinator.uploadAndSetPhoto(
        businessId: 'biz-1',
        itemId: item.id,
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Verify failure
      expect(result, isA<PhotoCoordinationFailure>());
      final failure = result as PhotoCoordinationFailure;
      expect(failure.message, contains('Database update failed'));
      expect(failure.orphanedPath, null); // Compensation succeeded

      // Verify database NOT updated (no imagePath)
      final updatedItem = await repo.getItemById(item.id, 'biz-1');
      expect(updatedItem!.imagePath, null);

      // Verify storage deletion was attempted (compensation)
      expect(fakeStorage.deleteCallCount, 1);
      expect(fakeStorage.lastDeletedPath, 'biz-1/item-1/photo_new.jpg');
    });

    test('failed compensation reports orphaned object', () async {
      final fakeStorage = _FakeStorageService(
        uploadResult: StorageUploadSuccess('biz-1/item-1/photo_new.jpg'),
        deleteSuccess: false, // Compensation will fail
      );
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          throw Exception('Simulated database error');
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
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

      await Future.delayed(const Duration(milliseconds: 50));

      await db
          .update(db.itemRows)
          .write(const ItemRowsCompanion(synced: Value(true)));

      // Upload and set photo (will fail, compensation will fail)
      final result = await coordinator.uploadAndSetPhoto(
        businessId: 'biz-1',
        itemId: item.id,
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Verify failure with orphan reported
      expect(result, isA<PhotoCoordinationFailure>());
      final failure = result as PhotoCoordinationFailure;
      expect(failure.message, contains('Database update failed'));
      expect(failure.orphanedPath, 'biz-1/item-1/photo_new.jpg');

      // Verify storage deletion was attempted
      expect(fakeStorage.deleteCallCount, 1);
    });

    test('successful replacement deletes old photo', () async {
      final fakeStorage = _FakeStorageService(
        uploadResult: StorageUploadSuccess('biz-1/item-1/photo_new.jpg'),
        deleteSuccess: true,
      );
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          // Success
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
      );

      // Create an item with existing photo
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Set initial photo
      await db.update(db.itemRows).write(ItemRowsCompanion(
            imagePath: Value('biz-1/item-1/photo_old.jpg'),
            synced: const Value(true),
          ));

      // Replace photo
      final result = await coordinator.replacePhoto(
        businessId: 'biz-1',
        itemId: item.id,
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Verify success
      expect(result, isA<PhotoCoordinationSuccess>());
      final success = result as PhotoCoordinationSuccess;
      expect(success.storagePath, 'biz-1/item-1/photo_new.jpg');

      // Verify new photo set
      final updatedItem = await repo.getItemById(item.id, 'biz-1');
      expect(updatedItem!.imagePath, 'biz-1/item-1/photo_new.jpg');

      // Verify old photo deleted
      expect(fakeStorage.deleteCallCount, 1);
      expect(fakeStorage.lastDeletedPath, 'biz-1/item-1/photo_old.jpg');
    });

    test('failed replacement preserves old photo', () async {
      final fakeStorage = _FakeStorageService(
        uploadResult: StorageUploadSuccess('biz-1/item-1/photo_new.jpg'),
        deleteSuccess: true,
      );
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          throw Exception('Simulated database error');
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
      );

      // Create an item with existing photo
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Set initial photo
      await db.update(db.itemRows).write(ItemRowsCompanion(
            imagePath: Value('biz-1/item-1/photo_old.jpg'),
            synced: const Value(true),
          ));

      // Replace photo (will fail on database update)
      final result = await coordinator.replacePhoto(
        businessId: 'biz-1',
        itemId: item.id,
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Verify failure
      expect(result, isA<PhotoCoordinationFailure>());

      // Verify old photo PRESERVED in database
      final updatedItem = await repo.getItemById(item.id, 'biz-1');
      expect(updatedItem!.imagePath, 'biz-1/item-1/photo_old.jpg');

      // Verify new photo was attempted to be deleted (compensation)
      expect(fakeStorage.deleteCallCount, 1);
      expect(fakeStorage.lastDeletedPath, 'biz-1/item-1/photo_new.jpg');
    });
  });

  group('removePhoto', () {
    test('successful removal updates database and deletes from storage', () async {
      final fakeStorage = _FakeStorageService(deleteSuccess: true);
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          // Success
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
      );

      // Create an item with photo
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      await db.update(db.itemRows).write(ItemRowsCompanion(
            imagePath: Value('biz-1/item-1/photo_old.jpg'),
            synced: const Value(true),
          ));

      // Remove photo
      final result = await coordinator.removePhoto(
        businessId: 'biz-1',
        itemId: item.id,
      );

      // Verify success
      expect(result, isA<PhotoCoordinationSuccess>());
      final success = result as PhotoCoordinationSuccess;
      expect(success.storagePath, null);

      // Verify database updated to null
      final updatedItem = await repo.getItemById(item.id, 'biz-1');
      expect(updatedItem!.imagePath, null);

      // Verify photo deleted from storage
      expect(fakeStorage.deleteCallCount, 1);
      expect(fakeStorage.lastDeletedPath, 'biz-1/item-1/photo_old.jpg');

      // Verify synced
      final row = await (db.select(db.itemRows)
            ..where((tbl) => tbl.id.equals(item.id)))
          .getSingle();
      expect(row.synced, true);
    });

    test('failed removal preserves photo in database', () async {
      final fakeStorage = _FakeStorageService(deleteSuccess: true);
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          throw Exception('Simulated database error');
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
      );

      // Create an item with photo
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      await db.update(db.itemRows).write(ItemRowsCompanion(
            imagePath: Value('biz-1/item-1/photo_old.jpg'),
            synced: const Value(true),
          ));

      // Remove photo (will fail on database update)
      final result = await coordinator.removePhoto(
        businessId: 'biz-1',
        itemId: item.id,
      );

      // Verify failure
      expect(result, isA<PhotoCoordinationFailure>());
      final failure = result as PhotoCoordinationFailure;
      expect(failure.message, contains('Database update failed'));

      // Verify photo PRESERVED in database
      final updatedItem = await repo.getItemById(item.id, 'biz-1');
      expect(updatedItem!.imagePath, 'biz-1/item-1/photo_old.jpg');

      // Verify NO storage deletion attempted
      expect(fakeStorage.deleteCallCount, 0);
    });

    test('removal with no existing photo succeeds immediately', () async {
      final fakeStorage = _FakeStorageService(deleteSuccess: true);
      final repo = ItemRepository(
        db: db,
        supabase: _FakeSupabaseClient(),
        updateImagePathFn: (id, businessId, data) async {
          // Success
        },
      );
      final coordinator = ItemPhotoCoordinator(
        itemRepository: repo,
        storageService: fakeStorage,
      );

      // Create an item without photo
      final item = await repo.createItem(
        businessId: 'biz-1',
        categoryId: 'cat-1',
        name: 'Test Item',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(1000),
        reorderThreshold: Quantity.fromMilli(5000),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      await db
          .update(db.itemRows)
          .write(const ItemRowsCompanion(synced: Value(true)));

      // Remove photo
      final result = await coordinator.removePhoto(
        businessId: 'biz-1',
        itemId: item.id,
      );

      // Verify success
      expect(result, isA<PhotoCoordinationSuccess>());

      // Verify NO storage deletion attempted
      expect(fakeStorage.deleteCallCount, 0);
    });
  });
}

/// Fake storage service for testing.
class _FakeStorageService implements ItemStorageService {
  _FakeStorageService({
    this.uploadResult,
    this.deleteSuccess = true,
  });

  final StorageUploadResult? uploadResult;
  final bool deleteSuccess;

  int deleteCallCount = 0;
  String? lastDeletedPath;

  @override
  Future<StorageUploadResult> uploadItemPhoto({
    required String businessId,
    required String itemId,
    required Uint8List jpegBytes,
  }) async {
    return uploadResult ??
        StorageUploadFailure('No upload result configured');
  }

  @override
  Future<bool> deleteItemPhoto(String storagePath) async {
    deleteCallCount++;
    lastDeletedPath = storagePath;
    return deleteSuccess;
  }

  @override
  Future<ItemSignedUrlResult> getSignedUrl(String storagePath) async {
    throw UnimplementedError('getSignedUrl not needed for coordinator tests');
  }
}

/// Minimal fake Supabase client for testing
class _FakeSupabaseClient implements SupabaseClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}
