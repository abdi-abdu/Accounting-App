import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../categories/data/category_repository.dart';
import '../../data/item_repository.dart';
import '../../domain/item.dart';
import 'item_form_state.dart';

/// Controller for the item form (create or edit).
class ItemFormController extends StateNotifier<ItemFormState> {
  ItemFormController(this._repository, this._categoryRepository, this._ref)
      : super(const ItemFormState());

  final ItemRepository _repository;
  final CategoryRepository _categoryRepository;
  final Ref _ref;

  void setName(String value) {
    state = state.copyWith(name: value, nameError: null);
  }

  void setCategoryId(String value) {
    state = state.copyWith(categoryId: value, categoryError: null);
  }

  void setUnitOfMeasure(String value) {
    state = state.copyWith(unitOfMeasure: value, unitError: null);
  }

  void setSellingPriceText(String value) {
    state = state.copyWith(sellingPriceText: value, priceError: null);
  }

  void setReorderThresholdText(String value) {
    state = state.copyWith(reorderThresholdText: value, thresholdError: null);
  }

  /// Loads an existing item into the form (edit mode).
  void loadItem(Item item) {
    state = ItemFormState(
      id: item.id,
      name: item.name,
      categoryId: item.categoryId,
      originalCategoryId: item.categoryId, // Track original for validation
      unitOfMeasure: item.unitOfMeasure,
      sellingPriceText: item.sellingPrice.toDisplayString(),
      reorderThresholdText: item.reorderThreshold.toDisplayString(),
    );
  }

  /// Validates and submits (create or update).
  Future<bool> submit(String Function(String) l10n) async {
    final profile = _ref.read(currentProfileProvider).valueOrNull;
    if (profile?.businessId == null) return false;

    final businessId = profile!.businessId!;

    // Fetch the selected category to check if it's active (only if a category was selected)
    bool selectedCategoryIsActive = true;
    if (state.categoryId.isNotEmpty) {
      final selectedCategory = await _categoryRepository.getCategoryById(
        state.categoryId,
        businessId,
      );

      if (selectedCategory == null) {
        // Category doesn't exist - shouldn't happen in normal flow, but treat as validation error
        selectedCategoryIsActive = false; // Will be caught by validation
      } else {
        selectedCategoryIsActive = selectedCategory.isActive;
      }
    }

    final validationResult = ItemFormValidator.validate(
      state,
      l10n,
      selectedCategoryIsActive: selectedCategoryIsActive,
    );

    switch (validationResult) {
      case ItemFormInvalid(:final errors):
        state = errors;
        return false;

      case ItemFormValid(
          :final name,
          :final categoryId,
          :final unitOfMeasure,
          :final sellingPrice,
          :final reorderThreshold,
        ):
        if (state.id == null) {
          // Create
          await _repository.createItem(
            businessId: businessId,
            categoryId: categoryId,
            name: name,
            unitOfMeasure: unitOfMeasure,
            sellingPrice: sellingPrice,
            reorderThreshold: reorderThreshold,
          );
        } else {
          // Update
          await _repository.updateItem(
            id: state.id!,
            businessId: businessId,
            categoryId: categoryId,
            name: name,
            unitOfMeasure: unitOfMeasure,
            sellingPrice: sellingPrice,
            reorderThreshold: reorderThreshold,
          );
        }
        return true;
    }
  }
}

final itemFormControllerProvider =
    StateNotifierProvider.autoDispose<ItemFormController, ItemFormState>((ref) {
  return ItemFormController(
    ref.watch(itemRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
    ref,
  );
});
