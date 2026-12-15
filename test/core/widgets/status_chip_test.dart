import 'package:accountant_app/core/widgets/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StatusChip', () {
    testWidgets('renders label', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusChip(
              label: 'In Stock',
              variant: StatusVariant.ok,
            ),
          ),
        ),
      );

      expect(find.text('In Stock'), findsOneWidget);
    });

    testWidgets('ok variant has check icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusChip(
              label: 'OK',
              variant: StatusVariant.ok,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('warning variant has warning icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusChip(
              label: 'Low',
              variant: StatusVariant.warning,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
    });

    testWidgets('danger variant has error icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusChip(
              label: 'Out of Stock',
              variant: StatusVariant.danger,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('neutral variant has info icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusChip(
              label: 'Unknown',
              variant: StatusVariant.neutral,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('all variants render without error', (tester) async {
      for (final variant in StatusVariant.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatusChip(
                label: variant.name,
                variant: variant,
              ),
            ),
          ),
        );

        expect(find.text(variant.name), findsOneWidget);
        expect(find.byType(Icon), findsOneWidget);
      }
    });

    testWidgets('no overflow at 360x640 with text scale 1.3', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: Column(
                children: [
                  StatusChip(label: 'In Stock', variant: StatusVariant.ok),
                  StatusChip(label: 'Low Stock', variant: StatusVariant.warning),
                  StatusChip(label: 'Out of Stock', variant: StatusVariant.danger),
                  StatusChip(label: 'Unknown', variant: StatusVariant.neutral),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
