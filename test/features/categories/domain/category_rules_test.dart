import 'package:flutter_test/flutter_test.dart';

import 'package:accountant_app/features/categories/domain/category_rules.dart';

void main() {
  group('validateCategoryName', () {
    // ------------------------------------------------------------------
    // Empty / whitespace-only names
    // ------------------------------------------------------------------

    test('empty string returns CategoryNameEmpty', () {
      final result = validateCategoryName(
        proposedName: '',
        existingActiveNames: [],
      );
      expect(result, isA<CategoryNameEmpty>());
    });

    test('whitespace-only string returns CategoryNameEmpty', () {
      final result = validateCategoryName(
        proposedName: '   ',
        existingActiveNames: [],
      );
      expect(result, isA<CategoryNameEmpty>());
    });

    // ------------------------------------------------------------------
    // Length validation
    // ------------------------------------------------------------------

    test('name of exactly 60 chars is valid', () {
      final name = 'A' * 60;
      final result = validateCategoryName(
        proposedName: name,
        existingActiveNames: [],
      );
      expect(result, isA<CategoryNameValid>());
    });

    test('name of 61 chars returns CategoryNameTooLong', () {
      final name = 'A' * 61;
      final result = validateCategoryName(
        proposedName: name,
        existingActiveNames: [],
      );
      expect(result, isA<CategoryNameTooLong>());
    });

    test('trimmed name longer than 60 chars returns CategoryNameTooLong', () {
      // Leading spaces should not rescue an over-long name.
      final longPart = 'B' * 61;
      final result = validateCategoryName(
        proposedName: '   $longPart',
        existingActiveNames: [],
      );
      expect(result, isA<CategoryNameTooLong>());
    });

    // ------------------------------------------------------------------
    // Trimming
    // ------------------------------------------------------------------

    test('name with surrounding whitespace is trimmed before comparison', () {
      // "  Beverages  " should match existing "Beverages" as a duplicate.
      final result = validateCategoryName(
        proposedName: '  Beverages  ',
        existingActiveNames: ['Beverages'],
      );
      expect(result, isA<CategoryNameDuplicate>());
    });

    test('name with surrounding whitespace within 60 chars is valid when not a duplicate', () {
      final result = validateCategoryName(
        proposedName: '  NewCat  ',
        existingActiveNames: ['Beverages'],
      );
      expect(result, isA<CategoryNameValid>());
    });

    // ------------------------------------------------------------------
    // Duplicate detection (case-insensitive, active names only)
    // ------------------------------------------------------------------

    test('exact duplicate returns CategoryNameDuplicate', () {
      final result = validateCategoryName(
        proposedName: 'Beverages',
        existingActiveNames: ['Beverages'],
      );
      expect(result, isA<CategoryNameDuplicate>());
    });

    test('duplicate differing only in case returns CategoryNameDuplicate', () {
      final result = validateCategoryName(
        proposedName: 'beverages',
        existingActiveNames: ['Beverages'],
      );
      expect(result, isA<CategoryNameDuplicate>());
    });

    test('duplicate with mixed case in proposedName returns CategoryNameDuplicate', () {
      final result = validateCategoryName(
        proposedName: 'BEVERAGES',
        existingActiveNames: ['beverages'],
      );
      expect(result, isA<CategoryNameDuplicate>());
      final dup = result as CategoryNameDuplicate;
      expect(dup.existingName, 'beverages');
    });

    test('same name as a deactivated category is valid (not in existingActiveNames)', () {
      // Deactivated categories are NOT passed to existingActiveNames.
      // This test documents that the caller is responsible for filtering.
      final result = validateCategoryName(
        proposedName: 'OldCategory',
        existingActiveNames: [], // deactivated → not included
      );
      expect(result, isA<CategoryNameValid>());
    });

    test('name unique among existing active names is valid', () {
      final result = validateCategoryName(
        proposedName: 'Stationery',
        existingActiveNames: ['Beverages', 'Food', 'Cleaning'],
      );
      expect(result, isA<CategoryNameValid>());
    });

    // ------------------------------------------------------------------
    // Rename contract — caller excludes the renamed row from the list
    // ------------------------------------------------------------------

    test('renaming to same name when name is still in list returns CategoryNameDuplicate', () {
      // Documents the contract: if the caller forgets to exclude the renamed
      // row, the function correctly flags it as a duplicate.
      final result = validateCategoryName(
        proposedName: 'Beverages',
        existingActiveNames: ['Beverages', 'Food'], // renamed row NOT excluded
      );
      expect(result, isA<CategoryNameDuplicate>());
    });

    test('rename with same name succeeds when caller excludes row from list', () {
      // The repository calls _activeNamesForBusiness(excludeId: id) which
      // filters the renamed row out before calling validateCategoryName.
      // Simulate that correctly here.
      final result = validateCategoryName(
        proposedName: 'Beverages',
        existingActiveNames: ['Food'], // "Beverages" already excluded by caller
      );
      expect(result, isA<CategoryNameValid>());
    });
  });

  group('reactivation duplicate-name rule', () {
    test('reactivating with name matching an ACTIVE category fails', () {
      // Scenario: "Food" is inactive, "food" (different casing) is active
      final result = validateCategoryName(
        proposedName: 'Food',
        existingActiveNames: ['food', 'Beverages'], // "food" is active
      );
      expect(result, isA<CategoryNameDuplicate>());
      final dup = result as CategoryNameDuplicate;
      expect(dup.existingName, 'food');
    });

    test('reactivating with no active conflict succeeds', () {
      // Scenario: "Food" is inactive, no other active category with that name
      final result = validateCategoryName(
        proposedName: 'Food',
        existingActiveNames: ['Beverages', 'Cleaning'], // Food not active
      );
      expect(result, isA<CategoryNameValid>());
    });

    test('reactivating when another inactive category has same name is allowed', () {
      // Both "Food" categories are inactive; reactivating one doesn't
      // conflict because existingActiveNames only includes ACTIVE ones.
      final result = validateCategoryName(
        proposedName: 'Food',
        existingActiveNames: [], // No active categories with this name
      );
      expect(result, isA<CategoryNameValid>());
    });
  });
}
