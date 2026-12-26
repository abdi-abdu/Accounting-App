import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:accountant_app/core/auth/auth_repository.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/login_screen.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('LoginScreen', () {
    testWidgets('shows password visibility toggle and toggles correctly', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pump();

      // Find password field
      final passwordField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );
      expect(passwordField, findsOneWidget);

      // Find visibility toggle
      final visibilityToggle = find.byIcon(Icons.visibility);
      expect(visibilityToggle, findsOneWidget);

      // Tap to show password
      await tester.tap(visibilityToggle);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Now should find visibility_off icon
      final visibilityOffToggle = find.byIcon(Icons.visibility_off);
      expect(visibilityOffToggle, findsOneWidget);

      // Password field should not be obscured
      final visiblePasswordField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == false && widget.autofillHints?.contains(AutofillHints.password) == true,
      );
      expect(visiblePasswordField, findsOneWidget);
    });

    testWidgets('login button is disabled while loading', (tester) async {
      final fakeRepo = _FakeAuthRepository(shouldDelay: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pump();

      // Find email and password fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter credentials
      await tester.enterText(emailField, 'test@example.com');
      await tester.enterText(passwordField, 'password123');
      await tester.pump();

      // Find and tap sign in button
      final signInButton = find.widgetWithText(FilledButton, 'Sign in');
      expect(signInButton, findsOneWidget);
      await tester.tap(signInButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Button should be disabled (shows progress indicator)
      final progressIndicator = find.byType(CircularProgressIndicator);
      expect(progressIndicator, findsOneWidget);

      // Wait for async operation to complete
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not call repository for invalid email', (tester) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pump();

      // Find email and password fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter invalid email
      await tester.enterText(emailField, 'notanemail');
      await tester.enterText(passwordField, 'password123');
      await tester.pump();

      // Tap sign in button
      final signInButton = find.widgetWithText(FilledButton, 'Sign in');
      await tester.tap(signInButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Repository should not have been called
      expect(fakeRepo.signInCalled, false);
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.shouldDelay = false});

  final bool shouldDelay;
  bool signInCalled = false;

  @override
  Future<sb.AuthResponse> signIn({required String email, required String password}) async {
    signInCalled = true;
    if (shouldDelay) {
      await Future.delayed(const Duration(seconds: 1));
    }
    return sb.AuthResponse();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
