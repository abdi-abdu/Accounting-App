/// Widget tests for auth field input stuck bug (after failed submit).
/// 
/// These tests verify that TextField input remains functional after a
/// failed authentication attempt on login and signup screens.
library;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:accountant_app/core/auth/auth_repository.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/login_screen.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/signup_screen.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('LoginScreen TextField stuck-input bug', () {
    testWidgets('password field accepts input after failed login via button tap', (tester) async {
      final fakeRepo = _FakeAuthRepositoryWithInvalidCredentials();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final emailFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Verify we found the fields
      expect(emailFinder, findsOneWidget);
      expect(passwordFinder, findsOneWidget);

      // Phase 1: idle
      final emailWidget1 = tester.widget<TextField>(emailFinder);
      final passwordWidget1 = tester.widget<TextField>(passwordFinder);
      expect(emailWidget1.enabled ?? true, true);
      expect(emailWidget1.readOnly ?? false, false);
      expect(passwordWidget1.enabled ?? true, true);
      expect(passwordWidget1.readOnly ?? false, false);
      
      // Capture State identity
      final emailState1 = tester.state(emailFinder);
      final passwordState1 = tester.state(passwordFinder);

      // Phase 2: failed submit via button tap
      await tester.enterText(emailFinder, 'test@example.com');
      await tester.enterText(passwordFinder, 'wrongpass');
      await tester.pump();
      
      final signInButton = find.widgetWithText(FilledButton, 'Sign in');
      await tester.tap(signInButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify State objects are identical (not rebuilt)
      final emailState2 = tester.state(emailFinder);
      final passwordState2 = tester.state(passwordFinder);
      expect(identical(emailState1, emailState2), true,
          reason: 'Email TextField State should not be replaced across setState');
      expect(identical(passwordState1, passwordState2), true,
          reason: 'Password TextField State should not be replaced across setState');

      // Check fields are still enabled and not readOnly
      final emailWidget2 = tester.widget<TextField>(emailFinder);
      final passwordWidget2 = tester.widget<TextField>(passwordFinder);
      expect(emailWidget2.enabled ?? true, true);
      expect(emailWidget2.readOnly ?? false, false);
      expect(passwordWidget2.enabled ?? true, true);
      expect(passwordWidget2.readOnly ?? false, false);

      // Test tapping password field gives it focus
      await tester.tap(passwordFinder);
      await tester.pump();
      final passwordWidget2b = tester.widget<TextField>(passwordFinder);
      expect(passwordWidget2b.focusNode!.hasFocus, true);

      // Test enterText changes controller
      await tester.enterText(passwordFinder, 'newpassword1');
      await tester.pump();
      expect(passwordWidget2.controller!.text, 'newpassword1');

      // Test testTextInput.enterText (simulates platform input)
      tester.testTextInput.enterText('newpassword2');
      await tester.pump();
      expect(passwordWidget2.controller!.text, 'newpassword2');

      // Test deleting characters
      await tester.enterText(passwordFinder, 'abc');
      await tester.pump();
      tester.testTextInput.enterText('ab');
      await tester.pump();
      expect(passwordWidget2.controller!.text, 'ab');
    });

    testWidgets('password field accepts input after failed login via Enter key', (tester) async {
      final fakeRepo = _FakeAuthRepositoryWithInvalidCredentials();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final passwordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );
      final emailFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );

      await tester.enterText(emailFinder, 'test@example.com');
      await tester.enterText(passwordFinder, 'wrongpass');
      await tester.pump();

      // Submit via Enter key (TextInputAction.done)
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pumpAndSettle();

      // Test password field still accepts input
      final passwordWidget = tester.widget<TextField>(passwordFinder);
      expect(passwordWidget.enabled ?? true, true);
      expect(passwordWidget.readOnly ?? false, false);

      await tester.enterText(passwordFinder, 'newpassword');
      await tester.pump();
      expect(passwordWidget.controller!.text, 'newpassword');
    });

    testWidgets('password field accepts input after second failed login', (tester) async {
      final fakeRepo = _FakeAuthRepositoryWithInvalidCredentials();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final passwordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );
      final emailFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final signInButton = find.widgetWithText(FilledButton, 'Sign in');

      // First failed attempt
      await tester.enterText(emailFinder, 'test@example.com');
      await tester.enterText(passwordFinder, 'wrong1');
      await tester.pump();
      await tester.tap(signInButton);
      await tester.pumpAndSettle();

      // Second failed attempt
      await tester.enterText(passwordFinder, 'wrong2');
      await tester.pump();
      await tester.tap(signInButton);
      await tester.pumpAndSettle();

      // Verify field still works
      final passwordWidget = tester.widget<TextField>(passwordFinder);
      expect(passwordWidget.enabled ?? true, true);
      await tester.enterText(passwordFinder, 'thirdattempt');
      await tester.pump();
      expect(passwordWidget.controller!.text, 'thirdattempt');
    });
  });

  group('SignUpScreen TextField stuck-input bug', () {
    testWidgets('confirmPassword field accepts input after password mismatch via button tap', (tester) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: SignUpScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final emailFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && 
                    widget.textInputAction == TextInputAction.next &&
                    widget.obscureText == true,
      );
      final confirmPasswordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && 
                    widget.textInputAction == TextInputAction.done &&
                    widget.obscureText == true,
      );

      // Phase 1: idle - capture State identity
      final confirmPasswordState1 = tester.state(confirmPasswordFinder);

      // Phase 2: mismatched passwords (client validation failure)
      await tester.enterText(emailFinder, 'test@example.com');
      await tester.enterText(passwordFinder, 'password123');
      await tester.enterText(confirmPasswordFinder, 'mismatch');
      await tester.pump();

      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify State object is identical
      final confirmPasswordState2 = tester.state(confirmPasswordFinder);
      expect(identical(confirmPasswordState1, confirmPasswordState2), true,
          reason: 'ConfirmPassword TextField State should not be replaced');

      // Check field is still enabled
      final confirmPasswordWidget = tester.widget<TextField>(confirmPasswordFinder);
      expect(confirmPasswordWidget.enabled ?? true, true);
      expect(confirmPasswordWidget.readOnly ?? false, false);

      // Test input still works
      await tester.enterText(confirmPasswordFinder, 'password123');
      await tester.pump();
      expect(confirmPasswordWidget.controller!.text, 'password123');
    });

    testWidgets('password fields accept input after failed signup via Enter key', (tester) async {
      final fakeRepo = _FakeAuthRepositoryWithExistingUser();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: SignUpScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final emailFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && 
                    widget.textInputAction == TextInputAction.next &&
                    widget.obscureText == true,
      );
      final confirmPasswordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && 
                    widget.textInputAction == TextInputAction.done &&
                    widget.obscureText == true,
      );

      await tester.enterText(emailFinder, 'existing@example.com');
      await tester.enterText(passwordFinder, 'password123');
      await tester.enterText(confirmPasswordFinder, 'password123');
      await tester.pump();

      // Submit via Enter key
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify fields still accept input
      final passwordWidget = tester.widget<TextField>(passwordFinder);
      final confirmPasswordWidget = tester.widget<TextField>(confirmPasswordFinder);
      expect(passwordWidget.enabled ?? true, true);
      expect(confirmPasswordWidget.enabled ?? true, true);

      await tester.enterText(passwordFinder, 'newpass456');
      await tester.pump();
      expect(passwordWidget.controller!.text, 'newpass456');
    });

    testWidgets('password fields accept input after second failed signup', (tester) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: SignUpScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final emailFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && 
                    widget.textInputAction == TextInputAction.next &&
                    widget.obscureText == true,
      );
      final confirmPasswordFinder = find.byWidgetPredicate(
        (widget) => widget is TextField && 
                    widget.textInputAction == TextInputAction.done &&
                    widget.obscureText == true,
      );
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');

      // First mismatch
      await tester.enterText(emailFinder, 'test@example.com');
      await tester.enterText(passwordFinder, 'password123');
      await tester.enterText(confirmPasswordFinder, 'mismatch1');
      await tester.pump();
      await tester.tap(signUpButton);
      await tester.pumpAndSettle();

      // Second mismatch
      await tester.enterText(confirmPasswordFinder, 'mismatch2');
      await tester.pump();
      await tester.tap(signUpButton);
      await tester.pumpAndSettle();

      // Verify fields still work
      final confirmPasswordWidget = tester.widget<TextField>(confirmPasswordFinder);
      expect(confirmPasswordWidget.enabled ?? true, true);
      await tester.enterText(confirmPasswordFinder, 'password123');
      await tester.pump();
      expect(confirmPasswordWidget.controller!.text, 'password123');
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<sb.AuthResponse> signIn({required String email, required String password}) async {
    return sb.AuthResponse();
  }

  @override
  Future<sb.AuthResponse> signUp({required String email, required String password}) async {
    return sb.AuthResponse(
      user: sb.User(
        id: 'fake-id',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepositoryWithInvalidCredentials implements AuthRepository {
  @override
  Future<sb.AuthResponse> signIn({required String email, required String password}) async {
    throw const sb.AuthApiException('Invalid login credentials', statusCode: '400', code: 'invalid_credentials');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepositoryWithExistingUser implements AuthRepository {
  @override
  Future<sb.AuthResponse> signUp({required String email, required String password}) async {
    // Simulate existing user response (empty identities array)
    return sb.AuthResponse(
      user: sb.User(
        id: 'fake-id',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
        identities: [], // Empty indicates existing user
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
