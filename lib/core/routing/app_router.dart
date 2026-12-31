import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/dashboard/presentation/screens/home_screen.dart';
import '../../features/items/presentation/screens/items_screen.dart';
import '../../features/more/presentation/screens/more_screen.dart';
import '../../features/onboarding/presentation/screens/business_setup_screen.dart';
import '../../features/onboarding/presentation/screens/forgot_password_screen.dart';
import '../../features/onboarding/presentation/screens/login_screen.dart';
import '../../features/onboarding/presentation/screens/reset_password_screen.dart';
import '../../features/onboarding/presentation/screens/signup_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/stock/presentation/screens/stock_screen.dart';
import '../auth/session_state.dart';
import '../navigation/app_shell.dart';
import '../theme/app_tokens.dart';

/// App router with StatefulShellRoute for authenticated shell routes.
/// Shell routes (/home, /items, /stock, /more, /categories) show NavigationBar
/// on compact widths and NavigationRail on wider screens.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileAsync = ref.watch(currentProfileProvider);
  final isPasswordRecovery = ref.watch(isPasswordRecoveryProvider);

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/home'),
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: '/reset-password', builder: (context, state) => const ResetPasswordScreen()),
      GoRoute(path: '/business-setup', builder: (context, state) => const BusinessSetupScreen()),

      // Shell routes: authenticated screens with navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(child: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/items',
                builder: (context, state) => const ItemsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stock',
                builder: (context, state) => const StockScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
              // Categories highlights "More" in navigation
              GoRoute(
                path: '/categories',
                builder: (context, state) => const CategoriesScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => _ErrorScreen(error: state.error),
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull?.session != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/signup';
      final isSplash = loc == '/splash';
      final isBusinessSetup = loc == '/business-setup';
      final isForgotPassword = loc == '/forgot-password';
      final isResetPassword = loc == '/reset-password';

      // Still resolving auth state on first load — stay on splash.
      if (authState.isLoading && isSplash) return null;

      // Password recovery routes handling
      if (isForgotPassword || isResetPassword) {
        // If auth state is still loading and we're on reset-password,
        // wait for initialization to complete before redirecting.
        // This prevents race condition where router evaluates before
        // Supabase SDK finishes processing the recovery deep link.
        if (isResetPassword && authState.isLoading) {
          return null; // Stay on reset-password while auth initializes
        }

        // If in password recovery session, allow /reset-password
        if (isPasswordRecovery && isResetPassword) return null;

        // Allow /forgot-password for anyone
        if (isForgotPassword) return null;

        // If logged in normally (not recovery), redirect to home
        // This prevents normal authenticated users from accessing reset screen
        if (isLoggedIn && !isPasswordRecovery && isResetPassword) return '/home';

        // Allow unauthenticated access to both routes
        if (!isLoggedIn) return null;
      }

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
            const Icon(Icons.error_outline, size: 48, color: AppTokens.error),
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
