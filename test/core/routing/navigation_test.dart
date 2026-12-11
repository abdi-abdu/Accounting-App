import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('Navigation', () {
    testWidgets('back button navigates from /categories to previous route', (tester) async {
      late GoRouter router;
      
      router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/',
            redirect: (context, state) => '/home',
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Home')),
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push('/categories'),
                  child: const Text('Go to Categories'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => Scaffold(
              appBar: AppBar(
                leading: BackButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                ),
                title: const Text('Categories'),
              ),
              body: const Center(child: Text('Categories Screen')),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Verify we start on home
      expect(find.text('Home'), findsOneWidget);

      // Navigate to categories
      await tester.tap(find.text('Go to Categories'));
      await tester.pumpAndSettle();

      // Verify we're on categories
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Categories Screen'), findsOneWidget);

      // Tap back button
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Verify we're back on home
      expect(find.text('Home'), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
    });

    testWidgets('/ redirects to /home', (tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            redirect: (context, state) => '/home',
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Home Screen')),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Verify we're redirected to /home
      expect(find.text('Home Screen'), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
    });

    testWidgets('error page Home button navigates to /home', (tester) async {
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Home Screen')),
            ),
          ),
        ],
        errorBuilder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Page Not Found')),
          body: Center(
            child: FilledButton(
              onPressed: () => context.go('/home'),
              child: const Text('Home'),
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to non-existent route
      router.go('/does-not-exist');
      await tester.pumpAndSettle();

      // Verify we're on error page
      expect(find.text('Page Not Found'), findsOneWidget);

      // Tap Home button
      await tester.tap(find.widgetWithText(FilledButton, 'Home'));
      await tester.pumpAndSettle();

      // Verify we're on home
      expect(find.text('Home Screen'), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
    });
  });
}

