/// Validation rules for item names (UC-05, Module 3 §2.5).
///
/// No Flutter or Drift imports — pure Dart business logic only.
library;

import '../../../shared_models/quantity.dart';
import 'units_of_measure.dart';

/// Result of item name validation. Pattern-match on this, never catch exceptions.
sealed class ItemNameValidationResult {
  const ItemNameValidationResult();
}

final class ItemNameValid extends ItemNameValidationResult {
  const ItemNameValid();
}

final class ItemNameEmpty extends ItemNameValidationResult {
  const ItemNameEmpty();
}

final class ItemNameTooLong extends ItemNameValidationResult {
  const ItemNameTooLong();
}

final class ItemNameDuplicate extends ItemNameValidationResult {
  const ItemNameDuplicate(this.existingName);
  final String existingName;
}

/// Result of item category validation.
sealed class ItemCategoryValidationResult {
  const ItemCategoryValidationResult();
}

final class ItemCategoryValid extends ItemCategoryValidationResult {
  const ItemCategoryValid();
}

final class ItemCategoryMustBeActive extends ItemCategoryValidationResult {
  const ItemCategoryMustBeActive();
}

/// Result of item reorder threshold validation.
sealed class ItemThresholdValidationResult {
  const ItemThresholdValidationResult();
}

final class ItemThresholdValid extends ItemThresholdValidationResult {
  const ItemThresholdValid();
}

final class ItemThresholdNegative extends ItemThresholdValidationResult {
  const ItemThresholdNegative();
}

final class ItemThresholdFractionalForCountableUnit extends ItemThresholdValidationResult {
  const ItemThresholdFractionalForCountableUnit();
}

/// Validates category selection for an item.
///
/// Rules:
/// - A NEW item requires an active category
/// - An EXISTING item may keep its unchanged category even if inactive
/// - Changing to a different category requires the new one to be active
///
/// [isNewItem]: true if creating a new item, false if editing existing.
/// [currentCategoryId]: The item's current category (null for new items).
/// [selectedCategoryId]: The category the user has selected.
/// [selectedCategoryIsActive]: Whether the selected category is active.
ItemCategoryValidationResult validateItemCategory({
  required bool isNewItem,
  required String? currentCategoryId,
  required String selectedCategoryId,
  required bool selectedCategoryIsActive,
}) {
  // Rule 1: New items need an active category
  if (isNewItem && !selectedCategoryIsActive) {
    return const ItemCategoryMustBeActive();
  }

  // Rule 2: Existing item keeping unchanged category (even if inactive)
  if (!isNewItem && currentCategoryId == selectedCategoryId) {
    return const ItemCategoryValid();
  }

  // Rule 3: Changing to a different category requires it to be active
  if (!isNewItem && currentCategoryId != selectedCategoryId && !selectedCategoryIsActive) {
    return const ItemCategoryMustBeActive();
  }

  return const ItemCategoryValid();
}

/// Validates an item name against business rules.
///
/// Rules (Module 3 §2.5):
/// - Name is required (1-100 characters after trim)
/// - Name must be unique within the business (case-insensitive)
///
/// [proposedName]: The name to validate (will be trimmed).
/// [existingActiveNames]: All currently active item names in this business.
/// [excludeId]: Optional item ID to exclude (for rename — don't compare against self).
ItemNameValidationResult validateItemName({
  required String proposedName,
  required List<String> existingActiveNames,
  String? excludeId,
}) {
  final trimmed = proposedName.trim();

  if (trimmed.isEmpty) return const ItemNameEmpty();
  if (trimmed.length > 100) return const ItemNameTooLong();

  // Case-insensitive uniqueness check.
  final lowerTrimmed = trimmed.toLowerCase();
  for (final existing in existingActiveNames) {
    if (existing.toLowerCase() == lowerTrimmed) {
      return ItemNameDuplicate(existing);
    }
  }

  return const ItemNameValid();
}

/// Validates an item reorder threshold against business rules.
///
/// Rules:
/// - Threshold must be zero or positive
/// - For countable units (piece, box, pack, bottle, dozen), threshold must be whole
/// - For measurable units and custom units, fractional thresholds are allowed
///
/// [threshold]: The reorder threshold quantity to validate.
/// [unit]: The item's unit of measure.
ItemThresholdValidationResult validateItemThreshold({
  required Quantity threshold,
  required String unit,
}) {
  // Rule 1: Must be zero or positive
  if (threshold.isNegative) {
    return const ItemThresholdNegative();
  }

  // Rule 2: Check if fractional quantity is allowed for this unit
  if (!quantityAllowedForUnit(threshold, unit)) {
    return const ItemThresholdFractionalForCountableUnit();
  }

  return const ItemThresholdValid();
}
