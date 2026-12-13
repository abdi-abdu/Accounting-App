import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/items/presentation/screens/items_screen.dart';
import '../../features/onboarding/presentation/screens/business_setup_screen.dart';
import '../../features/onboarding/presentation/screens/login_screen.dart';
import '../../features/onboarding/presentation/screens/signup_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/stock/presentation/screens/stock_screen.dart';
import '../../features/dashboard/presentation/screens/placeholder_home_screen.dart';
import '../auth/session_state.dart';

/// Phase 1 routing: adds sign-up (UC-01 part 1) and business setup
/// (UC-01 part 2) to the Phase 0 auth-only flow. Real role-based routing
/// (Owner vs Staff vs Super Admin landing screens) still comes later,
/// once actual dashboards exist.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileAsync = ref.watch(currentProfileProvider);

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/home'),
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
      GoRoute(path: '/business-setup', builder: (context, state) => const BusinessSetupScreen()),
      GoRoute(path: '/home', builder: (context, state) => const PlaceholderHomeScreen()),
      GoRoute(path: '/categories', builder: (context, state) => const CategoriesScreen()),
      GoRoute(path: '/items', builder: (context, state) => const ItemsScreen()),
      GoRoute(path: '/stock', builder: (context, state) => const StockScreen()),
    ],
    errorBuilder: (context, state) => _ErrorScreen(error: state.error),
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull?.session != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/signup';
      final isSplash = loc == '/splash';
      final isBusinessSetup = loc == '/business-setup';

      // Still resolving auth state on first load — stay on splash.
      if (authState.isLoading && isSplash) return null;

      if (!isLoggedIn) {
        return isAuthRoute ? null : '/login';
      }

      // Logged in from here — wait for the profile lookup before deciding,
      // to avoid a flash-redirect to business-setup while it's still loading.
      if (profileAsync.isLoading) return null;

      final hasProfile = profileAsync.valueOrNull != null;
      if (!hasProfile) {
        return isBusinessSetup ? null : '/business-setup';
      }

      // Has a profile already — keep them out of auth/setup screens.
      if (isAuthRoute || isBusinessSetup || isSplash) return '/home';

      return null;
    },
  );
});


/// Error screen shown when GoRouter cannot match a route.
class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.error});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Sorry, that page could not be found.'),
            const SizedBox(height: 8),
            if (error != null)
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go('/home'),
              icon: const Icon(Icons.home),
              label: const Text('Home'),
            ),
          ],
        ),
      ),
    );
  }
}
