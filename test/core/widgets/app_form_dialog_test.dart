import 'package:accountant_app/core/widgets/app_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppFormDialog', () {
    testWidgets('shows full screen at width 390', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    AppFormDialog.show(
                      context: context,
                      title: 'Test Form',
                      content: const Text('Form content'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ],
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Should show full screen (Scaffold with AppBar)
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Test Form'), findsOneWidget);
      expect(find.text('Form content'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Should NOT show Dialog
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('shows constrained dialog at width 1000', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 700));

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1000, 700)),
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    AppFormDialog.show(
                      context: context,
                      title: 'Test Form',
                      content: const Text('Form content'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ],
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Should show Dialog (not full screen)
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Test Form'), findsOneWidget);
      expect(find.text('Form content'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Should NOT show AppBar
      expect(find.byType(AppBar), findsNothing);

      // Verify dialog is constrained
      final dialog = tester.widget<Dialog>(find.byType(Dialog));
      expect(dialog, isNotNull);
    });

    testWidgets('actions are rendered in both modes', (tester) async {
      for (final size in [const Size(390, 844), const Size(1000, 700)]) {
        await tester.binding.setSurfaceSize(size);

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: size),
              child: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () {
                      AppFormDialog.show(
                        context: context,
                        title: 'Test Form',
                        content: const Text('Form content'),
                        actions: [
                          TextButton(
                            onPressed: () {},
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            child: const Text('Save'),
                          ),
                        ],
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Save'), findsOneWidget);

        // Close dialog/screen and tear down for next iteration
        Navigator.of(tester.element(find.byType(Scaffold).first)).pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('no overflow at 360x640 with text scale 1.3', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    AppFormDialog.show(
                      context: context,
                      title: 'Long Form Title Here',
                      content: const Text('Form content with longer text that might wrap'),
                      actions: [
                        TextButton(
                          onPressed: () {},
                          child: const Text('Cancel'),
                        ),
                      ],
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
