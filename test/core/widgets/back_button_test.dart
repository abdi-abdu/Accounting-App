import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:accountant_app/core/localization/app_l10n_provider.dart';
import 'package:accountant_app/core/widgets/back_button.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('AppBackButton regression tests', () {
    testWidgets(
      'Test 1: initialLocation /categories (empty stack) → tap back → /home',
      (tester) async {
        late GoRouter router;

        router = GoRouter(
          initialLocation: '/categories',
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const Scaffold(
                body: Center(child: Text('Home Screen')),
              ),
            ),
            GoRoute(
              path: '/categories',
              builder: (context, state) => Scaffold(
                appBar: AppBar(
                  leading: const AppBackButton(),
                  title: const Text('Categories'),
                ),
                body: const Center(child: Text('Categories Screen')),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              // Override appL10nProvider to return English localization
              appL10nProvider.overrideWithValue(
                lookupAppLocalizations(const Locale('en')),
              ),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify we start on /categories with nothing on the stack
        expect(router.routerDelegate.currentConfiguration.uri.path, '/categories');
        expect(find.text('Categories Screen'), findsOneWidget);
        expect(router.canPop(), false); // Nothing on stack

        // Tap the back button
        await tester.tap(find.byType(AppBackButton));
        await tester.pumpAndSettle();

        // Verify we're on /home (the fallback route)
        expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
        expect(find.text('Home Screen'), findsOneWidget);
      },
    );
  });
}
