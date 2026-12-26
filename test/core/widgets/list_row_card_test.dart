import 'package:accountant_app/core/theme/app_tokens.dart';
import 'package:accountant_app/core/widgets/list_row_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ListRowCard', () {
    testWidgets('renders title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ListRowCard(
              title: 'Test Item',
            ),
          ),
        ),
      );

      expect(find.text('Test Item'), findsOneWidget);
    });

    testWidgets('renders optional subtitle', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowCard.withTextSubtitle(
              title: 'Test Item',
              subtitleText: 'Subtitle text',
            ),
          ),
        ),
      );

      expect(find.text('Subtitle text'), findsOneWidget);
    });

    testWidgets('renders optional leading widget', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ListRowCard(
              leading: Icon(Icons.inventory),
              title: 'Test Item',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.inventory), findsOneWidget);
    });

    testWidgets('renders optional trailing widget', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ListRowCard(
              title: 'Test Item',
              trailing: Icon(Icons.chevron_right),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('onTap callback fires when tapped', (tester) async {
      var tapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListRowCard(
              title: 'Test Item',
              onTap: () => tapCount++,
            ),
          ),
        ),
      );

      expect(tapCount, 0);

      await tester.tap(find.byType(ListRowCard));
      await tester.pump();

      expect(tapCount, 1);
    });

    testWidgets('minimum height is at least 48dp (touch target)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ListRowCard(
              title: 'Short',
            ),
          ),
        ),
      );

      // ignore: unused_local_variable
      final card = tester.widget<Card>(find.byType(Card));
      // ignore: unused_local_variable
      final inkWell = tester.widget<InkWell>(find.byType(InkWell));
      final constrainedBox = tester.widget<ConstrainedBox>(
        find.descendant(
          of: find.byType(ListRowCard),
          matching: find.byType(ConstrainedBox),
        ),
      );

      // Check constraint is set to minListRowHeight (64dp)
      expect(constrainedBox.constraints.minHeight, AppTokens.minListRowHeight);
      expect(constrainedBox.constraints.minHeight, greaterThanOrEqualTo(AppTokens.minTouchTarget));

      // Verify actual rendered height meets minimum
      final size = tester.getSize(find.byType(ListRowCard));
      expect(size.height, greaterThanOrEqualTo(AppTokens.minTouchTarget));
    });

    testWidgets('no overflow at 360x640 with text scale 1.3', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: ListRowCard.withTextSubtitle(
                leading: const Icon(Icons.inventory),
                title: 'Very Long Item Name That Could Wrap',
                subtitleText: 'Subtitle with additional details',
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
