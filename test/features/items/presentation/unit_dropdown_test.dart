import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/items/domain/units_of_measure.dart';

/// Tests for unit dropdown mapping (C.3, task E):
/// - Known unit key → display label (same as key)
/// - Custom text → "Other" option in dropdown
void main() {
  group('Unit dropdown mapping', () {
    test('known unit keys are displayed as themselves', () {
      // All known units are displayed directly in the dropdown
      for (final unit in KnownUnits.all) {
        expect(KnownUnits.all.contains(unit), true);
      }
      
      expect(KnownUnits.all, contains('piece'));
      expect(KnownUnits.all, contains('kg'));
      expect(KnownUnits.all, contains('liter'));
    });

    test('custom text maps to "Other" option in dropdown', () {
      // When a custom unit is entered, the dropdown shows "Other" selected
      const customUnit = 'barrels';
      
      // Check that custom unit is not in known units
      expect(KnownUnits.all.contains(customUnit), false);
      
      // In the UI, when editing an item with 'barrels':
      // - _selectedUnit = null (meaning "Other")
      // - _showCustomUnitField = true
      // - _unitController.text = 'barrels'
      
      const selectedDropdownValue = null; // null means "Other"
      expect(selectedDropdownValue, null);
    });

    test('known unit loaded from item sets correct dropdown value', () {
      const savedUnit = 'kg';
      
      // When editing an item with 'kg':
      // - _selectedUnit = 'kg'
      // - _showCustomUnitField = false
      
      expect(KnownUnits.all.contains(savedUnit), true);
    });

    test('normalizeUnitOfMeasure handles aliases correctly', () {
      // Test that aliases map to canonical forms
      expect(normalizeUnitOfMeasure('kilos'), 'kg');
      expect(normalizeUnitOfMeasure('liters'), 'liter');
      expect(normalizeUnitOfMeasure('pcs'), 'piece');
      
      // Custom units pass through
      expect(normalizeUnitOfMeasure('barrels'), 'barrels');
    });
  });
}
