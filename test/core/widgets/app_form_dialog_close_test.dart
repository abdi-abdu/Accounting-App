import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:accountant_app/core/widgets/app_form_dialog.dart';
import 'package:accountant_app/l10n/app_localizations.dart';

void main() {
  group('AppFormDialog Close Button Tests', () {
    testWidgets('Close button closes full-screen form at width 390', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      bool formClosed = false;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        await AppFormDialog.show(
                          context: context,
                          title: 'Test Form',
                          content: const Text('Form content'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Save'),
                            ),
                          ],
                        );
                        formClosed = true;
                      },
                      child: const Text('Open Form'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Open the form
      await tester.tap(find.text('Open Form'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);

      // Should be in full-screen mode (compact width)
      expect(find.text('Test Form'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);

      // Tap the close button
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Form should be closed
      expect(formClosed, isTrue);
      expect(find.text('Test Form'), findsNothing);
    });

    testWidgets('Dialog form at width 800 does not have close icon button', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        AppFormDialog.show(
                          context: context,
                          title: 'Test Form',
                          content: const Text('Form content'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Save'),
                            ),
                          ],
                        );
                      },
                      child: const Text('Open Form'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Open the form
      await tester.tap(find.text('Open Form'));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);

      // Should be in dialog mode (wider screen)
      expect(find.text('Test Form'), findsOneWidget);
      
      // Should NOT have a close icon button (dialog mode)
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('Browser back closes full-screen form via PopScope', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        AppFormDialog.show(
                          context: context,
                          title: 'Test Form',
                          content: const Text('Form content'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Save'),
                            ),
                          ],
                        );
                      },
                      child: const Text('Open Form'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Open the form
      await tester.tap(find.text('Open Form'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('Test Form'), findsOneWidget);

      // Simulate browser/system back
      final NavigatorState navigator = tester.state(find.byType(Navigator).last);
      navigator.pop();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Form should be closed
      expect(find.text('Test Form'), findsNothing);
    });
  });
}
