import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_repository.dart';
import '../../../../core/config/auth_autofill_config.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../../core/widgets/responsive_content.dart';
import '../../data/auth_error_mapper.dart';
import '../../domain/auth_failure.dart';

/// UC-01, part 1: creates the auth user. After this, Supabase sends a
/// confirmation email; the person must click it, then sign in normally,
/// at which point the router sends them to /business-setup automatically
/// (see app_router.dart) since they'll have no profile row yet.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, this.autofillMode});

  final AuthAutofillMode? autofillMode;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  bool _isLoading = false;
  AuthFailure? _authFailure;
  String? _clientValidationError;
  bool _checkEmailShown = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(_onEmailFocusChanged);
    _passwordFocusNode.addListener(_onPasswordFocusChanged);
    _confirmPasswordFocusNode.addListener(_onConfirmPasswordFocusChanged);
  }

  @override
  void dispose() {
    _emailFocusNode.removeListener(_onEmailFocusChanged);
    _passwordFocusNode.removeListener(_onPasswordFocusChanged);
    _confirmPasswordFocusNode.removeListener(_onConfirmPasswordFocusChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  void _onEmailFocusChanged() {
    // Focus listener kept for future debugging if needed
  }

  void _onPasswordFocusChanged() {
    // Focus listener kept for future debugging if needed
  }

  void _onConfirmPasswordFocusChanged() {
    // Focus listener kept for future debugging if needed
  }

  AuthAutofillMode get _effectiveAutofillMode =>
      widget.autofillMode ?? runtimeAuthAutofillMode;

  String? _validateEmail(String email) {
    final l10n = ref.read(appL10nProvider);
    if (email.isEmpty) {
      return l10n.authErrorEmailRequired;
    }
    // Basic email validation
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(email)) {
      return l10n.authErrorEmailInvalid;
    }
    return null;
  }

  String? _validatePassword(String password) {
    final l10n = ref.read(appL10nProvider);
    if (password.length < 6) {
      return l10n.authErrorPasswordTooShort;
    }
    return null;
  }

  Future<void> _signUp() async {
    final l10n = ref.read(appL10nProvider);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Client-side validation
    final emailError = _validateEmail(email);
    if (emailError != null) {
      setState(() => _clientValidationError = emailError);
      return;
    }

    final passwordError = _validatePassword(password);
    if (passwordError != null) {
      setState(() => _clientValidationError = passwordError);
      return;
    }

    if (password != confirmPassword) {
      setState(() => _clientValidationError = l10n.passwordsDontMatch);
      return;
    }

    setState(() {
      _isLoading = true;
      _authFailure = null;
      _clientValidationError = null;
    });
    
    try {
      final response = await ref.read(authRepositoryProvider).signUp(
            email: email,
            password: password,
          );
      
      if (mounted) {
        // Check if this is an existing user (empty identities)
        if (isExistingUserResponse(response)) {
          setState(() => _authFailure = AuthFailure.userAlreadyExists);
        } else {
          setState(() => _checkEmailShown = true);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('[Auth Error] $e');
      }
      if (mounted) {
        setState(() => _authFailure = mapAuthError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getErrorMessage(AuthFailure failure) {
    final l10n = ref.read(appL10nProvider);
    switch (failure) {
      case AuthFailure.invalidCredentials:
        return l10n.authErrorInvalidCredentials;
      case AuthFailure.emailNotConfirmed:
        return l10n.authErrorEmailNotConfirmed;
      case AuthFailure.userAlreadyExists:
        return l10n.authErrorUserAlreadyExists;
      case AuthFailure.weakPassword:
        return l10n.authErrorWeakPassword;
      case AuthFailure.rateLimited:
        return l10n.authErrorRateLimited;
      case AuthFailure.network:
        return l10n.authErrorNetwork;
      case AuthFailure.unknown:
        return l10n.authErrorUnknown;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);

    if (_checkEmailShown) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.checkEmailTitle),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: ResponsiveContent(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.mark_email_read_outlined, size: 48),
                  const SizedBox(height: AppTokens.spacing16),
                  Text(
                    l10n.checkEmailBody(_emailController.text.trim()),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTokens.spacing20),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(l10n.alreadyHaveAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.signUpTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContent(
            child: _shouldWrapInAutofillGroup()
                ? AutofillGroup(
                    // Signals the platform to cancel autofill when the AutofillGroup
                    // is disposed. Does NOT dispose on every setState — only when
                    // the widget itself is removed from the tree.
                    onDisposeAction: AutofillContextAction.cancel,
                    child: _buildForm(l10n),
                  )
                : _buildForm(l10n),
          ),
        ),
      ),
    );
  }

  bool _shouldWrapInAutofillGroup() {
    return _effectiveAutofillMode == AuthAutofillMode.full;
  }

  List<String>? _emailHints() {
    final mode = _effectiveAutofillMode;
    if (mode == AuthAutofillMode.email ||
        mode == AuthAutofillMode.hints ||
        mode == AuthAutofillMode.full) {
      return const [AutofillHints.email];
    }
    return null;
  }

  List<String>? _passwordHints() {
    final mode = _effectiveAutofillMode;
    if (mode == AuthAutofillMode.hints || mode == AuthAutofillMode.full) {
      return const [AutofillHints.newPassword];
    }
    return null;
  }

  Widget _buildForm(dynamic l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppTokens.spacing24),
        const LanguageSelector(showLabel: false),
        const SizedBox(height: AppTokens.spacing32),
        TextField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          decoration: InputDecoration(labelText: l10n.emailLabel),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: _emailHints(),
          onSubmitted: (_) => _passwordFocusNode.requestFocus(),
        ),
        const SizedBox(height: AppTokens.spacing12),
        TextField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          decoration: InputDecoration(
            labelText: l10n.passwordLabel,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              tooltip: _obscurePassword
                  ? l10n.passwordVisibilityShow
                  : l10n.passwordVisibilityHide,
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.next,
          autofillHints: _passwordHints(),
          onSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
        ),
        const SizedBox(height: AppTokens.spacing12),
        TextField(
          controller: _confirmPasswordController,
          focusNode: _confirmPasswordFocusNode,
          decoration: InputDecoration(
            labelText: l10n.confirmPasswordLabel,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              tooltip: _obscureConfirmPassword
                  ? l10n.passwordVisibilityShow
                  : l10n.passwordVisibilityHide,
              onPressed: () {
                setState(() =>
                    _obscureConfirmPassword = !_obscureConfirmPassword);
              },
            ),
          ),
          obscureText: _obscureConfirmPassword,
          textInputAction: TextInputAction.done,
          autofillHints: _passwordHints(),
          onSubmitted: (_) => _signUp(),
        ),
        const SizedBox(height: AppTokens.spacing20),
        if (_clientValidationError != null) ...[
          ErrorBanner(message: _clientValidationError!),
          const SizedBox(height: AppTokens.spacing12),
        ],
        if (_authFailure != null) ...[
          ErrorBanner(message: _getErrorMessage(_authFailure!)),
          if (_authFailure == AuthFailure.userAlreadyExists)
            TextButton(
              onPressed: () => context.go('/login'),
              child: Text(l10n.alreadyHaveAccount),
            ),
          const SizedBox(height: AppTokens.spacing12),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isLoading ? null : _signUp,
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.signUpButton),
          ),
        ),
        const SizedBox(height: AppTokens.spacing12),
        if (_authFailure != AuthFailure.userAlreadyExists)
          TextButton(
            onPressed: () => context.go('/login'),
            child: Text(l10n.alreadyHaveAccount),
          ),
        const SizedBox(height: AppTokens.spacing24),
      ],
    );
  }
}