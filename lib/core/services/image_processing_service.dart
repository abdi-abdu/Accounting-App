import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

/// Result of image processing operation.
sealed class ImageProcessingResult {}

/// Image processed successfully.
class ImageProcessingSuccess extends ImageProcessingResult {
  ImageProcessingSuccess({
    required this.jpegBytes,
    required this.width,
    required this.height,
    required this.sizeInBytes,
  });

  final Uint8List jpegBytes;
  final int width;
  final int height;
  final int sizeInBytes;
}

/// Image processing failed.
class ImageProcessingFailure extends ImageProcessingResult {
  ImageProcessingFailure(this.message);

  final String message;
}

/// Service for processing item photos before upload to Supabase Storage.
///
/// Responsibilities:
/// - Decode image from bytes (supports common formats: JPEG, PNG, BMP, GIF, WebP)
/// - Correct EXIF orientation where supported
/// - Resize proportionally to max 512px longest dimension
/// - Convert to JPEG format
/// - Compress to below 1 MB
/// - Preserve aspect ratio
/// - Handle invalid/corrupted images safely
class ImageProcessingService {
  /// Maximum dimension (width or height) for processed images.
  static const int maxDimension = 512;

  /// Maximum file size in bytes (1 MB).
  static const int maxSizeBytes = 1024 * 1024;

  /// JPEG quality setting (0-100). Start at 85 for good quality/size balance.
  static const int initialJpegQuality = 85;

  /// Minimum JPEG quality to try before giving up.
  static const int minJpegQuality = 50;

  /// Process an image from raw bytes.
  ///
  /// Returns [ImageProcessingSuccess] with processed JPEG bytes and metadata,
  /// or [ImageProcessingFailure] if the image cannot be processed.
  Future<ImageProcessingResult> processImage(Uint8List imageBytes) async {
    try {
      // Decode the image (supports JPEG, PNG, BMP, GIF, WebP, etc.)
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        return ImageProcessingFailure('Invalid or unsupported image format');
      }

      // Correct orientation based on EXIF data (if present)
      final orientedImage = img.bakeOrientation(image);

      // Calculate new dimensions preserving aspect ratio
      final resized = _resizeImage(orientedImage);

      // Convert to JPEG and compress
      final compressed = await _compressToJpeg(resized);

      return compressed;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[image] processing error: ${e.runtimeType} $e');
      }
      return ImageProcessingFailure('Failed to process image: $e');
    }
  }

  /// Resize image proportionally to fit within maxDimension × maxDimension.
  /// Preserves aspect ratio. Returns original if already smaller than max.
  img.Image _resizeImage(img.Image image) {
    final width = image.width;
    final height = image.height;

    // Already fits within constraints
    if (width <= maxDimension && height <= maxDimension) {
      return image;
    }

    // Calculate new dimensions preserving aspect ratio
    final aspectRatio = width / height;
    int newWidth;
    int newHeight;

    if (width > height) {
      // Landscape or square
      newWidth = maxDimension;
      newHeight = (maxDimension / aspectRatio).round();
    } else {
      // Portrait
      newHeight = maxDimension;
      newWidth = (maxDimension * aspectRatio).round();
    }

    if (kDebugMode) {
      debugPrint('[image] resizing ${width}x$height → ${newWidth}x$newHeight');
    }

    return img.copyResize(
      image,
      width: newWidth,
      height: newHeight,
      interpolation: img.Interpolation.linear,
    );
  }

  /// Compress image to JPEG format below maxSizeBytes.
  /// Tries multiple quality levels if necessary.
  Future<ImageProcessingResult> _compressToJpeg(img.Image image) async {
    int quality = initialJpegQuality;

    while (quality >= minJpegQuality) {
      final jpegBytes = Uint8List.fromList(
        img.encodeJpg(image, quality: quality),
      );

      if (kDebugMode) {
        debugPrint('[image] JPEG quality=$quality, size=${jpegBytes.length} bytes');
      }

      if (jpegBytes.length <= maxSizeBytes) {
        return ImageProcessingSuccess(
          jpegBytes: jpegBytes,
          width: image.width,
          height: image.height,
          sizeInBytes: jpegBytes.length,
        );
      }

      // Reduce quality and try again
      quality -= 10;
    }

    // Could not compress below target size even at minimum quality
    return ImageProcessingFailure(
      'Image too large to compress below 1 MB (tried quality $minJpegQuality-$initialJpegQuality)',
    );
  }
}

final imageProcessingServiceProvider = Provider<ImageProcessingService>((ref) {
  return ImageProcessingService();
});
