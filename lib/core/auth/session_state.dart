import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shared_models/user_role.dart';
import '../network/supabase_client_provider.dart';
import 'auth_repository.dart';

/// Streams raw Supabase auth state (signed in / signed out / token refreshed).
/// The router (core/routing/app_router.dart) watches this to redirect
/// between the login and home flows.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).onAuthStateChange;
});

/// Notifier that tracks whether the app is in a password recovery session.
/// This state persists across auth events until explicitly cleared.
class PasswordRecoveryNotifier extends Notifier<bool> {
  @override
  bool build() {
    // Listen to auth state changes
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
      next.whenData((authState) {
        final event = authState.event;

        // Establish recovery state when passwordRecovery event fires
        if (event == AuthChangeEvent.passwordRecovery) {
          state = true;
        }

        // Clear recovery state on sign out
        else if (event == AuthChangeEvent.signedOut) {
          state = false;
        }

        // Clear recovery state after successful sign-in following password update
        else if (event == AuthChangeEvent.signedIn && state == true) {
          // Password update triggers signedIn - clear recovery state
          final user = ref.read(authRepositoryProvider).currentUser;
          if (user != null) {
            state = false;
          }
        }
      });
    });

    // Initial state is false (not in recovery)
    return false;
  }

  /// Manually clear recovery state (called after successful password update)
  void clearRecoveryState() {
    state = false;
  }
}

/// Provides true when the app is in a password recovery session.
/// This is a temporary authenticated state that allows password updates but
/// should not grant access to the main app.
///
/// Unlike the previous event-based implementation, this persists across
/// auth events like tokenRefreshed until explicitly cleared.
final isPasswordRecoveryProvider = NotifierProvider<PasswordRecoveryNotifier, bool>(
  PasswordRecoveryNotifier.new,
);

/// A minimal read model for "who is logged in and what can they do" —
/// role and business_id come from the `profiles` table, which itself
/// mirrors the JWT claims set by the custom_access_token_hook (Module 7 §9).
class CurrentProfile {
  const CurrentProfile({
    required this.id,
    required this.businessId,
    required this.role,
    required this.fullName,
  });

  final String id;
  final String? businessId; // null only for super_admin
  final UserRole role;
  final String fullName;
}

/// Fetches the current user's profile row. Returns null if signed out or if
/// no profile row exists yet (e.g. immediately after sign-up, before business
/// setup completes).
///
/// NOTE: the profiles query is gated by RLS policies that read app_role and
/// business_id from the JWT. If the session token predates the profile being
/// created, the RLS check will silently return zero rows. Always call
/// supabase.auth.refreshSession() after any action that creates or changes the
/// user's business or role before expecting this provider to resolve correctly.
///
/// Re-fetches whenever auth state changes (covers the refreshSession() case
/// because a token refresh emits a tokenRefreshed AuthState event).
final currentProfileProvider = FutureProvider<CurrentProfile?>((ref) async {
  ref.watch(authStateProvider);
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;

  if (user == null) return null;

  // maybeSingle() returns null when no row matches instead of throwing.
  // This keeps the router in /business-setup (hasProfile == false) rather
  // than crashing while the token is still stale or before setup completes.
  final row = await client
      .from('profiles')
      .select()
      .eq('id', user.id)
      .maybeSingle();

  if (row == null) return null;

  return CurrentProfile(
    id: row['id'] as String,
    businessId: row['business_id'] as String?,
    role: UserRole.fromString(row['role'] as String),
    fullName: row['full_name'] as String,
  );
});
