import 'package:accountant_app/core/widgets/item_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('ItemAvatar', () {
    testWidgets('renders first letter of name', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ItemAvatar(name: 'Apple'),
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('handles lowercase name', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ItemAvatar(name: 'banana'),
          ),
        ),
      );

      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('handles empty name', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ItemAvatar(name: ''),
          ),
        ),
      );

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('respects custom size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ItemAvatar(
              name: 'Test',
              size: 60,
            ),
          ),
        ),
      );

      final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
      expect(avatar.radius, 30); // size / 2
    });

    testWidgets('imageUrl parameter exists for future use', (tester) async {
      // Verify the parameter exists (reserved for future photo feature)
      await tester.pumpWidget(
        ProviderScope(
          child: const MaterialApp(
            home: Scaffold(
              body: ItemAvatar(
                name: 'Test',
                imagePath: 'business-id/item-id/photo.jpg',
              ),
            ),
          ),
        ),
      );

      // For now, shows loading then letter avatar on error/no signed URL
      await tester.pumpAndSettle();
      expect(find.text('T'), findsOneWidget);
    });

    testWidgets('no overflow at 360x640 with text scale 1.3', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: ItemAvatar(name: 'Test Item'),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
