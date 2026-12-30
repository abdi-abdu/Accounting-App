import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'item_repository.dart';
import 'item_storage_service.dart';

/// Result of a photo coordination operation.
sealed class PhotoCoordinationResult {}

/// Photo operation succeeded.
class PhotoCoordinationSuccess extends PhotoCoordinationResult {
  PhotoCoordinationSuccess(this.storagePath);

  /// The Storage path of the new photo (null if removed).
  final String? storagePath;
}

/// Photo operation failed.
class PhotoCoordinationFailure extends PhotoCoordinationResult {
  PhotoCoordinationFailure(this.message, {this.orphanedPath});

  final String message;

  /// Storage object that was orphaned (uploaded but not referenced).
  /// Should be cleaned up manually or by a background job.
  final String? orphanedPath;
}

/// Coordinates item photo operations across Storage and Database.
///
/// Phase 2 responsibilities:
/// - Upload new photo → Update database → Delete old photo (on success)
/// - Handle failures with compensation (restore database, delete orphan)
/// - Remove photo → Update database → Delete from Storage (on success)
/// - Report orphaned Storage objects when compensation fails
/// - Serialize photo operations per item (prevent concurrent modifications)
///
/// Design:
/// - All operations are online-only (no offline queue for image bytes)
/// - Database updates are confirmed (not fire-and-forget)
/// - Previous photo is preserved until database update succeeds
/// - Compensation attempts are logged; orphans reported clearly
/// - Operations for the same item are serialized to prevent race conditions
class ItemPhotoCoordinator {
  ItemPhotoCoordinator({
    required ItemRepository itemRepository,
    required ItemStorageService storageService,
  })  : _itemRepository = itemRepository,
        _storageService = storageService,
        _operationLocks = {};

  final ItemRepository _itemRepository;
  final ItemStorageService _storageService;

  // CORRECTION: Proper per-item operation serialization
  // Maps (businessId + itemId) to the currently executing operation Future
  final Map<String, Future<PhotoCoordinationResult>> _operationLocks;

  /// Upload and set a new item photo.
  ///
  /// Flow:
  /// 1. Upload new photo to Storage
  /// 2. Update database with new photo path (confirmed)
  /// 3. Delete previous photo from Storage (if exists)
  ///
  /// On database update failure:
  /// - Attempts to delete the newly uploaded photo (compensation)
  /// - Reports orphan if compensation fails
  /// - Preserves previous photo
  ///
  /// Returns [PhotoCoordinationSuccess] with new photo path, or
  /// [PhotoCoordinationFailure] with error details.
  Future<PhotoCoordinationResult> uploadAndSetPhoto({
    required String businessId,
    required String itemId,
    required Uint8List jpegBytes,
  }) async {
    final lockKey = '$businessId:$itemId';

    // CORRECTION: Proper serialization - loop until we can claim the lock
    while (true) {
      final existingOperation = _operationLocks[lockKey];
      if (existingOperation == null) {
        // No operation in progress - start ours
        break;
      }

      // Wait for existing operation to complete
      if (kDebugMode) {
        debugPrint('[photo] operation in progress for $itemId, waiting...');
      }
      try {
        await existingOperation;
      } catch (_) {
        // Ignore errors from previous operation
      }
      // Loop back to check if another operation started while we waited
    }

    // Start new operation and register it immediately
    final operation = _performUploadAndSet(
      businessId: businessId,
      itemId: itemId,
      jpegBytes: jpegBytes,
    );

    _operationLocks[lockKey] = operation;

    try {
      return await operation;
    } finally {
      // Only remove if our operation is still registered
      if (_operationLocks[lockKey] == operation) {
        _operationLocks.remove(lockKey);
      }
    }
  }

  /// Internal implementation of upload and set (without locking).
  Future<PhotoCoordinationResult> _performUploadAndSet({
    required String businessId,
    required String itemId,
    required Uint8List jpegBytes,
  }) async {
    if (kDebugMode) {
      debugPrint('[photo] uploadAndSet start: $itemId');
    }

    // CORRECTION: Check item eligibility before upload
    final eligibilityError = await _itemRepository.checkItemPhotoEligibility(
      id: itemId,
      businessId: businessId,
    );

    if (eligibilityError != null) {
      return PhotoCoordinationFailure(eligibilityError);
    }

    // Step 1: Upload new photo
    final uploadResult = await _storageService.uploadItemPhoto(
      businessId: businessId,
      itemId: itemId,
      jpegBytes: jpegBytes,
    );

    if (uploadResult is StorageUploadFailure) {
      return PhotoCoordinationFailure(uploadResult.message);
    }

    final newPhotoPath = (uploadResult as StorageUploadSuccess).storagePath;

    // Step 2: Update database with confirmed remote persistence
    String? previousPhotoPath;
    try {
      previousPhotoPath = await _itemRepository.setItemPhotoWithConfirmation(
        id: itemId,
        businessId: businessId,
        newPhotoPath: newPhotoPath,
      );
    } catch (e) {
      // Database update failed — attempt compensation
      if (kDebugMode) {
        debugPrint('[photo] database update failed, compensating: $e');
      }

      final deleted = await _storageService.deleteItemPhoto(newPhotoPath);
      if (!deleted) {
        // Compensation failed — report orphaned object
        if (kDebugMode) {
          debugPrint('[photo] ORPHAN: $newPhotoPath (failed to delete after DB error)');
        }
        return PhotoCoordinationFailure(
          'Database update failed: $e',
          orphanedPath: newPhotoPath,
        );
      }

      return PhotoCoordinationFailure('Database update failed: $e');
    }

    // Step 3: Delete previous photo (best-effort, doesn't fail operation)
    if (previousPhotoPath != null) {
      // CORRECTION 4: Verify object is not currently referenced before deletion
      final currentItem = await _itemRepository.getItemById(itemId, businessId);
      final currentPhotoPath = currentItem?.imagePath;

      if (currentPhotoPath != previousPhotoPath) {
        // Safe to delete — not currently referenced
        if (kDebugMode) {
          debugPrint('[photo] deleting previous photo: $previousPhotoPath');
        }

        final deleted = await _storageService.deleteItemPhoto(previousPhotoPath);
        if (!deleted) {
          if (kDebugMode) {
            debugPrint('[photo] WARNING: failed to delete previous photo: $previousPhotoPath');
          }
          // Don't fail the operation — new photo is set successfully
        }
      } else {
        // Previous photo is currently referenced — do not delete
        if (kDebugMode) {
          debugPrint('[photo] WARNING: previous photo $previousPhotoPath is currently referenced, not deleting');
        }
      }
    }

    if (kDebugMode) {
      debugPrint('[photo] uploadAndSet success: $newPhotoPath');
    }

    return PhotoCoordinationSuccess(newPhotoPath);
  }

