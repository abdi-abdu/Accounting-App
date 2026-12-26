import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Inline error banner with icon and message.
/// Used for form validation errors and auth errors.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppTokens.error.withValues(alpha: 0.1),
        border: Border.all(color: AppTokens.error, width: 1),
        borderRadius: BorderRadius.circular(AppTokens.radiusInput),
      ),
      padding: const EdgeInsets.all(AppTokens.spacing12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppTokens.error,
            size: 20,
          ),
          const SizedBox(width: AppTokens.spacing12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTokens.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
