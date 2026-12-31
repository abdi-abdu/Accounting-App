import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_repository.dart';
import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/language_selector.dart';
import '../../../../core/widgets/responsive_content.dart';
import '../../data/auth_error_mapper.dart';
import '../../domain/auth_failure.dart';

/// Screen for setting a new password after clicking a reset link.
/// Requires a valid recovery session established by Supabase when the user
/// follows the password reset link from their email.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  bool _isLoading = false;
  AuthFailure? _authFailure;
  String? _clientValidationError;
  bool _passwordUpdated = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  String? _validatePassword(String password) {
    final l10n = ref.read(appL10nProvider);
    if (password.length < 6) {
      return l10n.authErrorPasswordTooShort;
    }
    return null;
  }

  Future<void> _updatePassword() async {
    final l10n = ref.read(appL10nProvider);
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Client-side validation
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
      await ref.read(authRepositoryProvider).updatePassword(password);

      // Clear recovery state after successful password update
      ref.read(isPasswordRecoveryProvider.notifier).clearRecoveryState();

      if (mounted) {
        setState(() => _passwordUpdated = true);
      }
    } catch (e) {
      if (kDebugMode) {
        print('[Password Update Error] $e');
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
    final isRecoverySession = ref.watch(isPasswordRecoveryProvider);
    final authState = ref.watch(authStateProvider);

    // Show loading while auth state initializes (brief period after clicking recovery link)
    if (authState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.resetPasswordTitle),
          automaticallyImplyLeading: false,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Show success message after password update
    if (_passwordUpdated) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.resetPasswordTitle),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: ResponsiveContent(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_outline, size: 48, color: AppTokens.success),
                  const SizedBox(height: AppTokens.spacing16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing16),
                    child: Text(
                      l10n.resetPasswordSuccess,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spacing32),
                  FilledButton(
                    onPressed: () => context.go('/login'),
                    child: Text(l10n.resetPasswordBackToLogin),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Show expired/invalid session message if no recovery session exists
    if (!isRecoverySession) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.resetPasswordTitle),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: ResponsiveContent(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppTokens.error),
                  const SizedBox(height: AppTokens.spacing16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing16),
                    child: Text(
                      l10n.resetPasswordExpiredSession,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spacing32),
                  FilledButton(
                    onPressed: () => context.go('/forgot-password'),
                    child: Text(l10n.resetPasswordRequestNew),
                  ),
                  const SizedBox(height: AppTokens.spacing12),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(l10n.resetPasswordBackToLogin),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Show password input form with valid recovery session
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.resetPasswordTitle),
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
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                  decoration: InputDecoration(
                    labelText: l10n.resetPasswordNewPasswordLabel,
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
                  onSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
                ),
                const SizedBox(height: AppTokens.spacing12),
                TextField(
                  controller: _confirmPasswordController,
                  focusNode: _confirmPasswordFocusNode,
                  decoration: InputDecoration(
                    labelText: l10n.resetPasswordConfirmPasswordLabel,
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
                  onSubmitted: (_) => _updatePassword(),
                ),
                const SizedBox(height: AppTokens.spacing20),
                if (_clientValidationError != null) ...[
                  ErrorBanner(message: _clientValidationError!),
                  const SizedBox(height: AppTokens.spacing12),
                ],
                if (_authFailure != null) ...[
                  ErrorBanner(message: _getErrorMessage(_authFailure!)),
                  const SizedBox(height: AppTokens.spacing12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _updatePassword,
                    child: _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.resetPasswordSubmitButton),
                  ),
                ),
                const SizedBox(height: AppTokens.spacing12),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(l10n.resetPasswordBackToLogin),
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
