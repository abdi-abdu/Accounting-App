import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_failure.dart';

/// Maps authentication errors to [AuthFailure] enum values.
/// Pure function: no side effects, deterministic output.
AuthFailure mapAuthError(Object error) {
  if (kDebugMode) {
    debugPrint('[Auth Error] $error');
  }

  // (d) Network failures FIRST (before AuthException, since AuthRetryableFetchException extends AuthException)
  if (error is AuthRetryableFetchException ||
      error is SocketException ||
      error is TimeoutException ||
      error is HttpException ||
      error is http.ClientException) {
    return AuthFailure.network;
  }

  // AuthException and its subclasses from gotrue
  if (error is AuthException) {
    final message = error.message.toLowerCase();
    final code = error.code;
    final statusCode = error.statusCode != null ? int.tryParse(error.statusCode!) : null;

    // (a) Check the `code` field first (Supabase error codes)
    if (code != null) {
      if (code == 'invalid_credentials') {
        return AuthFailure.invalidCredentials;
      }
      if (code == 'email_not_confirmed') {
        return AuthFailure.emailNotConfirmed;
      }
      if (code == 'user_already_exists' || code == 'email_exists') {
        return AuthFailure.userAlreadyExists;
      }
      if (code == 'weak_password') {
        return AuthFailure.weakPassword;
      }
      if (code == 'over_request_rate_limit' || code == 'over_email_send_rate_limit') {
        return AuthFailure.rateLimited;
      }
    }

    // (b) Check statusCode
    if (statusCode == 429) {
      return AuthFailure.rateLimited;
    }

    // (c) Fall back to case-insensitive message text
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
        message.contains('already registered') ||
        message.contains('user already exists') ||
        message.contains('already exists')) {
      return AuthFailure.userAlreadyExists;
    }

    if (message.contains('password') &&
        (message.contains('weak') ||
            message.contains('short') ||
            message.contains('strength') ||
            message.contains('validation failed'))) {
      return AuthFailure.weakPassword;
    }

    if (message.contains('rate limit') || message.contains('too many')) {
      return AuthFailure.rateLimited;
    }

    return AuthFailure.unknown;
  }

  // Check string representation for network-related keywords
  final errorString = error.toString().toLowerCase();
  if (errorString.contains('failed to fetch') ||
      errorString.contains('networkerror') ||
      errorString.contains('err_internet_disconnected') ||
      errorString.contains('xmlhttprequest') ||
      errorString.contains('network') ||
      errorString.contains('socket') ||
      errorString.contains('timeout') ||
      errorString.contains('connection')) {
    return AuthFailure.network;
  }

  return AuthFailure.unknown;
}

/// Returns true if the AuthResponse indicates an existing user
/// (Supabase returns a user with empty identities when email is already registered and confirmed)
bool isExistingUserResponse(AuthResponse response) {
  final user = response.user;
  if (user == null) return false;
  final identities = user.identities;
  return identities != null && identities.isEmpty;
}
