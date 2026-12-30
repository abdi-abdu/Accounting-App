import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/core/services/image_processing_service.dart';
import 'package:image/image.dart' as img;

void main() {
  group('ImageProcessingService', () {
    late ImageProcessingService service;

    setUp(() {
      service = ImageProcessingService();
    });

    test('processes a valid image successfully', () async {
      // Create a simple test image (100x100 red square)
      final image = img.Image(width: 100, height: 100);
      img.fill(image, color: img.ColorRgb8(255, 0, 0));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;
      expect(success.jpegBytes, isNotEmpty);
      expect(success.width, 100);
      expect(success.height, 100);
      expect(success.sizeInBytes, lessThan(1024 * 1024)); // Less than 1 MB
    });

    test('resizes large images proportionally (landscape)', () async {
      // Create a large landscape image (1024x768)
      final image = img.Image(width: 1024, height: 768);
      img.fill(image, color: img.ColorRgb8(0, 255, 0));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Should resize to 512x384 (preserving 4:3 aspect ratio)
      expect(success.width, 512);
      expect(success.height, 384);
      expect(success.sizeInBytes, lessThan(1024 * 1024));
    });

    test('resizes large images proportionally (portrait)', () async {
      // Create a large portrait image (768x1024)
      final image = img.Image(width: 768, height: 1024);
      img.fill(image, color: img.ColorRgb8(0, 0, 255));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Should resize to 384x512 (preserving 3:4 aspect ratio)
      expect(success.width, 384);
      expect(success.height, 512);
      expect(success.sizeInBytes, lessThan(1024 * 1024));
    });

    test('preserves aspect ratio for non-standard dimensions', () async {
      // Create image with unusual aspect ratio (900x300 = 3:1)
      final image = img.Image(width: 900, height: 300);
      img.fill(image, color: img.ColorRgb8(128, 128, 128));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Should resize to 512x171 (preserving 3:1 ratio, rounded)
      expect(success.width, 512);
      expect(success.height, 171);

      // Verify aspect ratio preserved (within rounding tolerance)
      final originalRatio = 900.0 / 300.0;
      final newRatio = success.width / success.height;
      expect((newRatio - originalRatio).abs(), lessThan(0.01));
    });

    test('does not resize images already smaller than max dimension', () async {
      // Create small image (200x200)
      final image = img.Image(width: 200, height: 200);
      img.fill(image, color: img.ColorRgb8(255, 255, 0));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Should keep original size
      expect(success.width, 200);
      expect(success.height, 200);
    });

    test('converts PNG to JPEG', () async {
      // Create PNG image
      final image = img.Image(width: 100, height: 100);
      img.fill(image, color: img.ColorRgb8(255, 128, 64));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Verify output is JPEG by decoding
      final decoded = img.decodeJpg(success.jpegBytes);
      expect(decoded, isNotNull);
      expect(decoded!.width, 100);
      expect(decoded.height, 100);
    });

    test('compresses image to below 1 MB', () async {
      // Create a large, complex image (512x512 with noise pattern)
      final image = img.Image(width: 512, height: 512);

      // Fill with pseudo-random pattern (harder to compress)
      for (var y = 0; y < 512; y++) {
        for (var x = 0; x < 512; x++) {
          final r = (x * y) % 256;
          final g = (x + y) % 256;
          final b = (x - y).abs() % 256;
          image.setPixelRgb(x, y, r, g, b);
        }
      }

      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Must be below 1 MB limit
      expect(success.sizeInBytes, lessThan(1024 * 1024));
    });

    test('rejects invalid image data', () async {
      // Create invalid bytes (not a valid image format)
      final invalidBytes = Uint8List.fromList([1, 2, 3, 4, 5]);

      final result = await service.processImage(invalidBytes);

      expect(result, isA<ImageProcessingFailure>());
      final failure = result as ImageProcessingFailure;
      expect(failure.message, contains('Invalid or unsupported'));
    });

    test('rejects empty image data', () async {
      final emptyBytes = Uint8List(0);

      final result = await service.processImage(emptyBytes);

      expect(result, isA<ImageProcessingFailure>());
    });

    test('handles corrupted image data', () async {
      // Create partial PNG header (corrupted)
      final corruptedBytes = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
        // ... but no actual image data
      ]);

      final result = await service.processImage(corruptedBytes);

      expect(result, isA<ImageProcessingFailure>());
    });

    test('processes square images correctly', () async {
      // Create square image (600x600)
      final image = img.Image(width: 600, height: 600);
      img.fill(image, color: img.ColorRgb8(200, 100, 50));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Should resize to 512x512 (square preserved)
      expect(success.width, 512);
      expect(success.height, 512);
    });

    test('handles extreme aspect ratios', () async {
      // Create very wide image (2048x256 = 8:1)
      final image = img.Image(width: 2048, height: 256);
      img.fill(image, color: img.ColorRgb8(50, 150, 250));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;

      // Should resize to 512x64 (preserving 8:1 ratio)
      expect(success.width, 512);
      expect(success.height, 64);
      expect(success.sizeInBytes, lessThan(1024 * 1024));
    });

    test('processes minimum size image (1x1)', () async {
      // Create minimal valid image
      final image = img.Image(width: 1, height: 1);
      img.fill(image, color: img.ColorRgb8(128, 128, 128));
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final result = await service.processImage(pngBytes);

      expect(result, isA<ImageProcessingSuccess>());
      final success = result as ImageProcessingSuccess;
      expect(success.width, 1);
      expect(success.height, 1);
    });
  });
}
