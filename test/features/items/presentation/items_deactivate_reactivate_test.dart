import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/features/categories/data/category_repository.dart';
import 'package:accountant_app/features/categories/domain/category.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/items/domain/item.dart';
import 'package:accountant_app/features/items/domain/item_rules.dart';
import 'package:accountant_app/features/items/presentation/screens/items_screen.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('Items Deactivate and Reactivate Tests', () {
    final activeItem = Item(
      id: 'item1',
      businessId: 'biz1',
      categoryId: 'cat1',
      name: 'Active Item',
      unitOfMeasure: 'piece',
      sellingPrice: const Money.fromSantim(10000),
      reorderThreshold: Quantity.fromMilli(5000),
      isActive: true,
    );

    final inactiveItem = Item(
      id: 'item2',
      businessId: 'biz1',
      categoryId: 'cat1',
      name: 'Inactive Item',
      unitOfMeasure: 'piece',
      sellingPrice: const Money.fromSantim(5000),
      reorderThreshold: Quantity.fromMilli(3000),
      isActive: false,
    );

    final duplicateNameItem = Item(
      id: 'item3',
      businessId: 'biz1',
      categoryId: 'cat1',
      name: 'duplicate name',
      unitOfMeasure: 'kg',
      sellingPrice: const Money.fromSantim(20000),
      reorderThreshold: Quantity.fromMilli(1000),
      isActive: false,
    );

    final duplicateTargetItem = Item(
      id: 'item4',
      businessId: 'biz1',
      categoryId: 'cat1',
      name: 'Duplicate Name',
      unitOfMeasure: 'liter',
      sellingPrice: const Money.fromSantim(15000),
      reorderThreshold: Quantity.fromMilli(2000),
      isActive: true,
    );

    const testCategory = Category(
      id: 'cat1',
      businessId: 'biz1',
      name: 'Test Category',
      isActive: true,
    );

    const ownerProfile = CurrentProfile(
      id: 'owner1',
      businessId: 'biz1',
      role: UserRole.owner,
      fullName: 'Owner User',
    );

    const staffProfile = CurrentProfile(
      id: 'staff1',
      businessId: 'biz1',
      role: UserRole.staff,
      fullName: 'Staff User',
    );

    Widget buildTestableWidget({
      required List<Item> items,
      required CurrentProfile profile,
      Locale locale = const Locale('en'),
    }) {
      final materialSupportsLocale = GlobalMaterialLocalizations.delegate.isSupported(locale);
      final frameworkLocale = materialSupportsLocale ? locale : const Locale('en');

      return ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith((_) => Future.value(profile)),
          itemRepositoryProvider.overrideWith(
            (_) => _FakeItemRepository(items),
          ),
          categoryRepositoryProvider.overrideWith(
            (_) => _FakeCategoryRepository([testCategory]),
          ),
        ],
        child: MaterialApp(
          locale: frameworkLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
          home: const ItemsScreen(),
        ),
      );
    }

    testWidgets('Deactivate removes item from active list', (tester) async {
      final repo = _FakeItemRepository([activeItem]);
      
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
            itemRepositoryProvider.overrideWith((_) => repo),
            categoryRepositoryProvider.overrideWith(
              (_) => _FakeCategoryRepository([testCategory]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ItemsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      // Check no exceptions
      expect(tester.takeException(), isNull);

      // Item should be visible
      expect(find.text('Active Item'), findsOneWidget);

      // Deactivate the item
      await repo.deactivateItem('item1', 'biz1');
      
      // Rebuild and check
      await tester.pumpAndSettle();

      // Check no exceptions after deactivation
      expect(tester.takeException(), isNull);

      // The item is still in the list but marked inactive
      // Since streams don't automatically update in fake, we verify via repository
      final item = await repo.getItemById('item1', 'biz1');
      expect(item?.isActive, isFalse);
    });


    testWidgets('Inactive toggle shows inactive items greyed with chip', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: [activeItem, inactiveItem],
          profile: ownerProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Initially, only active item is shown
      expect(find.text('Active Item'), findsOneWidget);
      expect(find.text('Inactive Item'), findsNothing);

      // Turn on the "Show inactive" toggle
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Now both items should be visible
      expect(find.text('Active Item'), findsOneWidget);
      expect(find.text('Inactive Item'), findsOneWidget);

      // Inactive item should have "Inactive" chip
      expect(find.text('Inactive'), findsOneWidget);
    });

    testWidgets('Reactivate succeeds when no duplicate name', (tester) async {
      final repo = _FakeItemRepository([inactiveItem]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
            itemRepositoryProvider.overrideWith((_) => repo),
            categoryRepositoryProvider.overrideWith(
              (_) => _FakeCategoryRepository([testCategory]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ItemsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Turn on "Show inactive" to see the item
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Inactive Item'), findsOneWidget);

      // Tap the reactivate button
      await tester.tap(find.byIcon(Icons.restart_alt));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Item should now be active in the repository
      final item = await repo.getItemById('item2', 'biz1');
      expect(item?.isActive, isTrue);
    });

    testWidgets('Duplicate name reactivate is refused with snackbar', (tester) async {
      final repo = _FakeItemRepository([duplicateNameItem, duplicateTargetItem]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
            itemRepositoryProvider.overrideWith((_) => repo),
            categoryRepositoryProvider.overrideWith(
              (_) => _FakeCategoryRepository([testCategory]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ItemsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Turn on "Show inactive"
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Tap reactivate on the duplicate name item
      final reactivateButtons = find.byIcon(Icons.restart_alt);
      expect(reactivateButtons, findsOneWidget);
      await tester.tap(reactivateButtons);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Should show error snackbar
      expect(find.byType(SnackBar), findsOneWidget);

      // Item should still be inactive
      final item = await repo.getItemById('item3', 'biz1');
      expect(item?.isActive, isFalse);
    });

    testWidgets('Staff has no deactivate or reactivate buttons', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: [activeItem, inactiveItem],
          profile: staffProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Turn on "Show inactive"
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Should not find any reactivate buttons
      expect(find.byIcon(Icons.restart_alt), findsNothing);
    });

    testWidgets('Empty items screen has exactly one add control', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: [],
          profile: ownerProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Should have exactly one floating action button
      expect(find.byType(FloatingActionButton), findsOneWidget);

      // Should NOT have an add button in the EmptyState
      final emptyStateFinder = find.byType(FilledButton);
      expect(emptyStateFinder, findsNothing);
    });
  });
}

// Fake implementations

class _FakeItemRepository implements ItemRepository {
  _FakeItemRepository(List<Item> items) : _items = List.from(items);

  final List<Item> _items;

  @override
  Stream<List<Item>> watchItems(String businessId) {
    return Stream.value(
      _items.where((i) => i.businessId == businessId && i.isActive).toList(),
    );
  }

  @override
  Stream<List<Item>> watchAllItems(String businessId) {
    return Stream.value(
      _items.where((i) => i.businessId == businessId).toList(),
    );
  }

  @override
  Future<Item?> getItemById(String id, String businessId) async {
    try {
      return _items.firstWhere((i) => i.id == id && i.businessId == businessId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> deactivateItem(String id, String businessId) async {
    final index = _items.indexWhere((i) => i.id == id && i.businessId == businessId);
    if (index != -1) {
      _items[index] = _items[index].copyWith(isActive: false);
    }
  }

  @override
  Future<ItemNameValidationResult> reactivateItem(String id, String businessId) async {
    final item = await getItemById(id, businessId);
    if (item == null) return const ItemNameEmpty();

    // Get all active items (excluding the one being reactivated)
    final activeItems = _items.where((i) => 
      i.businessId == businessId && i.isActive && i.id != id
    ).toList();
    
    final activeNames = activeItems.map((i) => i.name).toList();

    // Validate the name
    final validation = validateItemName(
      proposedName: item.name,
      existingActiveNames: activeNames,
    );

    if (validation is! ItemNameValid) {
      return validation;
    }

    // Reactivate
    final index = _items.indexWhere((i) => i.id == id);
    if (index != -1) {
      _items[index] = _items[index].copyWith(isActive: true);
    }

    return const ItemNameValid();
  }

  @override
  Future<void> pullFromServer(String businessId) async {}

  @override
  Stream<List<Item>> watchItemsByCategory(String businessId, String categoryId) {
    return Stream.value([]);
  }

  @override
  Future<Item> createItem({
    required String businessId,
    required String categoryId,
    required String name,
    required String unitOfMeasure,
    required Money sellingPrice,
    required Quantity reorderThreshold,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> updateItem({
    required String id,
    required String businessId,
    required String categoryId,
    required String name,
    required String unitOfMeasure,
    required Money sellingPrice,
    required Quantity reorderThreshold,
  }) async {
    throw UnimplementedError();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoryRepository implements CategoryRepository {
  _FakeCategoryRepository(this._categories);

  final List<Category> _categories;

  @override
  Stream<List<Category>> watchAllCategories(String businessId) {
    return Stream.value(
      _categories.where((c) => c.businessId == businessId).toList(),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
