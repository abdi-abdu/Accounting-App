/// Authentication failure types mapped from various error sources.
enum AuthFailure {
  /// Invalid email or password (wrong credentials).
  invalidCredentials,

  /// Email exists but not confirmed yet.
  emailNotConfirmed,

  /// User already exists (sign-up with existing email).
  userAlreadyExists,

  /// Password does not meet strength requirements.
  weakPassword,

  /// Too many requests, rate limited.
  rateLimited,

  /// Network error (offline, timeout, etc).
  network,

  /// Unknown or unmapped error.
  unknown,
}
