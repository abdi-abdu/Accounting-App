import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:accountant_app/features/onboarding/data/auth_error_mapper.dart';
import 'package:accountant_app/features/onboarding/domain/auth_failure.dart';

void main() {
  group('mapAuthError', () {
    test('maps AuthException with invalid credentials message', () {
      final error = AuthException('Invalid login credentials');
      expect(mapAuthError(error), AuthFailure.invalidCredentials);
    });

    test('maps AuthException with invalid email or password message', () {
      final error = AuthException('invalid email or password');
      expect(mapAuthError(error), AuthFailure.invalidCredentials);
    });

    test('maps AuthException with email not confirmed message', () {
      final error = AuthException('Email not confirmed');
      expect(mapAuthError(error), AuthFailure.emailNotConfirmed);
    });

    test('maps AuthException with confirm your email message', () {
      final error = AuthException('Please confirm your email');
      expect(mapAuthError(error), AuthFailure.emailNotConfirmed);
    });

    test('maps AuthException with user already registered message', () {
      final error = AuthException('User already registered');
      expect(mapAuthError(error), AuthFailure.userAlreadyExists);
    });

    test('maps AuthException with already registered message', () {
      final error = AuthException('already registered');
      expect(mapAuthError(error), AuthFailure.userAlreadyExists);
    });

    test('maps AuthException with weak password message', () {
      final error = AuthException('Password is too weak');
      expect(mapAuthError(error), AuthFailure.weakPassword);
    });

    test('maps AuthException with short password message', () {
      final error = AuthException('Password is too short');
      expect(mapAuthError(error), AuthFailure.weakPassword);
    });

    test('maps AuthException with rate limit message', () {
      final error = AuthException('Rate limit exceeded');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps AuthException with too many message', () {
      final error = AuthException('Too many requests');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps AuthException with status code 400 and weak password', () {
      final error = AuthException('Password validation failed', statusCode: '400');
      expect(mapAuthError(error), AuthFailure.weakPassword);
    });

    test('maps AuthException with status code 400 and already exists', () {
      final error = AuthException('User already exists', statusCode: '400');
      expect(mapAuthError(error), AuthFailure.userAlreadyExists);
    });

    test('maps AuthException with status code 400 and invalid credentials', () {
      final error = AuthException('Invalid credentials', statusCode: '400');
      expect(mapAuthError(error), AuthFailure.invalidCredentials);
    });

    test('maps AuthException with status code 422', () {
      final error = AuthException('Some error', statusCode: '422');
      expect(mapAuthError(error), AuthFailure.invalidCredentials);
    });

    test('maps AuthException with status code 403 and email confirm', () {
      final error = AuthException('Email not confirmed', statusCode: '403');
      expect(mapAuthError(error), AuthFailure.emailNotConfirmed);
    });

    test('maps AuthException with status code 429', () {
      final error = AuthException('Too many attempts', statusCode: '429');
      expect(mapAuthError(error), AuthFailure.rateLimited);
    });

    test('maps SocketException to network failure', () {
      final error = const SocketException('No internet');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps TimeoutException to network failure', () {
      final error = TimeoutException('Request timeout');
      expect(mapAuthError(error), AuthFailure.network);
    });

    test('maps HttpException to network failure', () {
      final error = const HttpException('Connection failed');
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
      final error = AuthException('Some unknown error');
      expect(mapAuthError(error), AuthFailure.unknown);
    });

    test('maps generic exception to unknown failure', () {
      final error = Exception('Unexpected error');
      expect(mapAuthError(error), AuthFailure.unknown);
    });
  });
}
