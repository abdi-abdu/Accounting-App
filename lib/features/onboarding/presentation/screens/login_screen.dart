import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_repository.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../../core/widgets/responsive_content.dart';
import '../../data/auth_error_mapper.dart';
import '../../domain/auth_failure.dart';

/// Sign-in screen. See signup_screen.dart for account creation (UC-01).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _isLoading = false;
  AuthFailure? _authFailure;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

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

  Future<void> _signIn() async {
    final email = _emailController.text.trim();

    // Client-side validation
    final emailError = _validateEmail(email);
    if (emailError != null) {
      setState(() => _authFailure = AuthFailure.unknown);
      return;
    }

    setState(() {
      _isLoading = true;
      _authFailure = null;
    });
    try {
      await ref.read(authRepositoryProvider).signIn(
            email: email,
            password: _passwordController.text,
          );
      // Navigation happens automatically via the router's redirect logic.
    } catch (e) {
      if (mounted) {
        setState(() => _authFailure = mapAuthError(e));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.signInTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContent(
            child: AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Column(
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
                    autofillHints: const [AutofillHints.email],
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
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _signIn(),
                  ),
                  const SizedBox(height: AppTokens.spacing20),
                  if (_authFailure != null) ...[
                    ErrorBanner(message: _getErrorMessage(_authFailure!)),
                    const SizedBox(height: AppTokens.spacing12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _signIn,
                      child: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.signInButton),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spacing12),
                  TextButton(
                    onPressed: () => context.go('/signup'),
                    child: Text(l10n.noAccountYet),
                  ),
                  const SizedBox(height: AppTokens.spacing24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}