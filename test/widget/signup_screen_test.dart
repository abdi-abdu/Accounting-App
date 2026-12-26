import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:accountant_app/core/auth/auth_repository.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/signup_screen.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('SignUpScreen', () {
    testWidgets('shows password visibility toggle for both password fields', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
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
      await tester.pump();

      // Find both password fields (obscured)
      final obscuredFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );
      expect(obscuredFields, findsNWidgets(2));

      // Find visibility toggles
      final visibilityToggles = find.byIcon(Icons.visibility);
      expect(visibilityToggles, findsNWidgets(2));

      // Tap first toggle
      await tester.tap(visibilityToggles.first);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Should now find one visibility_off icon
      final visibilityOffToggles = find.byIcon(Icons.visibility_off);
      expect(visibilityOffToggles, findsOneWidget);
    });

    testWidgets('shows error for password mismatch without calling repository', (tester) async {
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
      await tester.pump();

      // Find fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter credentials with mismatched passwords
      await tester.enterText(emailField, 'test@example.com');
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password456');
      await tester.pump();

      // Tap sign up button
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Should show error message
      expect(find.text("Passwords don't match"), findsOneWidget);

      // Repository should not have been called
      expect(fakeRepo.signUpCalled, false);
    });

    testWidgets('shows error for password too short without calling repository', (tester) async {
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
            supportedLocales: [Locale('en'), Locale('om')],
            home: SignUpScreen(),
          ),
        ),
      );
      await tester.pump();

      // Find fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter credentials with short password
      await tester.enterText(emailField, 'test@example.com');
      await tester.enterText(passwordFields.first, '12345');
      await tester.enterText(passwordFields.last, '12345');
      await tester.pump();

      // Tap sign up button
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Should show error message
      expect(find.text('Password must be at least 6 characters.'), findsOneWidget);

      // Repository should not have been called
      expect(fakeRepo.signUpCalled, false);
    });

    testWidgets('shows network error message when AuthRetryableFetchException is thrown', (tester) async {
      final fakeRepo = _FakeAuthRepositoryWithNetworkError();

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
      await tester.pump();

      // Find fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter valid credentials
      await tester.enterText(emailField, 'test@example.com');
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password123');
      await tester.pump();

      // Tap sign up button
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Wait for async operation
      await tester.pumpAndSettle();

      // Should show network error message
      expect(find.text('Network error. Please check your internet connection and try again.'), findsOneWidget);
    });

    testWidgets('shows existing user error when identities list is empty', (tester) async {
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
      await tester.pump();

      // Find fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter valid credentials
      await tester.enterText(emailField, 'existing@example.com');
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password123');
      await tester.pump();

      // Tap sign up button
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Wait for async operation
      await tester.pumpAndSettle();

      // Should show existing user error message
      expect(find.text('An account with this email already exists. Try signing in instead.'), findsOneWidget);
      
      // Should show sign-in button
      expect(find.text('Already have an account? Sign in'), findsAtLeastNWidgets(1));
      
      // Should NOT show check email screen
      expect(find.text('Check your email'), findsNothing);
    });

    testWidgets('shows check email screen when user has non-empty identities', (tester) async {
      final fakeRepo = _FakeAuthRepositoryWithNewUser();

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
      await tester.pump();

      // Find fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter valid credentials
      await tester.enterText(emailField, 'new@example.com');
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password123');
      await tester.pump();

      // Tap sign up button
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Wait for async operation
      await tester.pumpAndSettle();

      // Should show check email screen
      expect(find.text('Check your email'), findsOneWidget);
    });

    testWidgets('shows exactly one "Already have an account" button when userAlreadyExists', (tester) async {
      final fakeRepo = _FakeAuthRepositoryWithExistingUser();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
          ],
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
            home: const SignUpScreen(),
          ),
        ),
      );
      await tester.pump();

      // Enter valid credentials
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );
      await tester.enterText(emailField, 'existing@example.com');
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password123');
      await tester.pump();

      // Tap sign up button
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Should show exactly ONE "Already have an account? Sign in" button (in the banner, not footer)
      expect(find.text('Already have an account? Sign in'), findsOneWidget);
    });

    testWidgets('shows footer link when no userAlreadyExists error', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
          ],
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
            home: const SignUpScreen(),
          ),
        ),
      );
      await tester.pump();

      // Footer link should exist
      expect(find.text('Already have an account? Sign in'), findsOneWidget);
    });

    testWidgets('password fields accept edits after mismatch error', (tester) async {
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
      await tester.pump();

      // Find fields
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter mismatched passwords
      await tester.enterText(emailField, 'test@example.com');
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password456');
      await tester.pump();

      // Submit with mismatch
      final signUpButton = find.widgetWithText(FilledButton, 'Sign up');
      await tester.tap(signUpButton);
      await tester.pump();

      // Error should show
      expect(find.text("Passwords don't match"), findsOneWidget);

      // Now try to edit password field - this should work
      await tester.enterText(passwordFields.first, 'newpassword');
      await tester.pump();
      
      // Verify controller was updated
      final passwordTextField = tester.widget<TextField>(passwordFields.first);
      expect(passwordTextField.controller!.text, 'newpassword');
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  bool signUpCalled = false;

  @override
  Future<sb.AuthResponse> signUp({required String email, required String password}) async {
    signUpCalled = true;
    return sb.AuthResponse();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepositoryWithNetworkError implements AuthRepository {
  @override
  Future<sb.AuthResponse> signUp({required String email, required String password}) async {
    throw sb.AuthRetryableFetchException(
      message: 'ClientException: Failed to fetch',
      statusCode: null,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepositoryWithExistingUser implements AuthRepository {
  @override
  Future<sb.AuthResponse> signUp({required String email, required String password}) async {
    final user = sb.User(
      id: '123',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2024-01-01',
      identities: [], // Empty identities = existing user
    );
    return sb.AuthResponse(user: user, session: null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepositoryWithNewUser implements AuthRepository {
  @override
  Future<sb.AuthResponse> signUp({required String email, required String password}) async {
    final user = sb.User(
      id: '123',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2024-01-01',
      identities: [
        sb.UserIdentity(
          id: 'id1',
          userId: '123',
          identityData: {},
          identityId: 'identity1',
          provider: 'email',
          createdAt: '2024-01-01',
          lastSignInAt: '2024-01-01',
        ),
      ],
    );
    return sb.AuthResponse(user: user, session: null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
