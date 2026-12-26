import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/features/onboarding/data/business_setup_repository.dart';
import 'package:accountant_app/features/onboarding/presentation/screens/business_setup_screen.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('BusinessSetupScreen', () {
    testWidgets('shows network error message when AuthRetryableFetchException is thrown', (tester) async {
      final fakeRepo = _FakeBusinessSetupRepositoryWithNetworkError();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            businessSetupRepositoryProvider.overrideWith((_) => fakeRepo),
            currentProfileProvider.overrideWith((ref) => null),
          ],
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('am'), Locale('om')],
            home: BusinessSetupScreen(),
          ),
        ),
      );
      await tester.pump();

      // Find business name and full name fields
      final businessNameField = find.byWidgetPredicate(
        (widget) => widget is TextField && 
            widget.decoration?.labelText == 'Business name',
      );
      final fullNameField = find.byWidgetPredicate(
        (widget) => widget is TextField && 
            widget.decoration?.labelText == 'Your full name',
      );

      // Enter valid data
      await tester.enterText(businessNameField, 'Test Business');
      await tester.enterText(fullNameField, 'John Doe');
      await tester.pump();

      // Tap complete setup button
      final setupButton = find.widgetWithText(FilledButton, 'Complete setup');
      await tester.tap(setupButton);
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Wait for async operation
      await tester.pumpAndSettle();

      // Should show network error message
      expect(find.text('Network error. Please check your internet connection and try again.'), findsOneWidget);
    });
  });
}

class _FakeBusinessSetupRepositoryWithNetworkError implements BusinessSetupRepository {
  @override
  Future<void> completeSetup({
    required String businessName,
    required String fullName,
  }) async {
    throw sb.AuthRetryableFetchException(
      message: 'ClientException: Failed to fetch',
      statusCode: null,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
