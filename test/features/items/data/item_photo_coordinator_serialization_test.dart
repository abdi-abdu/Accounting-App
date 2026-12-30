import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/items/data/item_photo_coordinator.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/items/data/item_storage_service.dart';
import 'package:accountant_app/features/items/domain/item.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';

void main() {
  group('Item Photo Coordinator Serialization', () {
    test(
        'Three concurrent operations on same item execute sequentially with max concurrency = 1',
        () async {
      // Arrange: storage service tracks active operations
      final storageService = _FakeStorageService();
      final itemRepository = _FakeItemRepository();
      final coordinator = ItemPhotoCoordinator(
        itemRepository: itemRepository,
        storageService: storageService,
      );

      // Configure storage to inject delay and track concurrency
      storageService.uploadDelay = const Duration(milliseconds: 50);

      // Act: start three concurrent upload operations on SAME item
      final futures = [
        coordinator.uploadAndSetPhoto(
          businessId: 'biz1',
          itemId: 'item1',
          jpegBytes: Uint8List.fromList([1, 2, 3]),
        ),
        coordinator.uploadAndSetPhoto(
          businessId: 'biz1',
          itemId: 'item1',
          jpegBytes: Uint8List.fromList([4, 5, 6]),
        ),
        coordinator.uploadAndSetPhoto(
          businessId: 'biz1',
          itemId: 'item1',
          jpegBytes: Uint8List.fromList([7, 8, 9]),
        ),
      ];

      await Future.wait(futures);

      // Assert: maximum concurrency was exactly 1 (never more than 1 active)
      expect(storageService.maxConcurrentUploads, 1,
          reason: 'Operations on same item must be serialized');
      expect(storageService.completedUploads, 3);
    });

    test(
        'First operation fails while second is queued, second succeeds',
        () async {
      // Arrange: use completer to control operation timing
      final storageService = _FakeStorageService();
      final itemRepository = _FakeItemRepository();
      final coordinator = ItemPhotoCoordinator(
        itemRepository: itemRepository,
        storageService: storageService,
      );

      // Hold first operation at a controlled point
      final firstOpCompleter = Completer<void>();
      storageService.blockUntilReleased = firstOpCompleter.future;
      storageService.failNextUpload = true; // First will fail

      // Act: start first operation (will block and fail)
      final firstOpFuture = coordinator.uploadAndSetPhoto(
        businessId: 'biz1',
        itemId: 'item1',
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Wait a bit to ensure first operation is blocked
      await Future.delayed(const Duration(milliseconds: 10));

      // Start second operation while first is still running
      final secondOpFuture = coordinator.uploadAndSetPhoto(
        businessId: 'biz1',
        itemId: 'item1',
        jpegBytes: Uint8List.fromList([4, 5, 6]),
      );

      // Verify second operation is waiting (not complete yet)
      await Future.delayed(const Duration(milliseconds: 10));
      expect(storageService.completedUploads, 0,
          reason: 'First operation still blocked');

      // Release first operation (it will fail)
      firstOpCompleter.complete();
      final result1 = await firstOpFuture;

      // Second operation should now proceed and succeed
      final result2 = await secondOpFuture;

      // Assert: first failed, second succeeded
      expect(result1, isA<PhotoCoordinationFailure>());
      expect(result2, isA<PhotoCoordinationSuccess>());
      expect(storageService.completedUploads, 1,
          reason: 'Only second operation succeeded');
    });

    test('Operations on different items do not block each other', () async {
      // Arrange
      final storageService = _FakeStorageService();
      final itemRepository = _FakeItemRepository();
      final coordinator = ItemPhotoCoordinator(
        itemRepository: itemRepository,
        storageService: storageService,
      );

      // Configure storage with delay to verify parallelism
      storageService.uploadDelay = const Duration(milliseconds: 50);

      final startTime = DateTime.now();

      // Act: start operations on DIFFERENT items concurrently
      await Future.wait([
        coordinator.uploadAndSetPhoto(
          businessId: 'biz1',
          itemId: 'item1',
          jpegBytes: Uint8List.fromList([1, 2, 3]),
        ),
        coordinator.uploadAndSetPhoto(
          businessId: 'biz1',
          itemId: 'item2',
          jpegBytes: Uint8List.fromList([4, 5, 6]),
        ),
      ]);

      final elapsed = DateTime.now().difference(startTime);

      // Assert: operations completed in parallel (not sequential)
      // If sequential: 2 × 50ms = 100ms+
      // If parallel: max(50ms, 50ms) = 50ms+
      expect(elapsed.inMilliseconds, lessThan(90),
          reason: 'Different items should execute in parallel');

      // Verify both operations ran concurrently
      expect(storageService.maxConcurrentUploads, 2,
          reason: 'Different items can run concurrently');
    });

    test('Dirty item rejected before upload, upload count remains zero',
        () async {
      // Arrange
      final storageService = _FakeStorageService();
      final itemRepository = _FakeItemRepository();
      final coordinator = ItemPhotoCoordinator(
        itemRepository: itemRepository,
        storageService: storageService,
      );

      // Configure repository to report item as dirty (pending changes)
      itemRepository.itemEligibilityError = 'Item has pending changes. Please wait for synchronization to complete.';

      // Act: attempt photo upload on dirty item
      final result = await coordinator.uploadAndSetPhoto(
        businessId: 'biz1',
        itemId: 'dirty-item',
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Assert: operation failed before upload
      expect(result, isA<PhotoCoordinationFailure>());
      final failure = result as PhotoCoordinationFailure;
      expect(failure.message, contains('pending changes'));
      expect(storageService.completedUploads, 0,
          reason: 'No upload should have occurred for dirty item');
    });

    test('Missing item rejected before upload, upload count remains zero',
        () async {
      // Arrange
      final storageService = _FakeStorageService();
      final itemRepository = _FakeItemRepository();
      final coordinator = ItemPhotoCoordinator(
        itemRepository: itemRepository,
        storageService: storageService,
      );

      // Configure repository to report item as not found
      itemRepository.itemEligibilityError = 'Item not found';

      // Act: attempt photo upload on missing item
      final result = await coordinator.uploadAndSetPhoto(
        businessId: 'biz1',
        itemId: 'missing-item',
        jpegBytes: Uint8List.fromList([1, 2, 3]),
      );

      // Assert: operation failed before upload
      expect(result, isA<PhotoCoordinationFailure>());
      final failure = result as PhotoCoordinationFailure;
      expect(failure.message, contains('not found'));
      expect(storageService.completedUploads, 0,
          reason: 'No upload should have occurred for missing item');
    });
  });
}

class _FakeStorageService implements ItemStorageService {
  int _uploadCounter = 0;
  int _activeUploads = 0;
  int maxConcurrentUploads = 0;
  int completedUploads = 0;
  bool failNextUpload = false;
  Duration uploadDelay = Duration.zero;
  Future<void>? blockUntilReleased;

  @override
  Future<StorageUploadResult> uploadItemPhoto({
    required String businessId,
    required String itemId,
    required Uint8List jpegBytes,
  }) async {
    // Track active operations for concurrency verification
    _activeUploads++;
    if (_activeUploads > maxConcurrentUploads) {
      maxConcurrentUploads = _activeUploads;
    }

    try {
      // If blocked, wait for release
      if (blockUntilReleased != null) {
        await blockUntilReleased;
      }

      await Future.delayed(uploadDelay);

      if (failNextUpload) {
        failNextUpload = false;
        return StorageUploadFailure('Simulated upload failure');
      }

      _uploadCounter++;
      completedUploads++;
      return StorageUploadSuccess('storage://fake-upload-$_uploadCounter');
    } finally {
      _activeUploads--;
    }
  }

  @override
  Future<bool> deleteItemPhoto(String storagePath) async {
    return true;
  }

  @override
  Future<ItemSignedUrlResult> getSignedUrl(String storagePath) async {
    throw UnimplementedError();
  }
}

class _FakeItemRepository implements ItemRepository {
  bool failNextUpdate = false;
  String? itemEligibilityError; // null = eligible, non-null = error message

  @override
  Future<String?> checkItemPhotoEligibility({
    required String id,
    required String businessId,
  }) async {
    return itemEligibilityError; // Return eligibility status
  }

  @override
  Future<Item?> getItemById(String itemId, String businessId) async {
    // Return a fake item to allow coordinator to proceed
    return Item(
      id: itemId,
      businessId: businessId,
      categoryId: 'fake-cat',
      name: 'Fake Item',
      unitOfMeasure: 'unit',
      sellingPrice: Money.zero,
      reorderThreshold: Quantity.zero,
      isActive: true,
      imagePath: null,
    );
  }

  @override
  Future<String?> setItemPhotoWithConfirmation({
    required String id,
    required String businessId,
    required String newPhotoPath,
  }) async {
    if (failNextUpdate) {
      failNextUpdate = false;
      throw Exception('Simulated database failure');
    }
    return null; // No previous photo
  }

  @override
  Future<String?> removeItemPhotoWithConfirmation({
    required String id,
    required String businessId,
  }) async {
    if (failNextUpdate) {
      failNextUpdate = false;
      throw Exception('Simulated database failure');
    }
    return null; // No previous photo
  }

  @override
  Future<String?> getItemPhotoPath({
    required String businessId,
    required String itemId,
  }) async {
    return null; // No previous photo
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}