  /// Replace an existing item photo.
  ///
  /// Flow identical to uploadAndSetPhoto (previous photo is preserved
  /// until database update succeeds, then deleted).
  ///
  /// Returns [PhotoCoordinationSuccess] with new photo path, or
  /// [PhotoCoordinationFailure] with error details.
  Future<PhotoCoordinationResult> replacePhoto({
    required String businessId,
    required String itemId,
    required Uint8List jpegBytes,
  }) async {
    // Replace is identical to upload-and-set (previous photo preserved until confirmed)
    return uploadAndSetPhoto(
      businessId: businessId,
      itemId: itemId,
      jpegBytes: jpegBytes,
    );
  }

  /// Remove an item photo.
  ///
  /// Flow:
  /// 1. Update database to null (confirmed)
  /// 2. Delete photo from Storage (best-effort)
  ///
  /// On database update failure:
  /// - Preserves existing photo in database
  ///
  /// Returns [PhotoCoordinationSuccess] with null path, or
  /// [PhotoCoordinationFailure] with error details.
  Future<PhotoCoordinationResult> removePhoto({
    required String businessId,
    required String itemId,
  }) async {
    final lockKey = '$businessId:$itemId';

    // CORRECTION: Proper serialization - loop until we can claim the lock
    while (true) {
      final existingOperation = _operationLocks[lockKey];
      if (existingOperation == null) {
        // No operation in progress - start ours
        break;
      }

      // Wait for existing operation to complete
      if (kDebugMode) {
        debugPrint('[photo] operation in progress for $itemId, waiting...');
      }
      try {
        await existingOperation;
      } catch (_) {
        // Ignore errors from previous operation
      }
      // Loop back to check if another operation started while we waited
    }

    // Start new operation and register it immediately
    final operation = _performRemove(
      businessId: businessId,
      itemId: itemId,
    );

    _operationLocks[lockKey] = operation;

    try {
      return await operation;
    } finally {
      // Only remove if our operation is still registered
      if (_operationLocks[lockKey] == operation) {
        _operationLocks.remove(lockKey);
      }
    }
  }

  /// Internal implementation of remove (without locking).
  Future<PhotoCoordinationResult> _performRemove({
    required String businessId,
    required String itemId,
  }) async {
    if (kDebugMode) {
      debugPrint('[photo] remove start: $itemId');
    }

    // CORRECTION: Check item eligibility before operation
    final eligibilityError = await _itemRepository.checkItemPhotoEligibility(
      id: itemId,
      businessId: businessId,
    );

    if (eligibilityError != null) {
      return PhotoCoordinationFailure(eligibilityError);
    }

    // Step 1: Update database with confirmed remote persistence
    String? previousPhotoPath;
    try {
      previousPhotoPath = await _itemRepository.removeItemPhotoWithConfirmation(
        id: itemId,
        businessId: businessId,
      );
    } catch (e) {
      // Database update failed — previous photo preserved
      return PhotoCoordinationFailure('Database update failed: $e');
    }

    if (previousPhotoPath == null) {
      // No photo to delete
      return PhotoCoordinationSuccess(null);
    }

    // Step 2: Delete photo from Storage (best-effort, doesn't fail operation)
    // CORRECTION 4: Verify object is not currently referenced before deletion
    final currentItem = await _itemRepository.getItemById(itemId, businessId);
    final currentPhotoPath = currentItem?.imagePath;

    if (currentPhotoPath != previousPhotoPath) {
      // Safe to delete — not currently referenced
      if (kDebugMode) {
        debugPrint('[photo] deleting photo: $previousPhotoPath');
      }

      final deleted = await _storageService.deleteItemPhoto(previousPhotoPath);
      if (!deleted) {
        if (kDebugMode) {
          debugPrint('[photo] WARNING: failed to delete photo: $previousPhotoPath');
        }
        // Don't fail the operation — database is updated successfully
      }
    } else {
      // Previous photo is currently referenced — should not happen in remove flow
      if (kDebugMode) {
        debugPrint('[photo] WARNING: photo $previousPhotoPath is currently referenced, not deleting');
      }
    }

    if (kDebugMode) {
      debugPrint('[photo] remove success');
    }

    return PhotoCoordinationSuccess(null);
  }
}

final itemPhotoCoordinatorProvider = Provider<ItemPhotoCoordinator>((ref) {
  return ItemPhotoCoordinator(
    itemRepository: ref.watch(itemRepositoryProvider),
    storageService: ref.watch(itemStorageServiceProvider),
  );
});
