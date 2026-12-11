import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/items/domain/item_rules.dart';

/// Tests for item form category dropdown rules (C.1):
/// - Inactive to active category: allowed
/// - Unchanged inactive category: allowed
/// - NEW item with inactive category: rejected
void main() {
  group('Item category validation', () {
    group('new items', () {
      test('new item with active category is valid', () {
        final result = validateItemCategory(
          isNewItem: true,
          currentCategoryId: null,
          selectedCategoryId: 'active-cat-id',
          selectedCategoryIsActive: true,
        );
        expect(result, isA<ItemCategoryValid>());
      });

      test('new item with inactive category is rejected', () {
        final result = validateItemCategory(
          isNewItem: true,
          currentCategoryId: null,
          selectedCategoryId: 'inactive-cat-id',
          selectedCategoryIsActive: false,
        );
        expect(result, isA<ItemCategoryMustBeActive>());
      });
    });

    group('existing items', () {
      test('keeping unchanged inactive category is allowed', () {
        final result = validateItemCategory(
          isNewItem: false,
          currentCategoryId: 'inactive-cat-id',
          selectedCategoryId: 'inactive-cat-id', // Same as current
          selectedCategoryIsActive: false,
        );
        expect(result, isA<ItemCategoryValid>());
      });

      test('keeping unchanged active category is allowed', () {
        final result = validateItemCategory(
          isNewItem: false,
          currentCategoryId: 'active-cat-id',
          selectedCategoryId: 'active-cat-id', // Same as current
          selectedCategoryIsActive: true,
        );
        expect(result, isA<ItemCategoryValid>());
      });

      test('changing from inactive to active category is allowed', () {
        final result = validateItemCategory(
          isNewItem: false,
          currentCategoryId: 'inactive-cat-id',
          selectedCategoryId: 'active-cat-id', // Different + active
          selectedCategoryIsActive: true,
        );
        expect(result, isA<ItemCategoryValid>());
      });

      test('changing from active to another active category is allowed', () {
        final result = validateItemCategory(
          isNewItem: false,
          currentCategoryId: 'old-active-cat-id',
          selectedCategoryId: 'new-active-cat-id', // Different + active
          selectedCategoryIsActive: true,
        );
        expect(result, isA<ItemCategoryValid>());
      });

      test('changing to inactive category is rejected', () {
        final result = validateItemCategory(
          isNewItem: false,
          currentCategoryId: 'active-cat-id',
          selectedCategoryId: 'inactive-cat-id', // Different + inactive
          selectedCategoryIsActive: false,
        );
        expect(result, isA<ItemCategoryMustBeActive>());
      });

      test('changing from one inactive to another inactive is rejected', () {
        final result = validateItemCategory(
          isNewItem: false,
          currentCategoryId: 'old-inactive-cat-id',
          selectedCategoryId: 'new-inactive-cat-id', // Different + inactive
          selectedCategoryIsActive: false,
        );
        expect(result, isA<ItemCategoryMustBeActive>());
      });
    });
  });
}
