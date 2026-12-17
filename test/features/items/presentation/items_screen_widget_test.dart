import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:accountant_app/core/auth/session_state.dart';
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

    testWidgets('Empty state shows Add action for Owner', (tester) async {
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
      expect(find.widgetWithText(FilledButton, 'Add item'), findsOneWidget);
    });

    testWidgets('Empty state does not show Add action for Staff', (tester) async {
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
      expect(find.widgetWithText(FilledButton, 'Add item'), findsNothing);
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
  });
}

class _FakeItemRepository implements ItemRepository {
  _FakeItemRepository(this.items);

  final List<Item> items;

  @override
  Stream<List<Item>> watchItems(String businessId) => Stream.value(items);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeItemRepositoryWithError implements ItemRepository {
  @override
  Stream<List<Item>> watchItems(String businessId) => Stream.error(Exception('Test error'));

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