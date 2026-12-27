import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/config/auth_autofill_config.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/responsive_content.dart';
import '../../data/auth_error_mapper.dart';
import '../../data/business_setup_repository.dart';
import '../../domain/auth_failure.dart';

/// UC-01, part 2: shown when someone is logged in but has no `profiles`
/// row yet (router sends them here automatically — see app_router.dart).
/// On success, invalidates currentProfileProvider so the router's redirect
/// logic re-evaluates and sends them to /home on its own.
class BusinessSetupScreen extends ConsumerStatefulWidget {
  const BusinessSetupScreen({super.key, this.autofillMode});

  final AuthAutofillMode? autofillMode;

  @override
  ConsumerState<BusinessSetupScreen> createState() =>
      _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends ConsumerState<BusinessSetupScreen> {
  final _businessNameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _businessNameFocusNode = FocusNode();
  final _fullNameFocusNode = FocusNode();
  bool _isLoading = false;
  AuthFailure? _authFailure;
  String? _clientValidationError;

  @override
  void initState() {
    super.initState();
    _businessNameFocusNode.addListener(_onBusinessNameFocusChanged);
    _fullNameFocusNode.addListener(_onFullNameFocusChanged);
  }

  @override
  void dispose() {
    _businessNameFocusNode.removeListener(_onBusinessNameFocusChanged);
    _fullNameFocusNode.removeListener(_onFullNameFocusChanged);
    _businessNameController.dispose();
    _fullNameController.dispose();
    _businessNameFocusNode.dispose();
    _fullNameFocusNode.dispose();
    super.dispose();
  }

  void _onBusinessNameFocusChanged() {
    // Focus listener kept for future debugging if needed
  }

  void _onFullNameFocusChanged() {
    // Focus listener kept for future debugging if needed
  }

  AuthAutofillMode get _effectiveAutofillMode =>
      widget.autofillMode ?? runtimeAuthAutofillMode;

  Future<void> _submit() async {
    final l10n = ref.read(appL10nProvider);
    final businessName = _businessNameController.text.trim();
    final fullName = _fullNameController.text.trim();

    // Client-side validation
    if (businessName.isEmpty) {
      setState(() => _clientValidationError = l10n.authErrorBusinessNameRequired);
      return;
    }
    if (fullName.isEmpty) {
      setState(() => _clientValidationError = l10n.authErrorFullNameRequired);
      return;
    }

    setState(() {
      _isLoading = true;
      _authFailure = null;
      _clientValidationError = null;
    });
    
    try {
      await ref.read(businessSetupRepositoryProvider).completeSetup(
            businessName: businessName,
            fullName: fullName,
          );
      ref.invalidate(currentProfileProvider);
      // No manual navigation — the router's redirect logic (app_router.dart)
      // watches currentProfileProvider and will send them to /home once
      // this resolves to a non-null profile.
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.businessSetupTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContent(
            child: _shouldWrapInAutofillGroup()
                ? AutofillGroup(child: _buildForm(l10n))
                : _buildForm(l10n),
          ),
        ),
      ),
    );
  }

  bool _shouldWrapInAutofillGroup() {
    return _effectiveAutofillMode == AuthAutofillMode.full;
  }

  List<String>? _nameHints() {
    final mode = _effectiveAutofillMode;
    if (mode == AuthAutofillMode.hints || mode == AuthAutofillMode.full) {
      return const [AutofillHints.name];
    }
    return null;
  }

  Widget _buildForm(dynamic l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppTokens.spacing32),
        TextField(
          controller: _businessNameController,
          focusNode: _businessNameFocusNode,
          decoration: InputDecoration(
            labelText: l10n.businessNameLabel,
          ),
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (_) => _fullNameFocusNode.requestFocus(),
        ),
        const SizedBox(height: AppTokens.spacing12),
        TextField(
          controller: _fullNameController,
          focusNode: _fullNameFocusNode,
          decoration: InputDecoration(
            labelText: l10n.fullNameLabel,
          ),
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          autofillHints: _nameHints(),
          onSubmitted: (_) => _submit(),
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
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.completeSetupButton),
          ),
        ),
        const SizedBox(height: AppTokens.spacing24),
      ],
    );
  }
}