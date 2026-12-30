import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/item_photo_coordinator.dart';

/// Status of a photo operation.
enum ItemPhotoOperationStatus {
  idle,
  processing,
  uploading,
  success,
  error,
}

/// State for item photo operations.
class ItemPhotoState {
  const ItemPhotoState({
    this.status = ItemPhotoOperationStatus.idle,
    this.errorMessage,
    this.pendingPhotoBytes,
  });

  final ItemPhotoOperationStatus status;
  final String? errorMessage;
  final Uint8List? pendingPhotoBytes;

  ItemPhotoState copyWith({
    ItemPhotoOperationStatus? status,
    String? errorMessage,
    Uint8List? pendingPhotoBytes,
  }) {
    return ItemPhotoState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      pendingPhotoBytes: pendingPhotoBytes,
    );
  }

  bool get isOperating =>
      status == ItemPhotoOperationStatus.processing ||
      status == ItemPhotoOperationStatus.uploading;
}

/// Controller for item photo operations.
class ItemPhotoController extends StateNotifier<ItemPhotoState> {
  ItemPhotoController({
    required ItemPhotoCoordinator coordinator,
  })  : _coordinator = coordinator,
        super(const ItemPhotoState());

  final ItemPhotoCoordinator _coordinator;

  /// Set pending photo bytes for preview.
  void setPendingPhoto(Uint8List? bytes) {
    state = state.copyWith(
      pendingPhotoBytes: bytes,
      status: bytes != null
          ? ItemPhotoOperationStatus.idle
          : ItemPhotoOperationStatus.idle,
      errorMessage: null,
    );
  }

  /// Upload a photo for an item.
  /// Returns true on success, false on failure.
  Future<bool> uploadPhoto({
    required String businessId,
    required String itemId,
    required Uint8List jpegBytes,
  }) async {
    if (kDebugMode) {
      debugPrint('[photo-controller] uploading photo for item $itemId');
    }

    state = state.copyWith(
      status: ItemPhotoOperationStatus.uploading,
      errorMessage: null,
    );

    try {
      final result = await _coordinator.uploadAndSetPhoto(
        businessId: businessId,
        itemId: itemId,
        jpegBytes: jpegBytes,
      );

      if (result is PhotoCoordinationSuccess) {
        state = state.copyWith(
          status: ItemPhotoOperationStatus.success,
          pendingPhotoBytes: null,
        );
        return true;
      } else {
        final failure = result as PhotoCoordinationFailure;
        state = state.copyWith(
          status: ItemPhotoOperationStatus.error,
          errorMessage: failure.message,
        );
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[photo-controller] upload error: $e');
      }
      state = state.copyWith(
        status: ItemPhotoOperationStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Remove a photo from an item.
  /// Returns true on success, false on failure.
  Future<bool> removePhoto({
    required String businessId,
    required String itemId,
  }) async {
    if (kDebugMode) {
      debugPrint('[photo-controller] removing photo for item $itemId');
    }

    state = state.copyWith(
      status: ItemPhotoOperationStatus.uploading,
      errorMessage: null,
    );

    try {
      final result = await _coordinator.removePhoto(
        businessId: businessId,
        itemId: itemId,
      );

      if (result is PhotoCoordinationSuccess) {
        state = state.copyWith(
          status: ItemPhotoOperationStatus.success,
        );
        return true;
      } else {
        final failure = result as PhotoCoordinationFailure;
        state = state.copyWith(
          status: ItemPhotoOperationStatus.error,
          errorMessage: failure.message,
        );
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[photo-controller] remove error: $e');
      }
      state = state.copyWith(
        status: ItemPhotoOperationStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Reset the controller state.
  void reset() {
    state = const ItemPhotoState();
  }

  /// Set error message.
  void setError(String message) {
    state = state.copyWith(
      status: ItemPhotoOperationStatus.error,
      errorMessage: message,
    );
  }

  /// Set status directly.
  void setStatus(ItemPhotoOperationStatus status) {
    state = state.copyWith(
      status: status,
      errorMessage: status == ItemPhotoOperationStatus.idle ? null : state.errorMessage,
    );
  }
}

final itemPhotoControllerProvider =
    StateNotifierProvider.autoDispose<ItemPhotoController, ItemPhotoState>(
  (ref) {
    return ItemPhotoController(
      coordinator: ref.watch(itemPhotoCoordinatorProvider),
    );
  },
);
