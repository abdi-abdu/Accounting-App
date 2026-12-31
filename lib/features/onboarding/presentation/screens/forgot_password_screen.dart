import 'package:flutter/foundation.dart';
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

/// Screen for requesting a password reset email.
/// Sends a reset link to the user's email address if the account exists.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _emailFocusNode = FocusNode();
  bool _isLoading = false;
  AuthFailure? _authFailure;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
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

  Future<void> _requestReset() async {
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
      await ref.read(authRepositoryProvider).resetPasswordForEmail(email);

      if (mounted) {
        // Always show generic success message, regardless of whether
        // the email exists. This prevents account enumeration.
        setState(() => _emailSent = true);
      }
    } catch (e) {
      if (kDebugMode) {
        print('[Password Reset Error] $e');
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

    if (_emailSent) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.forgotPasswordTitle),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing16),
                    child: Text(
                      l10n.forgotPasswordEmailSent,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spacing32),
                  FilledButton(
                    onPressed: () => context.go('/login'),
                    child: Text(l10n.forgotPasswordBackToLogin),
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
        title: Text(l10n.forgotPasswordTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContent(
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
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  enableSuggestions: false,
                  onSubmitted: (_) => _requestReset(),
                ),
                const SizedBox(height: AppTokens.spacing20),
                if (_authFailure != null) ...[
                  ErrorBanner(message: _getErrorMessage(_authFailure!)),
                  const SizedBox(height: AppTokens.spacing12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _requestReset,
                    child: _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.forgotPasswordButton),
                  ),
                ),
                const SizedBox(height: AppTokens.spacing12),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(l10n.forgotPasswordBackToLogin),
                ),
                const SizedBox(height: AppTokens.spacing24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
