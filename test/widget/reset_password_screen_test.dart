import 'package:accountant_app/core/auth/auth_repository.dart';
import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/reset_password_screen.dart';
import 'package:accountant_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

void main() {
  group('ResetPasswordScreen', () {
    testWidgets('shows password fields when recovery session exists', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
            authStateProvider.overrideWith((ref) => const Stream.empty()),
            isPasswordRecoveryProvider.overrideWith(() => _FakeRecoveryNotifier(true)),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ResetPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      // Should show two password fields
      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );
      expect(passwordFields, findsNWidgets(2));

      // Should show submit button
      expect(find.text('Update Password'), findsOneWidget);
    });

    testWidgets('shows expired session message when no recovery session', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
            authStateProvider.overrideWith((ref) => Stream.value(
              sb.AuthState(sb.AuthChangeEvent.signedOut, null),
            )),
            isPasswordRecoveryProvider.overrideWith(() => _FakeRecoveryNotifier(false)),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ResetPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      // Should show expired session message
      expect(find.textContaining('This reset link has expired or is invalid'), findsOneWidget);

      // Should show request new link button
      expect(find.text('Request New Link'), findsOneWidget);
    });

    testWidgets('validates password length', (tester) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
            authStateProvider.overrideWith((ref) => const Stream.empty()),
            isPasswordRecoveryProvider.overrideWith(() => _FakeRecoveryNotifier(true)),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ResetPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter short password
      await tester.enterText(passwordFields.first, 'short');
      await tester.enterText(passwordFields.last, 'short');
      await tester.pump();

      final submitButton = find.widgetWithText(FilledButton, 'Update Password');
      await tester.tap(submitButton);
      await tester.pump();

      // Should show password too short error
      expect(find.text('Password must be at least 6 characters.'), findsOneWidget);

      // Repository should not have been called
      expect(fakeRepo.updatePasswordCalled, false);
    });

    testWidgets('validates passwords match', (tester) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
            authStateProvider.overrideWith((ref) => const Stream.empty()),
            isPasswordRecoveryProvider.overrideWith(() => _FakeRecoveryNotifier(true)),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ResetPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter mismatched passwords
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password456');
      await tester.pump();

      final submitButton = find.widgetWithText(FilledButton, 'Update Password');
      await tester.tap(submitButton);
      await tester.pump();

      // Should show mismatch error
      expect(find.text('Passwords don\'t match'), findsOneWidget);

      // Repository should not have been called
      expect(fakeRepo.updatePasswordCalled, false);
    });

    testWidgets('calls repository when passwords valid', (tester) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => fakeRepo),
            authStateProvider.overrideWith((ref) => const Stream.empty()),
            isPasswordRecoveryProvider.overrideWith(() => _FakeRecoveryNotifier(true)),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ResetPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      // Enter valid matching passwords
      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password123');
      await tester.pump();

      final submitButton = find.widgetWithText(FilledButton, 'Update Password');
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Repository should have been called
      expect(fakeRepo.updatePasswordCalled, true);
      expect(fakeRepo.updatedPassword, 'password123');
    });

    testWidgets('shows success message after update', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
            authStateProvider.overrideWith((ref) => const Stream.empty()),
            isPasswordRecoveryProvider.overrideWith(() => _FakeRecoveryNotifier(true)),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ResetPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      final passwordFields = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.obscureText == true,
      );

      await tester.enterText(passwordFields.first, 'password123');
      await tester.enterText(passwordFields.last, 'password123');
      await tester.pump();

      final submitButton = find.widgetWithText(FilledButton, 'Update Password');
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pumpAndSettle();

      // Should show success message
      expect(find.textContaining('Password updated successfully'), findsOneWidget);
    });

    testWidgets('shows password visibility toggles', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
            authStateProvider.overrideWith((ref) => const Stream.empty()),
            isPasswordRecoveryProvider.overrideWith(() => _FakeRecoveryNotifier(true)),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: ResetPasswordScreen(),
          ),
        ),
      );
      await tester.pump();

      // Should have two visibility toggle icons
      expect(find.byIcon(Icons.visibility), findsNWidgets(2));

      // Tap first toggle
      final toggles = find.byIcon(Icons.visibility);
      await tester.tap(toggles.first);
      await tester.pump();

      // Should change to visibility_off
      expect(find.byIcon(Icons.visibility_off), findsAtLeastNWidgets(1));
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  bool updatePasswordCalled = false;
  String? updatedPassword;

  @override
  Future<sb.UserResponse> updatePassword(String newPassword) async {
    updatePasswordCalled = true;
    updatedPassword = newPassword;
    // The screen tracks success by the absence of an exception,
    // not by inspecting the return value. We return a dummy value.
    return Future<sb.UserResponse>.value(null as dynamic);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRecoveryNotifier extends PasswordRecoveryNotifier {
  _FakeRecoveryNotifier(this._isRecovery);

  final bool _isRecovery;

  @override
  bool build() => _isRecovery;

  @override
  void clearRecoveryState() {
    // No-op in tests
  }
}
