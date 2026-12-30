import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/features/categories/data/category_repository.dart';
import 'package:accountant_app/features/categories/domain/category.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/items/domain/item.dart';
import 'package:accountant_app/features/items/presentation/widgets/item_form_dialog.dart';
import 'package:accountant_app/l10n/app_localizations.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Item Form Photo Permission', () {
    const ownerProfile = CurrentProfile(
      id: 'owner-1',
      businessId: 'biz-1',
      role: UserRole.owner,
      fullName: 'Test Owner',
    );

    const staffProfile = CurrentProfile(
      id: 'staff-1',
      businessId: 'biz-1',
      role: UserRole.staff,
      fullName: 'Test Staff',
    );

    const testCategory = Category(
      id: 'cat-1',
      businessId: 'biz-1',
      name: 'Test Category',
      isActive: true,
    );

    final testItem = Item(
      id: 'item-1',
      businessId: 'biz-1',
      categoryId: 'cat-1',
      name: 'Test Item',
      unitOfMeasure: 'piece',
      sellingPrice: const Money.fromSantim(10000),
      reorderThreshold: Quantity.fromMilli(10000),
      imagePath: null,
      isActive: true,
    );

    Widget buildTestApp(CurrentProfile profile, {String? itemId}) {
      return ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith((_) => Future.value(profile)),
          categoryRepositoryProvider.overrideWith((_) => _FakeCategoryRepository([testCategory])),
          itemRepositoryProvider.overrideWith((_) => _FakeItemRepository([testItem])),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () => showItemFormDialog(context, itemId: itemId),
                  child: const Text('Open Form'),
                );
              },
            ),
          ),
        ),
      );
    }

    testWidgets('Owner in edit mode sees photo section', (tester) async {
      await tester.pumpWidget(buildTestApp(ownerProfile, itemId: 'item-1'));
      await tester.pumpAndSettle();

      // Open form
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Photo section should be visible
      expect(find.text('Photo'), findsOneWidget);
    });

    testWidgets('Staff in edit mode does not see photo section', (tester) async {
      await tester.pumpWidget(buildTestApp(staffProfile, itemId: 'item-1'));
      await tester.pumpAndSettle();

      // Open form
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Photo section should NOT be visible
      expect(find.text('Photo'), findsNothing);
    });

    testWidgets('Owner in create mode does not see photo section', (tester) async {
      await tester.pumpWidget(buildTestApp(ownerProfile)); // No itemId
      await tester.pumpAndSettle();

      // Open form
      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Photo section should NOT be visible in create mode
      expect(find.text('Photo'), findsNothing);
    });
  });
}

// Minimal fake repositories for testing
class _FakeCategoryRepository implements CategoryRepository {
  _FakeCategoryRepository(this._categories);

  final List<Category> _categories;

  @override
  Stream<List<Category>> watchAllCategories(String businessId) {
    return Stream.value(_categories);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeItemRepository implements ItemRepository {
  _FakeItemRepository(this._items);

  final List<Item> _items;

  @override
  Future<Item?> getItemById(String id, String businessId) async {
    return _items.firstWhere((item) => item.id == id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
