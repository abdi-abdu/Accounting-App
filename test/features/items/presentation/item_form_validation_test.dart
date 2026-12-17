import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/items/presentation/providers/item_form_state.dart';

/// Unit tests for item form validation logic.
///
/// Tests regressions:
/// (B) Price of 0 should be rejected (was accepted before fix)
void main() {
  String mockL10n(String key) {
    final map = {
      'itemErrorNameEmpty': 'Name cannot be empty.',
      'itemErrorCategoryNotSelected': 'Please select a category.',
      'itemErrorUnitEmpty': 'Unit of measure cannot be empty.',
      'itemErrorPriceInvalid': 'Please enter a valid price.',
      'itemErrorPriceZero': 'Price must be greater than zero.',
      'itemErrorPriceNegative': 'Price cannot be negative.',
      'itemErrorThresholdInvalid': 'Please enter a valid threshold.',
      'itemErrorThresholdNegative': 'Threshold cannot be negative.',
      'itemErrorThresholdFractional':
          'This unit does not allow fractional quantities. Please enter a whole number.',
    };
    return map[key] ?? key;
  }

  group('Item form validation - Price (regression B)', () {
    test('price of zero is rejected', () {
      const state = ItemFormState(
        name: 'Test Item',
        categoryId: 'cat-1',
        unitOfMeasure: 'piece',
        sellingPriceText: '0',
        reorderThresholdText: '10',
      );

      final result = ItemFormValidator.validate(
        state,
        mockL10n,
        selectedCategoryIsActive: true,
      );

      expect(result, isA<ItemFormInvalid>());
      final invalid = result as ItemFormInvalid;
      expect(invalid.errors.priceError, 'Price must be greater than zero.');
    });

    test('empty price is rejected', () {
      const state = ItemFormState(
        name: 'Test Item',
        categoryId: 'cat-1',
        unitOfMeasure: 'piece',
        sellingPriceText: '',
        reorderThresholdText: '10',
      );

      final result = ItemFormValidator.validate(
        state,
        mockL10n,
        selectedCategoryIsActive: true,
      );

      expect(result, isA<ItemFormInvalid>());
      final invalid = result as ItemFormInvalid;
      expect(invalid.errors.priceError, 'Please enter a valid price.');
    });

    test('price with 3 decimals (12.345) is rejected', () {
      const state = ItemFormState(
        name: 'Test Item',
        categoryId: 'cat-1',
        unitOfMeasure: 'piece',
        sellingPriceText: '12.345',
        reorderThresholdText: '10',
      );

      final result = ItemFormValidator.validate(
        state,
        mockL10n,
        selectedCategoryIsActive: true,
      );

      expect(result, isA<ItemFormInvalid>());
      final invalid = result as ItemFormInvalid;
      expect(invalid.errors.priceError, 'Please enter a valid price.');
    });

    test('price with comma (1,5) is rejected', () {
      const state = ItemFormState(
        name: 'Test Item',
        categoryId: 'cat-1',
        unitOfMeasure: 'piece',
        sellingPriceText: '1,5',
        reorderThresholdText: '10',
      );

      final result = ItemFormValidator.validate(
        state,
        mockL10n,
        selectedCategoryIsActive: true,
      );

      expect(result, isA<ItemFormInvalid>());
      final invalid = result as ItemFormInvalid;
      expect(invalid.errors.priceError, 'Please enter a valid price.');
    });

    test('valid price (12.5) is accepted', () {
      const state = ItemFormState(
        name: 'Test Item',
        categoryId: 'cat-1',
        unitOfMeasure: 'piece',
        sellingPriceText: '12.5',
        reorderThresholdText: '10',
      );

      final result = ItemFormValidator.validate(
        state,
        mockL10n,
        selectedCategoryIsActive: true,
      );

      expect(result, isA<ItemFormValid>());
      final valid = result as ItemFormValid;
      expect(valid.sellingPrice.santim, 1250); // 12.50 Birr
    });

    test('fractional threshold on "piece" unit is rejected', () {
      const state = ItemFormState(
        name: 'Test Item',
        categoryId: 'cat-1',
        unitOfMeasure: 'piece',
        sellingPriceText: '10',
        reorderThresholdText: '2.5',
      );

      final result = ItemFormValidator.validate(
        state,
        mockL10n,
        selectedCategoryIsActive: true,
      );

      expect(result, isA<ItemFormInvalid>());
      final invalid = result as ItemFormInvalid;
      expect(
        invalid.errors.thresholdError,
        'This unit does not allow fractional quantities. Please enter a whole number.',
      );
    });
  });
}
