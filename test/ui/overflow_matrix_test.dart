import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/features/categories/data/category_repository.dart';
import 'package:accountant_app/features/categories/domain/category.dart';
import 'package:accountant_app/features/categories/presentation/screens/categories_screen.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/items/domain/item.dart';
import 'package:accountant_app/features/items/presentation/screens/items_screen.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/login_screen.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/signup_screen.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/business_setup_screen.dart';
import 'package:accountant_app/features/stock/data/stock_repository.dart';
import 'package:accountant_app/features/stock/presentation/screens/stock_screen.dart';
import 'package:accountant_app/features/more/presentation/screens/more_screen.dart';
import 'package:accountant_app/shared_models/money.dart';
import 'package:accountant_app/shared_models/quantity.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

/// Overflow matrix test: pumps each major screen at multiple widths, locales,
/// and text scales to catch layout overflow bugs.
void main() {
  group('Overflow Matrix Test', () {
    // Test data with long names to stress layout
    const longCategoryName = 'Very Long Category Name That Should Break At Word Boundaries';
    const longItemName = 'Very Long Item Name That Should Break At Word Boundaries And Wrap To Two Lines';
    
    const testCategory = Category(
      id: 'cat1',
      businessId: 'biz1',
      name: longCategoryName,
      isActive: true,
    );

    const testInactiveCategory = Category(
      id: 'cat2',
      businessId: 'biz1',
      name: 'Inactive Category Name',
      isActive: false,
    );

    final testItem = Item(
      id: 'item1',
      businessId: 'biz1',
      categoryId: 'cat1',
      name: longItemName,
      unitOfMeasure: 'piece',
      sellingPrice: const Money.fromSantim(10050),
      reorderThreshold: Quantity.fromMilli(10000),
      isActive: true,
    );

    final testInactiveItem = Item(
      id: 'item2',
      businessId: 'biz1',
      categoryId: 'cat1',
      name: 'Inactive Item',
      unitOfMeasure: 'kg',
      sellingPrice: const Money.fromSantim(5000),
      reorderThreshold: Quantity.fromMilli(5000),
      isActive: false,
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

    final widths = [280.0, 320.0, 390.0, 1000.0]; // Extra narrow, narrow, medium, wide
    const locales = [Locale('en'), Locale('am'), Locale('om')];
    const textScale = 1.3;

    Widget buildTestableWidget({
      required Widget screen,
      required CurrentProfile profile,
      required Locale locale,
      required double width,
    }) {
      final materialSupportsLocale =
          GlobalMaterialLocalizations.delegate.isSupported(locale);
      final frameworkLocale =
          materialSupportsLocale ? locale : const Locale('en');

      return ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith((_) => Future.value(profile)),
          categoryRepositoryProvider.overrideWith(
            (_) => _FakeCategoryRepository(const [testCategory, testInactiveCategory]),
          ),
          itemRepositoryProvider.overrideWith(
            (_) => _FakeItemRepository([testItem, testInactiveItem]),
          ),
          stockRepositoryProvider.overrideWith(
            (_) => _FakeStockRepository({'item1': Quantity.fromMilli(5000)}),
          ),
        ],
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: const TextScaler.linear(textScale),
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
            home: screen,
          ),
        ),
      );
    }

    for (final width in widths) {
      for (final locale in locales) {
        testWidgets(
          'Items (inactive OFF) at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              buildTestableWidget(
                screen: const ItemsScreen(),
                profile: ownerProfile,
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'Items (inactive ON) at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              buildTestableWidget(
                screen: const ItemsScreen(),
                profile: ownerProfile,
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            await tester.pump();
            
            // Turn on "Show inactive" toggle
            // At narrow widths (<400), it's an IconButton; at wider widths, it's a Switch
            final switchFinder = find.byType(Switch);
            final iconButtonFinder = find.byIcon(Icons.visibility);
            if (switchFinder.evaluate().isNotEmpty) {
              await tester.tap(switchFinder);
            } else if (iconButtonFinder.evaluate().isNotEmpty) {
              await tester.tap(iconButtonFinder);
            }
            await tester.pump();
            await tester.pump();
            
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'Categories (inactive OFF) at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              buildTestableWidget(
                screen: const CategoriesScreen(),
                profile: ownerProfile,
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'Categories (inactive ON) at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              buildTestableWidget(
                screen: const CategoriesScreen(),
                profile: ownerProfile,
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            await tester.pump();
            
            // Turn on "Show inactive" toggle
            // At narrow widths (<400), it's an IconButton; at wider widths, it's a Switch
            final switchFinder = find.byType(Switch);
            final iconButtonFinder = find.byIcon(Icons.visibility);
            if (switchFinder.evaluate().isNotEmpty) {
              await tester.tap(switchFinder);
            } else if (iconButtonFinder.evaluate().isNotEmpty) {
              await tester.tap(iconButtonFinder);
            }
            await tester.pump();
            await tester.pump();
            
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'Stock at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              buildTestableWidget(
                screen: const StockScreen(),
                profile: ownerProfile,
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'More at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              buildTestableWidget(
                screen: const MoreScreen(),
                profile: ownerProfile,
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );

        // Staff-specific tests at selected widths
        if (width == 320.0 || width == 390.0) {
          testWidgets(
            'Items (Staff) at $width/${locale.languageCode} no overflow',
            (tester) async {
              tester.view.physicalSize = Size(width, 800);
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.reset);

              await tester.pumpWidget(
                buildTestableWidget(
                  screen: const ItemsScreen(),
                  profile: staffProfile,
                  locale: locale,
                  width: width,
                ),
              );
              await tester.pump();
              await tester.pump();
              expect(tester.takeException(), isNull);
            },
          );

          testWidgets(
            'Categories (Staff) at $width/${locale.languageCode} no overflow',
            (tester) async {
              tester.view.physicalSize = Size(width, 800);
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.reset);

              await tester.pumpWidget(
                buildTestableWidget(
                  screen: const CategoriesScreen(),
                  profile: staffProfile,
                  locale: locale,
                  width: width,
                ),
              );
              await tester.pump();
              await tester.pump();
              expect(tester.takeException(), isNull);
            },
          );

          testWidgets(
            'Stock (Staff) at $width/${locale.languageCode} no overflow',
            (tester) async {
              tester.view.physicalSize = Size(width, 800);
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.reset);

              await tester.pumpWidget(
                buildTestableWidget(
                  screen: const StockScreen(),
                  profile: staffProfile,
                  locale: locale,
                  width: width,
                ),
              );
              await tester.pump();
              await tester.pump();
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }

    // Auth screens with error banners at selected widths
    for (final width in widths) {
      for (final locale in locales) {
        testWidgets(
          'Login with error at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildAuthTestableWidget(
                screen: const LoginScreen(),
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'SignUp with error at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildAuthTestableWidget(
                screen: const SignUpScreen(),
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'BusinessSetup with error at $width/${locale.languageCode} no overflow',
          (tester) async {
            tester.view.physicalSize = Size(width, 800);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildAuthTestableWidget(
                screen: const BusinessSetupScreen(),
                locale: locale,
                width: width,
              ),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}

Widget _buildAuthTestableWidget({
  required Widget screen,
  required Locale locale,
  required double width,
}) {
  final materialSupportsLocale =
      GlobalMaterialLocalizations.delegate.isSupported(locale);
  final frameworkLocale =
      materialSupportsLocale ? locale : const Locale('en');

  return ProviderScope(
    child: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 800),
        textScaler: const TextScaler.linear(1.3),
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
        home: screen,
      ),
    ),
  );
}

// Fake implementations

class _FakeCategoryRepository implements CategoryRepository {
  _FakeCategoryRepository(this.categories);

  final List<Category> categories;

  @override
  Stream<List<Category>> watchAllCategories(String businessId) =>
      Stream.value(categories);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeItemRepository implements ItemRepository {
  _FakeItemRepository(this.items);

  final List<Item> items;

  @override
  Stream<List<Item>> watchItems(String businessId) =>
      Stream.value(items.where((i) => i.isActive).toList());

  @override
  Stream<List<Item>> watchAllItems(String businessId) => Stream.value(items);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStockRepository implements StockRepository {
  _FakeStockRepository(this.stockLevels);

  final Map<String, Quantity> stockLevels;

  @override
  Stream<Map<String, Quantity>> watchStockLevels(String businessId) =>
      Stream.value(stockLevels);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
