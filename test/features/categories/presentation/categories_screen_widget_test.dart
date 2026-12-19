import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/core/localization/app_l10n_provider.dart';
import 'package:accountant_app/features/categories/data/category_repository.dart';
import 'package:accountant_app/features/categories/domain/category.dart';
import 'package:accountant_app/features/categories/presentation/screens/categories_screen.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('CategoriesScreen Widget Tests', () {
    const testCategory1 = Category(
      id: 'cat1',
      businessId: 'biz1',
      name: 'Very Long Category Name That Should Wrap',
      isActive: true,
    );

    const testCategory2 = Category(
      id: 'cat2',
      businessId: 'biz1',
      name: 'Inactive Category',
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

    Widget buildTestableWidget({
      required List<Category> categories,
      required CurrentProfile profile,
      Locale locale = const Locale('en'),
      double textScaleFactor = 1.0,
    }) {
      final materialSupportsLocale =
          GlobalMaterialLocalizations.delegate.isSupported(locale);
      final frameworkLocale =
          materialSupportsLocale ? locale : const Locale('en');

      return ProviderScope(
        overrides: [
          currentProfileProvider
              .overrideWith((_) => Future.value(profile)),
          categoryRepositoryProvider
              .overrideWith((_) => _FakeCategoryRepository(categories)),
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
            home: const CategoriesScreen(),
          ),
        ),
      );
    }

    testWidgets('Categories render at width 280 in English without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(280, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('en'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(testCategory1.name), findsOneWidget);
    });

    testWidgets('Categories render at width 320 in Amharic without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('am'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(testCategory1.name), findsOneWidget);
    });

    testWidgets('Categories render at width 360 in Afaan Oromo without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('om'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(testCategory1.name), findsOneWidget);
    });

    testWidgets('Categories render at width 1000 in English without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1],
          profile: ownerProfile,
          locale: const Locale('en'),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(testCategory1.name), findsOneWidget);
    });

    testWidgets('Owner sees add FAB', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1],
          profile: ownerProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('Staff does not see add FAB', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1],
          profile: staffProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('Inactive category shows Inactive chip', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1, testCategory2],
          profile: ownerProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      // Turn on show inactive
      final toggleButton = find.byIcon(Icons.visibility);
      if (toggleButton.evaluate().isNotEmpty) {
        await tester.tap(toggleButton);
      } else {
        await tester.tap(find.byType(Switch));
      }
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Inactive'), findsOneWidget);
    });

    testWidgets('Back button appears in AppBar', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          categories: [testCategory1],
          profile: ownerProfile,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });
  });
}

class _FakeCategoryRepository implements CategoryRepository {
  _FakeCategoryRepository(this.categories);

  final List<Category> categories;

  @override
  Stream<List<Category>> watchAllCategories(String businessId) =>
      Stream.value(categories);

  @override
  Stream<List<Category>> watchCategories(String businessId) =>
      Stream.value(categories.where((c) => c.isActive).toList());

  @override
  Future<void> pullFromServer(String businessId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
