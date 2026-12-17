import '../../../../shared_models/money.dart';
import '../../../../shared_models/quantity.dart';
import '../../domain/item_rules.dart';

/// Form state for creating/editing an item (UC-05.1, UC-05.2).
class ItemFormState {
  const ItemFormState({
    this.id,
    this.name = '',
    this.categoryId = '',
    this.originalCategoryId, // The category when editing started (for unchanged check)
    this.unitOfMeasure = '',
    this.sellingPriceText = '',
    this.reorderThresholdText = '',
    this.nameError,
    this.categoryError,
    this.unitError,
    this.priceError,
    this.thresholdError,
  });

  final String? id; // null = create mode, non-null = edit mode
  final String name;
  final String categoryId;
  final String? originalCategoryId; // Tracks the item's original category for edit mode
  final String unitOfMeasure;
  final String sellingPriceText; // User input as string (e.g. "12.50")
  final String reorderThresholdText; // User input as string (e.g. "5")

  final String? nameError;
  final String? categoryError;
  final String? unitError;
  final String? priceError;
  final String? thresholdError;

  bool get hasErrors =>
      nameError != null ||
      categoryError != null ||
      unitError != null ||
      priceError != null ||
      thresholdError != null;

  ItemFormState copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? originalCategoryId,
    String? unitOfMeasure,
    String? sellingPriceText,
    String? reorderThresholdText,
    String? nameError,
    String? categoryError,
    String? unitError,
    String? priceError,
    String? thresholdError,
  }) {
    return ItemFormState(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      originalCategoryId: originalCategoryId ?? this.originalCategoryId,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      sellingPriceText: sellingPriceText ?? this.sellingPriceText,
      reorderThresholdText: reorderThresholdText ?? this.reorderThresholdText,
      nameError: nameError,
      categoryError: categoryError,
      unitError: unitError,
      priceError: priceError,
      thresholdError: thresholdError,
    );
  }
}

/// Validation result for item form submission.
sealed class ItemFormValidationResult {}

class ItemFormValid extends ItemFormValidationResult {
  ItemFormValid({
    required this.name,
    required this.categoryId,
    required this.unitOfMeasure,
    required this.sellingPrice,
    required this.reorderThreshold,
  });

  final String name;
  final String categoryId;
  final String unitOfMeasure;
  final Money sellingPrice;
  final Quantity reorderThreshold;
}

class ItemFormInvalid extends ItemFormValidationResult {
  ItemFormInvalid(this.errors);
  final ItemFormState errors;
}

/// Pure validation logic (testable, no Riverpod).
class ItemFormValidator {
  static ItemFormValidationResult validate(
    ItemFormState state,
    String Function(String) l10n, {
    required bool selectedCategoryIsActive,
  }) {
    String? nameError;
    String? categoryError;
    String? unitError;
    String? priceError;
    String? thresholdError;

    // Name: 1-100 chars
    if (state.name.trim().isEmpty) {
      nameError = l10n('itemErrorNameEmpty');
    } else if (state.name.trim().length > 100) {
      nameError = l10n('itemErrorNameTooLong');
    }

    // Category: must be selected AND follow active/inactive rules
    if (state.categoryId.isEmpty) {
      categoryError = l10n('itemErrorCategoryNotSelected');
    } else {
      // Call validateItemCategory from domain layer
      final categoryValidation = validateItemCategory(
        isNewItem: state.id == null,
        currentCategoryId: state.originalCategoryId,
        selectedCategoryId: state.categoryId,
        selectedCategoryIsActive: selectedCategoryIsActive,
      );
      
      switch (categoryValidation) {
        case ItemCategoryValid():
          // OK
          break;
        case ItemCategoryMustBeActive():
          categoryError = l10n('itemErrorCategoryMustBeActive');
      }
    }

    // Unit: not empty
    if (state.unitOfMeasure.trim().isEmpty) {
      unitError = l10n('itemErrorUnitEmpty');
    }

    // Price: must parse successfully, not be negative, and not be zero
    Money? sellingPrice;
    final priceParseResult = Money.parse(state.sellingPriceText);
    switch (priceParseResult) {
      case MoneyParseSuccess(:final value):
        if (value.isNegative) {
          priceError = l10n('itemErrorPriceNegative');
        } else if (value.isZero) {
          priceError = l10n('itemErrorPriceZero');
        } else {
          sellingPrice = value;
        }
      case MoneyParseEmpty():
      case MoneyParseInvalidFormat():
      case MoneyParseNegative():
      case MoneyParseTooManyDecimals():
        priceError = l10n('itemErrorPriceInvalid');
    }

    // Threshold: must parse successfully, be non-negative, and be allowed for the unit
    Quantity? threshold;
    final thresholdTrimmed = state.reorderThresholdText.trim();
    if (thresholdTrimmed.isNotEmpty) {
      final quantityParseResult = Quantity.parse(thresholdTrimmed);
      switch (quantityParseResult) {
        case QuantityParseSuccess(:final value):
          threshold = value;
          
          // Validate against domain rules
          final thresholdValidation = validateItemThreshold(
            threshold: value,
            unit: state.unitOfMeasure.trim(),
          );
          
          switch (thresholdValidation) {
            case ItemThresholdValid():
              // OK
              break;
            case ItemThresholdNegative():
              thresholdError = l10n('itemErrorThresholdNegative');
            case ItemThresholdFractionalForCountableUnit():
              thresholdError = l10n('itemErrorThresholdFractional');
          }
        case QuantityParseEmpty():
          threshold = Quantity.zero;
        case QuantityParseInvalidFormat():
        case QuantityParseTooManyDecimals():
        case QuantityParseNegative():
          thresholdError = l10n('itemErrorThresholdInvalid');
      }
    } else {
      threshold = Quantity.zero;
    }

    if (nameError != null ||
        categoryError != null ||
        unitError != null ||
        priceError != null ||
        thresholdError != null) {
      return ItemFormInvalid(state.copyWith(
        nameError: nameError,
        categoryError: categoryError,
        unitError: unitError,
        priceError: priceError,
        thresholdError: thresholdError,
      ));
    }

    return ItemFormValid(
      name: state.name.trim(),
      categoryId: state.categoryId,
      unitOfMeasure: state.unitOfMeasure.trim(),
      sellingPrice: sellingPrice!,
      reorderThreshold: threshold!,
    );
  }
}
