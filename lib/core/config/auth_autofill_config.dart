/// Autofill mode for authentication screens.
enum AuthAutofillMode {
  /// No AutofillGroup and no autofillHints on any auth field.
  none,
  
  /// autofillHints only on email fields, no AutofillGroup.
  email,
  
  /// autofillHints on every field, no AutofillGroup.
  hints,
  
  /// AutofillGroup plus hints (maximum browser integration).
  full,
}

/// Parse autofill mode from environment variable.
AuthAutofillMode _parseAutofillMode(String value) {
  switch (value.toLowerCase()) {
    case 'email':
      return AuthAutofillMode.email;
    case 'hints':
      return AuthAutofillMode.hints;
    case 'full':
      return AuthAutofillMode.full;
    case 'none':
    default:
      return AuthAutofillMode.none;
  }
}

/// Configuration for auth field autofill behavior.
/// 
/// Default is 'none' to avoid Flutter web autofill freeze bug.
/// 
/// To test other modes:
/// flutter run -d web-server --web-port=8080 --dart-define=AUTH_AUTOFILL_MODE=email
/// flutter run -d web-server --web-port=8080 --dart-define=AUTH_AUTOFILL_MODE=hints
/// flutter run -d web-server --web-port=8080 --dart-define=AUTH_AUTOFILL_MODE=full
const AuthAutofillMode kAuthAutofillMode = AuthAutofillMode.none;

/// Runtime autofill mode (reads from environment at startup).
final AuthAutofillMode runtimeAuthAutofillMode = _parseAutofillMode(
  const String.fromEnvironment('AUTH_AUTOFILL_MODE', defaultValue: 'none'),
);
