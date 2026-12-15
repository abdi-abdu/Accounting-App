import 'package:accountant_app/core/localization/app_l10n_provider.dart';
import 'package:accountant_app/core/localization/locale_provider.dart';
import 'package:accountant_app/core/widgets/language_selector.dart';
import 'package:accountant_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LanguageSelector', () {
    testWidgets('renders language selector', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appL10nProvider.overrideWith((ref) => lookupAppLocalizations(const Locale('en'))),
            localeControllerProvider.overrideWith(
              () => LocaleController()..state = const AsyncValue.data(Locale('en')),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: LanguageSelector(),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.language_outlined), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('shows dialog when tapped', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appL10nProvider.overrideWith((ref) => lookupAppLocalizations(const Locale('en'))),
            localeControllerProvider.overrideWith(
              () => LocaleController()..state = const AsyncValue.data(Locale('en')),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: LanguageSelector(),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();

      // Dialog should appear
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('አማርኛ (Amharic)'), findsOneWidget);
      expect(find.text('Afaan Oromo'), findsOneWidget);
    });

    testWidgets('no overflow at 360x640 with text scale 1.3', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appL10nProvider.overrideWith((ref) => lookupAppLocalizations(const Locale('en'))),
            localeControllerProvider.overrideWith(
              () => LocaleController()..state = const AsyncValue.data(Locale('en')),
            ),
          ],
          child: const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: Scaffold(
                body: LanguageSelector(),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
