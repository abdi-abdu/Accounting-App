import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/supabase_client_provider.dart';

/// Thin wrapper around Supabase Auth.
class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  Future<AuthResponse> signIn({required String email, required String password}) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  /// UC-01, part 1: creates the auth user. Supabase sends a confirmation
  /// email automatically (default project setting). No `businesses` or
  /// `profiles` row exists yet — that happens after the person confirms
  /// their email and logs in, via BusinessSetupRepository.
  Future<AuthResponse> signUp({required String email, required String password}) {
    return _client.auth.signUp(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// Sends a password reset email to the specified address.
  /// The email will contain a link that redirects to the app's current origin
  /// plus /reset-password, where the user can set a new password.
  ///
  /// For web, uses the current window location origin. The redirect URL is
  /// constructed dynamically to work in both development and production.
  Future<void> resetPasswordForEmail(String email) async {
    // On web, construct redirect URL from current origin
    String? redirectTo;
    if (kIsWeb) {
      // Use window.location.origin + /reset-password
      // This works in both dev (http://localhost:XXXX) and production
      redirectTo = '${Uri.base.origin}/reset-password';
    }

    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: redirectTo,
    );
  }

  /// Updates the current user's password.
  /// Requires an active recovery session (after clicking the reset link)
  /// or an authenticated user session.
  Future<UserResponse> updatePassword(String newPassword) {
    return _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});