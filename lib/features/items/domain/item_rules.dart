/// Validation rules for item names (UC-05, Module 3 §2.5).
///
/// No Flutter or Drift imports — pure Dart business logic only.
library;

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
