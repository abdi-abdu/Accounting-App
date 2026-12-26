import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:accountant_app/features/onboarding/data/auth_error_mapper.dart';
import 'package:accountant_app/features/onboarding/domain/auth_failure.dart';

void main() {
  group('mapAuthError', () {
    test('maps AuthException with invalid credentials message', () {
      const error = AuthException('Invalid login credentials');
      expect(mapAuthError(error), AuthFailure.invalidCredentials);
    });

    test('maps AuthException with invalid email or password message', () {
      const error = AuthException('invalid email or password');
      expect(mapAuthError(error), AuthFailure.invalidCredentials);
    });

    test('maps AuthException with email not confirmed message', () {
      const error = AuthException('Email not confirmed');
      expect(mapAuthError(error), AuthFailure.emailNotConfirmed);
    });

    test('maps AuthException with confirm your email message', () {
      const error = AuthException('Please confirm your email');
      expect(mapAuthError(error), AuthFailure.emailNotConfirmed);
    });

    test('maps AuthException with user already registered message', () {
      const error = AuthException('User already registered');
      expect(mapAuthError(error), AuthFailure.userAlreadyExists);
    });

    test('maps AuthException with already registered message', () {
      const error = AuthException('already registered');
      expect(mapAuthError(error), AuthFailure.userAlreadyExists);
    });

    test('maps AuthException with weak password message', () {
      const error = AuthException('Password is too weak');
      expect(mapAuthError(error), AuthFailure.weakPassword);
    });

    test('maps AuthException with short password message', () {
      const error = AuthException('Password is too short');
      expect(mapAuthError(error), AuthFailure.weakPassword);
    });

    test('maps AuthException with rate limit message', () {
      const error = AuthException('Rate limit exceeded');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps AuthException with too many message', () {
      const error = AuthException('Too many requests');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps AuthException with code weak_password', () {
      const error = AuthException('Password should be at least 6 characters', 
        statusCode: '422', code: 'weak_password');
      expect(mapAuthError(error), AuthFailure.weakPassword);
    });

    test('maps AuthException with code user_already_exists', () {
      const error = AuthException('User already registered', 
        statusCode: '422', code: 'user_already_exists');
      expect(mapAuthError(error), AuthFailure.userAlreadyExists);
    });

    test('maps AuthException with code email_exists', () {
      const error = AuthException('Email exists', 
        statusCode: '422', code: 'email_exists');
      expect(mapAuthError(error), AuthFailure.userAlreadyExists);
    });

    test('maps AuthException with code invalid_credentials', () {
      const error = AuthException('Invalid login credentials', 
        statusCode: '400', code: 'invalid_credentials');
      expect(mapAuthError(error), AuthFailure.invalidCredentials);
    });

    test('maps AuthException with code email_not_confirmed', () {
      const error = AuthException('Email not confirmed', 
        statusCode: '400', code: 'email_not_confirmed');
      expect(mapAuthError(error), AuthFailure.emailNotConfirmed);
    });

    test('maps AuthException with code over_request_rate_limit', () {
      const error = AuthException('Too many requests', 
        statusCode: '429', code: 'over_request_rate_limit');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps AuthException with code over_email_send_rate_limit', () {
      const error = AuthException('Email rate limit', 
        statusCode: '429', code: 'over_email_send_rate_limit');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps AuthException with status code 403 and email confirm', () {
      const error = AuthException('Email not confirmed', statusCode: '403');
      expect(mapAuthError(error), AuthFailure.emailNotConfirmed);
    });

    test('maps AuthException with status code 429', () {
      const error = AuthException('Too many attempts', statusCode: '429');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps AuthRetryableFetchException to network failure', () {
      final error = AuthRetryableFetchException(
        message: 'ClientException: Failed to fetch',
        statusCode: null,
      );
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps http.ClientException to network failure', () {
      final error = http.ClientException('Failed to fetch');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps generic error with Failed to fetch to network failure', () {
      final error = Exception('ClientException: Failed to fetch');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps generic error with NetworkError to network failure', () {
      final error = Exception('NetworkError: Connection lost');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps generic error with ERR_INTERNET_DISCONNECTED to network failure', () {
      final error = Exception('ERR_INTERNET_DISCONNECTED');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps generic error with XMLHttpRequest to network failure', () {
      final error = Exception('XMLHttpRequest error');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps SocketException to network failure', () {
      const error = SocketException('No internet');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps TimeoutException to network failure', () {
      final error = TimeoutException('Request timeout');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps HttpException to network failure', () {
      const error = HttpException('Connection failed');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps generic error with network keyword to network failure', () {
      final error = Exception('Network error occurred');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps generic error with socket keyword to network failure', () {
      final error = Exception('Socket connection failed');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps generic error with timeout keyword to network failure', () {
      final error = Exception('Connection timeout');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps unknown AuthException to unknown failure', () {
      const error = AuthException('Some unknown error');
      expect(mapAuthError(error), AuthFailure.unknown);
    });

    test('maps generic exception to unknown failure', () {
      final error = Exception('Unexpected error');
      expect(mapAuthError(error), AuthFailure.unknown);
    });
  });

  group('isExistingUserResponse', () {
    test('returns false when user is null', () {
      final response = AuthResponse(user: null, session: null);
      expect(isExistingUserResponse(response), false);
    });

    test('returns false when identities is null', () {
      const user = User(
        id: '123',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2024-01-01',
        identities: null,
      );
      final response = AuthResponse(user: user, session: null);
      expect(isExistingUserResponse(response), false);
    });

    test('returns true when user has empty identities list', () {
      const user = User(
        id: '123',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2024-01-01',
        identities: [],
      );
      final response = AuthResponse(user: user, session: null);
      expect(isExistingUserResponse(response), true);
    });

    test('returns false when user has non-empty identities list', () {
      const user = User(
        id: '123',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2024-01-01',
        identities: [
          UserIdentity(
            id: 'id1',
            userId: '123',
            identityData: {},
            identityId: 'identity1',
            provider: 'email',
            createdAt: '2024-01-01',
            lastSignInAt: '2024-01-01',
          ),
        ],
      );
      final response = AuthResponse(user: user, session: null);
      expect(isExistingUserResponse(response), false);
    });
  });
}
