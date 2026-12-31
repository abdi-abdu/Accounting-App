import 'package:accountant_app/core/auth/auth_repository.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/forgot_password_screen.dart';
import 'package:accountant_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

void main() {
  group('ForgotPasswordScreen', () {
    testWidgets('renders email input and submit button', (tester) async {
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
            home: ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      // Should show email field
      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );
      expect(emailField, findsOneWidget);

      // Should show submit button
      expect(find.text('Send Reset Link'), findsOneWidget);

      // Should show back to login button
      expect(find.text('Back to Sign In'), findsOneWidget);
    });

    testWidgets('validates email before submission', (tester) async {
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
            home: ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );

      // Enter invalid email
      await tester.enterText(emailField, 'notanemail');
      await tester.pump();

      // Tap submit button
      final submitButton = find.widgetWithText(FilledButton, 'Send Reset Link');
      await tester.tap(submitButton);
      await tester.pump();

      // Repository should not have been called
      expect(fakeRepo.resetPasswordCalled, false);
    });

    testWidgets('calls repository with valid email', (tester) async {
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
            home: ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );

      // Enter valid email
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      // Tap submit button
      final submitButton = find.widgetWithText(FilledButton, 'Send Reset Link');
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Repository should have been called with the email
      expect(fakeRepo.resetPasswordCalled, true);
      expect(fakeRepo.resetPasswordEmail, 'test@example.com');
    });

    testWidgets('shows generic success message after submission', (tester) async {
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
            home: ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );

      // Enter valid email
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      // Submit
      final submitButton = find.widgetWithText(FilledButton, 'Send Reset Link');
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Should show generic success message (doesn't reveal if email exists)
      expect(find.text('If an account exists with this email, you will receive a password reset link shortly.'), findsOneWidget);
    });

    testWidgets('shows loading state during submission', (tester) async {
      final fakeRepo = _FakeAuthRepository(shouldDelay: true);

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
            home: ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );

      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      final submitButton = find.widgetWithText(FilledButton, 'Send Reset Link');
      await tester.tap(submitButton);
      await tester.pump();

      // Should show progress indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for async operation
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('shows error on network failure', (tester) async {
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
            home: ForgotPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final emailField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.keyboardType == TextInputType.emailAddress,
      );

      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      final submitButton = find.widgetWithText(FilledButton, 'Send Reset Link');
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Should show network error message
      expect(find.text('Network error. Please check your internet connection and try again.'), findsOneWidget);
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.shouldDelay = false});

  final bool shouldDelay;
  bool resetPasswordCalled = false;
  String? resetPasswordEmail;

  @override
  Future<void> resetPasswordForEmail(String email) async {
    resetPasswordCalled = true;
    resetPasswordEmail = email;
    if (shouldDelay) {
      await Future.delayed(const Duration(seconds: 1));
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepositoryWithNetworkError implements AuthRepository {
  @override
  Future<void> resetPasswordForEmail(String email) async {
    throw sb.AuthRetryableFetchException(
      message: 'ClientException: Failed to fetch',
      statusCode: null,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
