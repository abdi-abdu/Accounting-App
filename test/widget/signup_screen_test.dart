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
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: const SignUpScreen(),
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
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: const SignUpScreen(),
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
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('om')],
            home: const SignUpScreen(),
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
