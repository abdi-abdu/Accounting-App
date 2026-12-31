import 'dart:async';

import 'package:accountant_app/core/auth/auth_repository.dart';
import 'package:accountant_app/core/auth/session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

void main() {
  group('PasswordRecoveryNotifier', () {
    test('initial state is false', () {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => const Stream.empty()),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(isPasswordRecoveryProvider), false);
    });

    test('sets recovery state to true when passwordRecovery event fires', () async {
      final authStateController = StreamController<sb.AuthState>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => authStateController.stream),
        ],
      );
      addTearDown(() {
        authStateController.close();
        container.dispose();
      });

      // Read provider first to initialize and register listener
      expect(container.read(isPasswordRecoveryProvider), false);

      // Emit passwordRecovery event
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.passwordRecovery,
          sb.Session(
            accessToken: 'test-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      // Wait for listener to process
      await Future.delayed(const Duration(milliseconds: 10));

      expect(container.read(isPasswordRecoveryProvider), true);
    });

    test('keeps recovery state true after tokenRefreshed event', () async {
      final authStateController = StreamController<sb.AuthState>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => authStateController.stream),
        ],
      );
      addTearDown(() {
        authStateController.close();
        container.dispose();
      });

      // Read provider first to initialize and register listener
      expect(container.read(isPasswordRecoveryProvider), false);

      // Emit passwordRecovery event
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.passwordRecovery,
          sb.Session(
            accessToken: 'test-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 10));
      expect(container.read(isPasswordRecoveryProvider), true);

      // Emit tokenRefreshed event (simulates token refresh during recovery)
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.tokenRefreshed,
          sb.Session(
            accessToken: 'refreshed-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 10));

      // Recovery state should STILL be true
      expect(container.read(isPasswordRecoveryProvider), true);
    });

    test('clears recovery state on signedOut event', () async {
      final authStateController = StreamController<sb.AuthState>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => authStateController.stream),
        ],
      );
      addTearDown(() {
        authStateController.close();
        container.dispose();
      });

      // Read provider first to initialize and register listener
      expect(container.read(isPasswordRecoveryProvider), false);

      // Establish recovery state
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.passwordRecovery,
          sb.Session(
            accessToken: 'test-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 10));
      expect(container.read(isPasswordRecoveryProvider), true);

      // Sign out
      authStateController.add(
        sb.AuthState(sb.AuthChangeEvent.signedOut, null),
      );

      await Future.delayed(const Duration(milliseconds: 10));

      // Recovery state should be cleared
      expect(container.read(isPasswordRecoveryProvider), false);
    });

    test('clears recovery state on signedIn event (after password update)', () async {
      final authStateController = StreamController<sb.AuthState>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => authStateController.stream),
          authRepositoryProvider.overrideWith((_) => _FakeAuthRepository()),
        ],
      );
      addTearDown(() {
        authStateController.close();
        container.dispose();
      });

      // Read provider first to initialize and register listener
      expect(container.read(isPasswordRecoveryProvider), false);

      // Establish recovery state
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.passwordRecovery,
          sb.Session(
            accessToken: 'test-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 10));
      expect(container.read(isPasswordRecoveryProvider), true);

      // Password update triggers signedIn event
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.signedIn,
          sb.Session(
            accessToken: 'new-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 10));

      // Recovery state should be cleared after sign-in
      expect(container.read(isPasswordRecoveryProvider), false);
    });

    test('clearRecoveryState method manually clears state', () async {
      final authStateController = StreamController<sb.AuthState>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => authStateController.stream),
        ],
      );
      addTearDown(() {
        authStateController.close();
        container.dispose();
      });

      // Read provider first to initialize and register listener
      expect(container.read(isPasswordRecoveryProvider), false);

      // Establish recovery state
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.passwordRecovery,
          sb.Session(
            accessToken: 'test-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 10));
      expect(container.read(isPasswordRecoveryProvider), true);

      // Manually clear
      container.read(isPasswordRecoveryProvider.notifier).clearRecoveryState();

      expect(container.read(isPasswordRecoveryProvider), false);
    });

    test('ordinary signedIn event does not establish recovery state', () async {
      final authStateController = StreamController<sb.AuthState>();

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => authStateController.stream),
        ],
      );
      addTearDown(() {
        authStateController.close();
        container.dispose();
      });

      // Read provider first to initialize and register listener
      expect(container.read(isPasswordRecoveryProvider), false);

      // Emit ordinary signedIn event (normal login)
      authStateController.add(
        sb.AuthState(
          sb.AuthChangeEvent.signedIn,
          sb.Session(
            accessToken: 'test-token',
            tokenType: 'bearer',
            user: sb.User(
              id: 'test-user-id',
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: DateTime.now().toIso8601String(),
            ),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 10));

      // Should NOT establish recovery state
      expect(container.read(isPasswordRecoveryProvider), false);
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  sb.User? get currentUser => sb.User(
        id: 'test-user-id',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
