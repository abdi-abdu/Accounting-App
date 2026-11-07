// Pure business rules for item categories (UC-04).
//
// No Flutter, no Drift, no Supabase imports — these rules run identically
// in tests, offline, and on the server (Rule 9 in structure.md).
library;

const int categoryNameMaxLength = 60;

/// Typed validation result — callers pattern-match on this, never catch
/// exceptions from the rules functions.
sealed class CategoryValidationResult {
  const CategoryValidationResult();
}

/// The name is valid.
final class CategoryNameValid extends CategoryValidationResult {
  const CategoryNameValid();
}

/// The name was empty or contained only whitespace after trimming.
final class CategoryNameEmpty extends CategoryValidationResult {
  const CategoryNameEmpty();
}

/// The trimmed name exceeds [categoryNameMaxLength] characters.
final class CategoryNameTooLong extends CategoryValidationResult {
  const CategoryNameTooLong(this.length);
  final int length;
}

/// A category with the same name (case-insensitive) already exists and is
/// active in this business. Deactivated categories do not block reuse.
final class CategoryNameDuplicate extends CategoryValidationResult {
  const CategoryNameDuplicate(this.existingName);
  /// The name as it already exists (may differ in casing).
  final String existingName;
}

/// Validates a proposed category name against the active categories of the
/// same business.
///
/// [proposedName] — raw input from the user; trimmed internally.
///
/// [existingActiveNames] — the names of the OTHER currently active categories
///   for the same business. The caller is responsible for exclusion:
///   - For **add**, pass all active category names.
///   - For **rename**, pass all active category names *except* the one being
///     renamed, so it is not considered a duplicate of itself.
///   Deactivated categories must not be included — they do not block reuse
///   of their name (UC-04 deactivate flow).
CategoryValidationResult validateCategoryName({
  required String proposedName,
  required List<String> existingActiveNames,
}) {
  final trimmed = proposedName.trim();

  if (trimmed.isEmpty) return const CategoryNameEmpty();

  if (trimmed.length > categoryNameMaxLength) {
    return CategoryNameTooLong(trimmed.length);
  }

  final lowerTrimmed = trimmed.toLowerCase();
  for (final existing in existingActiveNames) {
    if (existing.toLowerCase() == lowerTrimmed) {
      return CategoryNameDuplicate(existing);
    }
  }

  return const CategoryNameValid();
}
