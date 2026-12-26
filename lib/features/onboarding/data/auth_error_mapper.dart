import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_failure.dart';

/// Maps authentication errors to [AuthFailure] enum values.
/// Pure function: no side effects, deterministic output.
AuthFailure mapAuthError(Object error) {
  if (kDebugMode) {
    debugPrint('[Auth Error] $error');
  }

  // AuthException from supabase_flutter
  if (error is AuthException) {
    final message = error.message.toLowerCase();
    final statusCode = error.statusCode;

    // Check status code first
    if (statusCode != null) {
      if (statusCode == 400) {
        // 400 can be weak password, invalid credentials, or user already exists
        if (message.contains('weak') || message.contains('password')) {
          return AuthFailure.weakPassword;
        }
        if (message.contains('already') || message.contains('exist')) {
          return AuthFailure.userAlreadyExists;
        }
        if (message.contains('invalid') || message.contains('credentials')) {
          return AuthFailure.invalidCredentials;
        }
      }

      if (statusCode == 422 || statusCode == 403) {
        if (message.contains('email') && message.contains('confirm')) {
          return AuthFailure.emailNotConfirmed;
        }
        return AuthFailure.invalidCredentials;
      }

      if (statusCode == 429) {
        return AuthFailure.rateLimited;
      }
    }

    // Check message content for known patterns
    if (message.contains('invalid login') ||
        message.contains('invalid credentials') ||
        message.contains('invalid email or password')) {
      return AuthFailure.invalidCredentials;
    }

    if (message.contains('email not confirmed') ||
        message.contains('confirm your email')) {
      return AuthFailure.emailNotConfirmed;
    }

    if (message.contains('user already registered') ||
        message.contains('already registered')) {
      return AuthFailure.userAlreadyExists;
    }

    if (message.contains('password') &&
        (message.contains('weak') ||
            message.contains('short') ||
            message.contains('strength'))) {
      return AuthFailure.weakPassword;
    }

    if (message.contains('rate limit') || message.contains('too many')) {
      return AuthFailure.rateLimited;
    }

    return AuthFailure.unknown;
  }

  // SocketException, TimeoutException, etc (network errors)
  if (error is SocketException ||
      error is TimeoutException ||
      error is HttpException) {
    return AuthFailure.network;
  }

  // Check string representation for network-related keywords
  final errorString = error.toString().toLowerCase();
  if (errorString.contains('network') ||
      errorString.contains('socket') ||
      errorString.contains('timeout') ||
      errorString.contains('connection')) {
    return AuthFailure.network;
  }

  return AuthFailure.unknown;
}
