import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/core/localization/app_l10n_provider.dart';
import 'package:accountant_app/features/categories/data/category_repository.dart';
import 'package:accountant_app/features/categories/domain/category.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/items/domain/item.dart';
import 'package:accountant_app/features/items/presentation/screens/items_screen.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('ItemsScreen Widget Tests', () {
    final testItem1 = Item(
      id: 'item1',
      businessId: 'biz1',
      categoryId: 'cat1',
      name: 'Very Long Item Name That Should Break At Spaces And Not Overflow',
      unitOfMeasure: 'piece',
      sellingPrice: const Money.fromSantim(10050),
      reorderThreshold: Quantity.fromMilli(10000),
      isActive: true,
    );

    const testCategory1 = Category(
      id: 'cat1',
      businessId: 'biz1',
      name: 'Very Long Category Name',
      isActive: true,
    );

    const ownerProfile = CurrentProfile(
      id: 'user1',
      businessId: 'biz1',
      role: UserRole.owner,
      fullName: 'Owner User',
    );

    const staffProfile = CurrentProfile(
      id: 'user2',
      businessId: 'biz1',
      role: UserRole.staff,
      fullName: 'Staff User',
    );

    Widget buildTestableWidget({
      required List<Item> items,
      required List<Category> categories,
      required CurrentProfile profile,
      Locale locale = const Locale('en'),
      double textScaleFactor = 1.0,
    }) {
      // Like app.dart, fall back to English for framework chrome when locale isn't
      // supported by MaterialLocalizations (e.g. Afaan Oromo).
      final materialSupportsLocale = GlobalMaterialLocalizations.delegate.isSupported(locale);
      final frameworkLocale = materialSupportsLocale ? locale : const Locale('en');

      return ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith((_) => Future.value(profile)),
          itemRepositoryProvider.overrideWith((_) => _FakeItemRepository(items)),
          categoryRepositoryProvider.overrideWith((_) => _FakeCategoryRepository(categories)),
        ],
        child: MediaQuery(
          data: MediaQueryData(
            textScaler: TextScaler.linear(textScaleFactor),
          ),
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
        ),
      );
    }

    testWidgets('Items render at width 320 in English without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          items: [testItem1],
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('en'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      // Check for exceptions
      final exceptions = <Object>[];
      while (true) {
        final exception = tester.takeException();
        if (exception == null) break;
        exceptions.add(exception);
      }
      
      if (exceptions.isNotEmpty) {
        fail('Found ${exceptions.length} exceptions:\n${exceptions.map((e) => e.toString()).join('\n---\n')}');
      }
      
      expect(find.text(testItem1.name), findsOneWidget);
    });

    testWidgets('Items render at width 360 in Amharic without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          items: [testItem1],
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('am'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      // Check for exceptions
      final exceptions = <Object>[];
      while (true) {
        final exception = tester.takeException();
        if (exception == null) break;
        exceptions.add(exception);
      }
      
      if (exceptions.isNotEmpty) {
        fail('Found ${exceptions.length} exceptions:\n${exceptions.map((e) => e.toString()).join('\n---\n')}');
      }
      
      expect(find.text(testItem1.name), findsOneWidget);
    });

    testWidgets('Items render at width 360 in Afaan Oromo without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          items: [testItem1],
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('om'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      // Check for exceptions
      final exceptions = <Object>[];
      while (true) {
        final exception = tester.takeException();
        if (exception == null) break;
        exceptions.add(exception);
      }
      
      if (exceptions.isNotEmpty) {
        fail('Found ${exceptions.length} exceptions:\n${exceptions.map((e) => e.toString()).join('\n---\n')}');
      }
      
      expect(find.text(testItem1.name), findsOneWidget);
    });

    testWidgets('Items render at width 1000 in English without overflow', (tester) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          items: [testItem1],
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('en'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      // Check for exceptions
      final exceptions = <Object>[];
      while (true) {
        final exception = tester.takeException();
        if (exception == null) break;
        exceptions.add(exception);
      }
      
      if (exceptions.isNotEmpty) {
        fail('Found ${exceptions.length} exceptions:\n${exceptions.map((e) => e.toString()).join('\n---\n')}');
      }
      
      expect(find.text(testItem1.name), findsOneWidget);
    });

    testWidgets('Owner sees add FAB', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: [testItem1],
          categories: [testCategory1],
          profile: ownerProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('Staff does not see add FAB', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: [testItem1],
          categories: [testCategory1],
          profile: staffProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('Empty state shows FAB for Owner but no button in empty state', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: const [],
          categories: const [],
          profile: ownerProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
      // Empty state should NOT have an add button (only the FAB)
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('Empty state does not show Add FAB for Staff', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: const [],
          categories: const [],
          profile: staffProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
      // Staff should not see the FAB
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('Loading state renders', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          items: [testItem1],
          categories: [testCategory1],
          profile: ownerProfile,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Error state renders with Retry button', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
            itemRepositoryProvider.overrideWith((_) => _FakeItemRepositoryWithError()),
            categoryRepositoryProvider.overrideWith((_) => const _FakeCategoryRepository([])),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en')],
            home: ItemsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Retry'), findsOneWidget);
    });

    // Bug reproduction tests for items disappearing due to category state
    group('Items must never disappear due to category state', () {
      final itemActiveCategory = Item(
        id: 'item-active',
        businessId: 'biz1',
        categoryId: 'cat-active',
        name: 'Item with Active Category',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(5000),
        reorderThreshold: Quantity.fromMilli(5000),
        isActive: true,
      );

      final itemInactiveCategory = Item(
        id: 'item-inactive',
        businessId: 'biz1',
        categoryId: 'cat-inactive',
        name: 'Item with Inactive Category',
        unitOfMeasure: 'kg',
        sellingPrice: const Money.fromSantim(3000),
        reorderThreshold: Quantity.fromMilli(2000),
        isActive: true,
      );

      final itemMissingCategory = Item(
        id: 'item-missing',
        businessId: 'biz1',
        categoryId: 'cat-missing',
        name: 'Item with Missing Category',
        unitOfMeasure: 'liter',
        sellingPrice: const Money.fromSantim(7000),
        reorderThreshold: Quantity.fromMilli(3000),
        isActive: true,
      );

      const categoryActive = Category(
        id: 'cat-active',
        businessId: 'biz1',
        name: 'Active Category',
        isActive: true,
      );

      const categoryInactive = Category(
        id: 'cat-inactive',
        businessId: 'biz1',
        name: 'Inactive Category',
        isActive: false,
      );

      testWidgets('(a) Item with active category is listed', (tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            items: [itemActiveCategory],
            categories: [categoryActive],
            profile: ownerProfile,
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump(); // Extra pump for category stream

        expect(find.text('Item with Active Category'), findsOneWidget);
        expect(find.text('Active Category, piece'), findsOneWidget);
      });

      testWidgets('(b) Item with inactive category is listed', (tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            items: [itemInactiveCategory],
            categories: [categoryInactive],
            profile: ownerProfile,
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump(); // Extra pump for category stream

        expect(find.text('Item with Inactive Category'), findsOneWidget);
        expect(find.text('Inactive Category, kg'), findsOneWidget);
      });

      testWidgets('(c) Item with missing category is listed with fallback label', (tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            items: [itemMissingCategory],
            categories: [], // Category not in list
            profile: ownerProfile,
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Item with Missing Category'), findsOneWidget);
        // Should show "No category" fallback, not empty string
        expect(find.text('No category, liter'), findsOneWidget);
      });

      testWidgets('(d) Items are listed even when categories list is empty', (tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            items: [itemActiveCategory, itemInactiveCategory, itemMissingCategory],
            categories: [], // Empty categories
            profile: ownerProfile,
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Item with Active Category'), findsOneWidget);
        expect(find.text('Item with Inactive Category'), findsOneWidget);
        expect(find.text('Item with Missing Category'), findsOneWidget);
      });

      testWidgets('(e) Items are listed while categories are still loading', (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
              itemRepositoryProvider.overrideWith((_) => _FakeItemRepository([itemActiveCategory])),
              // Categories stream emits empty list immediately but conceptually "loading"
              categoryRepositoryProvider.overrideWith((_) => const _FakeCategoryRepository([])),
            ],
            child: const MaterialApp(
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: [Locale('en')],
              home: ItemsScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // Should show items even when categories list is empty (loading scenario)
        expect(find.text('Item with Active Category'), findsOneWidget);
      });

      testWidgets('(f) Shows loading view only while profile is loading', (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentProfileProvider.overrideWith((_) => Future.delayed(
                const Duration(milliseconds: 100),
                () => ownerProfile,
              )),
              itemRepositoryProvider.overrideWith((_) => _FakeItemRepository([itemActiveCategory])),
              categoryRepositoryProvider.overrideWith((_) => const _FakeCategoryRepository([categoryActive])),
            ],
            child: const MaterialApp(
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: [Locale('en')],
              home: ItemsScreen(),
            ),
          ),
        );
        await tester.pump();

        // Should show loading while profile loads
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();

        // After profile loads, should show items
        expect(find.text('Item with Active Category'), findsOneWidget);
      });
    });

    // Section headings tests for show inactive toggle
    group('Section headings when show inactive is ON', () {
      final activeItem1 = Item(
        id: 'active1',
        businessId: 'biz1',
        categoryId: 'cat1',
        name: 'Active Item 1',
        unitOfMeasure: 'piece',
        sellingPrice: const Money.fromSantim(5000),
        reorderThreshold: Quantity.fromMilli(5000),
        isActive: true,
      );

      final activeItem2 = Item(
        id: 'active2',
        businessId: 'biz1',
        categoryId: 'cat1',
        name: 'Active Item 2',
        unitOfMeasure: 'kg',
        sellingPrice: const Money.fromSantim(3000),
        reorderThreshold: Quantity.fromMilli(2000),
        isActive: true,
      );

      final inactiveItem1 = Item(
        id: 'inactive1',
        businessId: 'biz1',
        categoryId: 'cat1',
        name: 'Inactive Item 1',
        unitOfMeasure: 'liter',
        sellingPrice: const Money.fromSantim(7000),
        reorderThreshold: Quantity.fromMilli(3000),
        isActive: false,
      );

      const categoryActive = Category(
        id: 'cat1',
        businessId: 'biz1',
        name: 'Test Category',
        isActive: true,
      );

      testWidgets('Toggle OFF shows no headings and hides inactive rows', (tester) async {
        final repo = _FakeItemRepositoryWithToggle([activeItem1, activeItem2, inactiveItem1]);
        
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
              itemRepositoryProvider.overrideWith((_) => repo),
              categoryRepositoryProvider.overrideWith((_) => const _FakeCategoryRepository([categoryActive])),
            ],
            child: const MaterialApp(
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: [Locale('en')],
              home: ItemsScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // Check no exceptions
        expect(tester.takeException(), isNull);

        // Should not show section headings
        expect(find.text('Active items (2)'), findsNothing);
        expect(find.text('Inactive items (1)'), findsNothing);
        
        // Should show active items
        expect(find.text('Active Item 1'), findsOneWidget);
        expect(find.text('Active Item 2'), findsOneWidget);
        
        // Should NOT show inactive items
        expect(find.text('Inactive Item 1'), findsNothing);
      });

      testWidgets('Toggle ON shows headings with correct counts and inactive rows in section', (tester) async {
        tester.view.physicalSize = const Size(400, 600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final repo = _FakeItemRepositoryWithToggle([activeItem1, activeItem2, inactiveItem1]);
        
        late GoRouter router;
        router = GoRouter(
          initialLocation: '/items',
          routes: [
            GoRoute(
              path: '/items',
              builder: (context, state) => const ItemsScreen(),
            ),
            GoRoute(
              path: '/home',
              builder: (context, state) => const Scaffold(body: Text('Home')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentProfileProvider.overrideWith((_) => Future.value(staffProfile)),
              itemRepositoryProvider.overrideWith((_) => repo),
              categoryRepositoryProvider.overrideWith((_) => const _FakeCategoryRepository([categoryActive])),
              appL10nProvider.overrideWithValue(
                lookupAppLocalizations(const Locale('en')),
              ),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('en')],
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // Check no exceptions
        expect(tester.takeException(), isNull);

        // Find the toggle control (could be Switch or IconButton depending on width)
        final switchFinder = find.byType(Switch);
        final iconButtonFinder = find.byIcon(Icons.visibility);
        
        // Turn ON the toggle - use whichever control is present
        if (switchFinder.evaluate().isNotEmpty) {
          await tester.tap(switchFinder);
        } else {
          expect(iconButtonFinder, findsOneWidget);
          await tester.tap(iconButtonFinder);
        }
        await tester.pump();
        await tester.pump();
        await tester.pump(); // Extra pumps for full state update

        // Check no exceptions after toggle
        final exception = tester.takeException();
        if (exception != null) {
          fail('Unexpected exception after toggle: $exception');
        }

        // Should show section headings with counts
        expect(find.text('Active items (2)'), findsOneWidget);
        expect(find.text('Inactive items (1)'), findsOneWidget);
        
        // Both active and inactive items should be visible
        expect(find.text('Active Item 1'), findsOneWidget);
        expect(find.text('Active Item 2'), findsOneWidget);
        expect(find.text('Inactive Item 1'), findsOneWidget);

        // Check that inactive items appear AFTER the inactive heading
        final activeHeadingFinder = find.text('Active items (2)');
        final inactiveHeadingFinder = find.text('Inactive items (1)');
        final inactiveItemFinder = find.text('Inactive Item 1');
        
        expect(tester.getCenter(activeHeadingFinder).dy < tester.getCenter(inactiveHeadingFinder).dy, isTrue);
        expect(tester.getCenter(inactiveHeadingFinder).dy < tester.getCenter(inactiveItemFinder).dy, isTrue);
      });

      testWidgets('Toggle ON with no inactive items shows "No inactive items" note', (tester) async {
        tester.view.physicalSize = const Size(360, 600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final repo = _FakeItemRepositoryWithToggle([activeItem1, activeItem2]);
        
        late GoRouter router;
        router = GoRouter(
          initialLocation: '/items',
          routes: [
            GoRoute(
              path: '/items',
              builder: (context, state) => const ItemsScreen(),
            ),
            GoRoute(
              path: '/home',
              builder: (context, state) => const Scaffold(body: Text('Home')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
              itemRepositoryProvider.overrideWith((_) => repo),
              categoryRepositoryProvider.overrideWith((_) => const _FakeCategoryRepository([categoryActive])),
              appL10nProvider.overrideWithValue(
                lookupAppLocalizations(const Locale('en')),
              ),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('en')],
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // Check no exceptions
        expect(tester.takeException(), isNull);

        // Find the visibility toggle icon button (not the back button)
        final toggleButton = find.byIcon(Icons.visibility);
        expect(toggleButton, findsOneWidget);

        // Turn ON the toggle
        await tester.tap(toggleButton);
        await tester.pump();
        await tester.pump(); // Extra pump for state update

        // Check no exceptions after toggle
        expect(tester.takeException(), isNull);

        // Should show section headings
        expect(find.text('Active items (2)'), findsOneWidget);
        expect(find.text('Inactive items (0)'), findsOneWidget);
        
        // Should show "No inactive items" note
        expect(find.text('No inactive items'), findsOneWidget);
        
        // Should show active items
        expect(find.text('Active Item 1'), findsOneWidget);
        expect(find.text('Active Item 2'), findsOneWidget);
      });
    });

    // Back button tests
    group('Items AppBar back button', () {
      testWidgets('Shows back button in AppBar', (tester) async {
        await tester.pumpWidget(
          buildTestableWidget(
            items: [testItem1],
            categories: [testCategory1],
            profile: ownerProfile,
          ),
        );
        await tester.pump();
        await tester.pump();

        // Check no exceptions
        expect(tester.takeException(), isNull);

        // Should show back button (IconButton with arrow_back icon)
        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      });
    });
  });
}

class _FakeItemRepositoryWithToggle implements ItemRepository {
  _FakeItemRepositoryWithToggle(this.allItems);

  final List<Item> allItems;

  @override
  Stream<List<Item>> watchItems(String businessId) =>
      Stream.value(allItems.where((item) => item.isActive).toList());

  @override
  Stream<List<Item>> watchAllItems(String businessId) =>
      Stream.value(allItems);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeItemRepository implements ItemRepository {
  _FakeItemRepository(this.items);

  final List<Item> items;

  @override
  Stream<List<Item>> watchItems(String businessId) => Stream.value(items);

  @override
  Stream<List<Item>> watchAllItems(String businessId) => Stream.value(items);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeItemRepositoryWithError implements ItemRepository {
  @override
  Stream<List<Item>> watchItems(String businessId) => Stream.error(Exception('Test error'));

  @override
  Stream<List<Item>> watchAllItems(String businessId) => Stream.error(Exception('Test error'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoryRepository implements CategoryRepository {
  const _FakeCategoryRepository(this.categories);

  final List<Category> categories;

  @override
  Stream<List<Category>> watchAllCategories(String businessId) => Stream.value(categories);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}