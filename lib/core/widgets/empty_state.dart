import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Empty state widget: icon, title, message, optional action.
/// Used for "no data yet" states throughout the app.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spacing32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: AppTokens.textMuted,
            ),
            const SizedBox(height: AppTokens.spacing24),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.spacing8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTokens.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: AppTokens.spacing24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
