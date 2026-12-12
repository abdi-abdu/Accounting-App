import 'package:flutter_test/flutter_test.dart';
import 'package:accountant_app/features/items/domain/units_of_measure.dart';
import 'package:flutter/material.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('Unit labels in all languages', () {
    test('all KnownUnits have labels in English', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      
      for (final unit in KnownUnits.all) {
        final label = _getUnitLabel(l10n, unit);
        expect(label, isNotEmpty, reason: 'Missing English label for unit: $unit');
      }
    });

    test('all KnownUnits have labels in Amharic', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('am'));
      
      for (final unit in KnownUnits.all) {
        final label = _getUnitLabel(l10n, unit);
        expect(label, isNotEmpty, reason: 'Missing Amharic label for unit: $unit');
      }
    });

    test('all KnownUnits have labels in Afaan Oromo', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('om'));
      
      for (final unit in KnownUnits.all) {
        final label = _getUnitLabel(l10n, unit);
        expect(label, isNotEmpty, reason: 'Missing Afaan Oromo label for unit: $unit');
      }
    });
  });
}

String _getUnitLabel(AppLocalizations l10n, String unit) {
  switch (unit) {
    case KnownUnits.piece:
      return l10n.itemUnitPiece;
    case KnownUnits.kg:
      return l10n.itemUnitKg;
    case KnownUnits.gram:
      return l10n.itemUnitGram;
    case KnownUnits.liter:
      return l10n.itemUnitLiter;
    case KnownUnits.ml:
      return l10n.itemUnitMl;
    case KnownUnits.meter:
      return l10n.itemUnitMeter;
    case KnownUnits.cm:
      return l10n.itemUnitCm;
    case KnownUnits.box:
      return l10n.itemUnitBox;
    case KnownUnits.pack:
      return l10n.itemUnitPack;
    case KnownUnits.bag:
      return l10n.itemUnitBag;
    case KnownUnits.bottle:
      return l10n.itemUnitBottle;
    case KnownUnits.dozen:
      return l10n.itemUnitDozen;
    default:
      return '';
  }
}
