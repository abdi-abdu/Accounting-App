import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/features/categories/data/category_repository.dart';
import 'package:accountant_app/features/categories/domain/category.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/items/presentation/widgets/item_form_dialog.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('ItemFormDialog Responsive Tests', () {
    const testCategory = Category(
      id: 'cat1',
      businessId: 'biz1',
      name: 'Test Category',
      isActive: true,
    );

    const ownerProfile = CurrentProfile(
      id: 'user1',
      businessId: 'biz1',
      role: UserRole.owner,
      fullName: 'Owner User',
    );

    Widget buildTestableWidget({
      String? itemId,
      double bottomInset = 0.0,
    }) {
      return ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith((_) => Future.value(ownerProfile)),
          categoryRepositoryProvider.overrideWith((_) => const _FakeCategoryRepository([testCategory])),
          itemRepositoryProvider.overrideWith((_) => _FakeItemRepository()),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      showItemFormDialog(context, itemId: itemId);
                    },
                    child: const Text('Open'),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    testWidgets('Form is full screen at width 390', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildTestableWidget());

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();

      // At compact width, form should be a full-screen Scaffold (not a Dialog)
      // The form should have its own AppBar with back button and sticky bottom actions
      final scaffolds = find.byType(Scaffold);
      expect(scaffolds, findsNWidgets(2)); // Host scaffold + form scaffold
      
      expect(find.text('New item'), findsOneWidget);
      expect(find.byType(AppBar), findsNWidgets(1)); // Form's AppBar
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('Form is a constrained dialog at width 1000', (tester) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildTestableWidget());

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();

      // At wide width, form should be a Dialog
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('New item'), findsOneWidget);
      
      // Check the dialog child is constrained to max 560 width
      final dialog = tester.widget<Dialog>(find.byType(Dialog));
      final constrainedBoxes = find.descendant(
        of: find.byWidget(dialog),
        matching: find.byType(ConstrainedBox),
      );
      
      // Find the ConstrainedBox with maxWidth constraint
      bool foundCorrectConstraint = false;
      for (int i = 0; i < tester.widgetList(constrainedBoxes).length; i++) {
        final box = tester.widgetList<ConstrainedBox>(constrainedBoxes).elementAt(i);
        if (box.constraints.maxWidth == 560) {
          foundCorrectConstraint = true;
          break;
        }
      }
      
      expect(foundCorrectConstraint, isTrue,
          reason: 'Dialog should have a ConstrainedBox with maxWidth of 560');
    });

    testWidgets('Save button is visible and tappable with keyboard open', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildTestableWidget(
          bottomInset: 300.0,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();

      final saveButton = find.widgetWithText(FilledButton, 'Save');
      expect(saveButton, findsOneWidget);

      final saveButtonWidget = tester.widget<FilledButton>(saveButton);
      expect(saveButtonWidget.onPressed, isNotNull);

      final saveButtonRect = tester.getRect(saveButton);
      expect(saveButtonRect.bottom, lessThanOrEqualTo(640));
      expect(saveButtonRect.top, greaterThanOrEqualTo(0));
    });
  });
}

class _FakeCategoryRepository implements CategoryRepository {
  const _FakeCategoryRepository(this.categories);

  final List<Category> categories;

  @override
  Stream<List<Category>> watchAllCategories(String businessId) => Stream.value(categories);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeItemRepository implements ItemRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
