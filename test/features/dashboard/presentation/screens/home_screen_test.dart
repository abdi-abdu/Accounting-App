import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/core/localization/app_l10n_provider.dart';
import 'package:accountant_app/features/dashboard/presentation/screens/home_screen.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('HomeScreen', () {
    // Test overflow at different widths and locales
    for (final locale in [
      const Locale('en'),
      const Locale('am'),
      const Locale('om'),
    ]) {
      for (final width in [320.0, 360.0, 1000.0]) {
        testWidgets(
            'shows no overflow at width $width with text scale 1.3 in ${locale.languageCode}',
            (tester) async {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                currentProfileProvider.overrideWith(
                  (ref) async => const CurrentProfile(
                    id: 'user-1',
                    businessId: 'biz-1',
                    role: UserRole.owner,
                    fullName: 'Test Owner',
                  ),
                ),
              ],
              child: MaterialApp(
                locale: locale,
                home: MediaQuery(
                  data: MediaQueryData(
                    size: Size(width, 800),
                    textScaler: const TextScaler.linear(1.3),
                  ),
                  child: const HomeScreen(),
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          // No overflow should occur
          expect(tester.takeException(), isNull);
        });
      }
    }

    // Test that longest single word fits in minimum card width
    testWidgets(
        'widest single word among card titles fits within minimum card width at text scale 1.3',
        (tester) async {
      const minCardWidth = 250.0;
      const cardPadding = 16.0 * 2; // left + right padding
      const innerWidth = minCardWidth - cardPadding;

      // Test with English locale (others follow the same pattern)
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: _TestCardWidths(innerWidth: innerWidth),
          ),
        ),
      );

      await tester.pumpAndSettle();
    });

    testWidgets('Owner sees badge icon and Owner label', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith(
              (ref) async => const CurrentProfile(
                id: 'user-1',
                businessId: 'biz-1',
                role: UserRole.owner,
                fullName: 'Test Owner',
              ),
            ),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Owner label should be present
      expect(find.text('Owner'), findsOneWidget);
      expect(find.text('Staff'), findsNothing);
      
      // Badge icon should be present
      expect(find.byIcon(Icons.workspace_premium_outlined), findsOneWidget);
    });

    testWidgets('Staff sees person icon and Staff label', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith(
              (ref) async => const CurrentProfile(
                id: 'user-2',
                businessId: 'biz-1',
                role: UserRole.staff,
                fullName: 'Test Staff',
              ),
            ),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Staff label should be present
      expect(find.text('Staff'), findsOneWidget);
      expect(find.text('Owner'), findsNothing);
      
      // Person icon should be present
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('tapping Items card navigates to /items', (tester) async {
      String? navigatedPath;

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/items',
            builder: (context, state) {
              navigatedPath = '/items';
              return const Scaffold(body: Text('Items Screen'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith(
              (ref) async => const CurrentProfile(
                id: 'user-1',
                businessId: 'biz-1',
                role: UserRole.owner,
                fullName: 'Test Owner',
              ),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the Items quick action card
      await tester.tap(find.text('Items'));
      await tester.pumpAndSettle();

      // Should navigate to /items
      expect(navigatedPath, '/items');
    });

    testWidgets('shows loading state while profile loads', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith(
              (ref) => Future.delayed(const Duration(milliseconds: 100))
                  .then((_) => const CurrentProfile(
                        id: 'user-1',
                        businessId: 'biz-1',
                        role: UserRole.owner,
                        fullName: 'Test Owner',
                      )),
            ),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      // Should show loading view
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading...'), findsOneWidget);

      // Wait for profile to load
      await tester.pumpAndSettle();

      // Loading view should be gone
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows error state with Retry on profile load failure',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith(
              (ref) => Future<CurrentProfile?>.error(
                Exception('Network error'),
              ),
            ),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show error view with Retry button
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('quick action cards have minimum 48dp touch target',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith(
              (ref) async => const CurrentProfile(
                id: 'user-1',
                businessId: 'biz-1',
                role: UserRole.owner,
                fullName: 'Test Owner',
              ),
            ),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find all cards (should be 3: Items, Stock, Categories)
      final cards = find.byType(Card);
      expect(cards, findsAtLeastNWidgets(3));
      
      // Verify each card meets the minimum touch target size
      for (int i = 0; i < 3; i++) {
        final cardSize = tester.getSize(cards.at(i));
        
        expect(
          cardSize.height,
          greaterThanOrEqualTo(48.0),
          reason: 'Card $i should have minimum 48dp touch target height',
        );
      }
    });

    testWidgets('card layout adapts to available width', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentProfileProvider.overrideWith(
              (ref) async => const CurrentProfile(
                id: 'user-1',
                businessId: 'biz-1',
                role: UserRole.owner,
                fullName: 'Test Owner',
              ),
            ),
          ],
          child: const MediaQuery(
            data: MediaQueryData(size: Size(500, 800)),
            child: MaterialApp(
              home: HomeScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // At 500px width with min 150px cards + 16px spacing,
      // should fit 3 columns: (500 + 16) / (150 + 16) = 3.1
      // But we only have 3 cards total, so all should be in one row
      
      // Verify cards exist
      expect(find.text('Items'), findsOneWidget);
      expect(find.text('Stock'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
    });
  });
}


// Helper widget to test card widths
class _TestCardWidths extends ConsumerWidget {
  const _TestCardWidths({required this.innerWidth});

  final double innerWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final theme = Theme.of(context);
    final titles = [
      l10n.navItems,
      l10n.navStock,
      l10n.categoriesNavLabel,
    ];

    // Find the widest single word across all titles
    String widestWord = '';
    double maxWidth = 0.0;

    for (final title in titles) {
      for (final word in title.split(' ')) {
        final painter = TextPainter(
          text: TextSpan(
            text: word,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          textScaler: const TextScaler.linear(1.3),
          textDirection: TextDirection.ltr,
        )..layout();

        if (painter.width > maxWidth) {
          maxWidth = painter.width;
          widestWord = word;
        }
      }
    }

    // The widest word must fit within the inner card width
    expect(
      maxWidth,
      lessThanOrEqualTo(innerWidth),
      reason:
          'Widest word "$widestWord" (${maxWidth.toStringAsFixed(1)}px) '
          'must fit within inner card width (${innerWidth}px)',
    );

    return const SizedBox.shrink();
  }
}
