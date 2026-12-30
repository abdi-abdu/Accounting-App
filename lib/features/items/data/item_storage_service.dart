import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/supabase_client_provider.dart';

/// Result of a storage upload operation.
sealed class StorageUploadResult {}

/// Upload succeeded.
class StorageUploadSuccess extends StorageUploadResult {
  StorageUploadSuccess(this.storagePath);

  /// The Storage object path (e.g., business_id/item_id/photo_<uuid>.jpg).
  final String storagePath;
}

/// Upload failed.
class StorageUploadFailure extends StorageUploadResult {
  StorageUploadFailure(this.message);

  final String message;
}

/// Result of signed URL generation.
sealed class ItemSignedUrlResult {}

/// Signed URL generated successfully.
class ItemSignedUrlSuccess extends ItemSignedUrlResult {
  ItemSignedUrlSuccess(this.url, this.expiresAt);

  final String url;
  final DateTime expiresAt;
}

/// Signed URL generation failed.
class ItemSignedUrlFailure extends ItemSignedUrlResult {
  ItemSignedUrlFailure(this.message);

  final String message;
}

/// Service for managing item photos in Supabase Storage.
///
/// Uses the private `item-images` bucket with RLS policies enforcing
/// business_id/item_id path structure. Only authenticated users can
/// upload/read photos for their own business's items.
///
/// Responsibilities:
/// - Upload JPEG files to Storage with unique paths
/// - Enforce business_id/item_id/photo_<uuid>.jpg path structure
/// - Generate signed URLs with reasonable expiry (1 hour)
/// - Delete photos when items are deleted or photos replaced
/// - Never persist signed URLs (generate on-demand)
class ItemStorageService {
  ItemStorageService({
    required SupabaseClient supabase,
  })  : _supabase = supabase,
        _uuid = const Uuid();

  final SupabaseClient _supabase;
  final Uuid _uuid;

  static const String _bucketName = 'item-images';

  /// Default expiry for signed URLs (1 hour).
  /// Long enough to avoid frequent regeneration, short enough to remain secure.
  static const int _signedUrlExpirySeconds = 3600;

  /// Upload a JPEG image for an item.
  ///
  /// [businessId] and [itemId] are used to construct the Storage path.
  /// [jpegBytes] must be a valid JPEG file (processed by ImageProcessingService).
  ///
  /// Returns [StorageUploadSuccess] with the Storage path on success,
  /// or [StorageUploadFailure] on error.
  Future<StorageUploadResult> uploadItemPhoto({
    required String businessId,
    required String itemId,
    required Uint8List jpegBytes,
  }) async {
    try {
      // Generate unique filename
      final uniqueId = _uuid.v4();
      final filename = 'photo_$uniqueId.jpg';

      // Construct path enforcing business_id/item_id structure
      final storagePath = '$businessId/$itemId/$filename';

      if (kDebugMode) {
        debugPrint('[storage] uploading to $storagePath (${jpegBytes.length} bytes)');
      }

      // Upload to Storage
      // The INSERT policy verifies that:
      // 1. User is authenticated
      // 2. User's business_id matches path[1]
      // 3. Item exists and belongs to user's business
      await _supabase.storage.from(_bucketName).uploadBinary(
            storagePath,
            jpegBytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: false, // Fail if file already exists (should never happen with UUIDs)
            ),
          );

      if (kDebugMode) {
        debugPrint('[storage] upload success: $storagePath');
      }

      return StorageUploadSuccess(storagePath);
    } on StorageException catch (e) {
      if (kDebugMode) {
        debugPrint('[storage] StorageException: ${e.message} (${e.statusCode})');
      }
      return StorageUploadFailure('Upload failed: ${e.message}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[storage] upload error: ${e.runtimeType} $e');
      }
      return StorageUploadFailure('Upload failed: $e');
    }
  }

  /// Generate a signed URL for an item photo.
  ///
  /// [storagePath] is the full Storage object path (business_id/item_id/photo_<uuid>.jpg).
  ///
  /// The SELECT policy verifies that the user is authenticated and the item
  /// belongs to their business before granting access.
  ///
  /// Returns [ItemSignedUrlSuccess] with URL and expiry time, or [ItemSignedUrlFailure] on error.
  Future<ItemSignedUrlResult> getSignedUrl(String storagePath) async {
    try {
      if (kDebugMode) {
        debugPrint('[storage] generating signed URL for $storagePath');
      }

      final url = await _supabase.storage.from(_bucketName).createSignedUrl(
            storagePath,
            _signedUrlExpirySeconds,
          );

      final expiresAt = DateTime.now().add(
        const Duration(seconds: _signedUrlExpirySeconds),
      );

      if (kDebugMode) {
        debugPrint('[storage] signed URL expires at $expiresAt');
      }

      return ItemSignedUrlSuccess(url, expiresAt);
    } on StorageException catch (e) {
      if (kDebugMode) {
        debugPrint('[storage] StorageException: ${e.message} (${e.statusCode})');
      }
      return ItemSignedUrlFailure('Failed to generate URL: ${e.message}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[storage] signed URL error: ${e.runtimeType} $e');
      }
      return ItemSignedUrlFailure('Failed to generate URL: $e');
    }
  }

  /// Delete an item photo from Storage.
  ///
  /// [storagePath] is the full Storage object path.
  ///
  /// The DELETE policy verifies that the user is authenticated and the item
  /// belongs to their business before allowing deletion.
  ///
  /// Returns true on success, false on failure. Logs errors but does not throw.
  Future<bool> deleteItemPhoto(String storagePath) async {
    try {
      if (kDebugMode) {
        debugPrint('[storage] deleting $storagePath');
      }

      await _supabase.storage.from(_bucketName).remove([storagePath]);

      if (kDebugMode) {
        debugPrint('[storage] delete success: $storagePath');
      }

      return true;
    } on StorageException catch (e) {
      if (kDebugMode) {
        debugPrint('[storage] StorageException: ${e.message} (${e.statusCode})');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[storage] delete error: ${e.runtimeType} $e');
      }
      return false;
    }
  }
}

final itemStorageServiceProvider = Provider<ItemStorageService>((ref) {
  return ItemStorageService(
    supabase: ref.watch(supabaseClientProvider),
  );
});
