import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Status chip with variants: ok, warning, danger, neutral.
/// Each variant has an icon so color is never the only signal.
/// An optional custom icon can be provided to override the default.
enum StatusVariant { ok, warning, danger, neutral }

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.variant,
    this.icon,
  });

  final String label;
  final StatusVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(variant);

    return Chip(
      avatar: Icon(
        icon ?? config.icon,
        size: 16,
        color: config.color,
      ),
      label: Text(label),
      backgroundColor: config.backgroundColor,
      labelStyle: TextStyle(
        color: config.color,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spacing8,
        vertical: AppTokens.spacing4,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
    );
  }

  _StatusConfig _getConfig(StatusVariant variant) {
    switch (variant) {
      case StatusVariant.ok:
        return _StatusConfig(
          icon: Icons.check_circle_outline,
          color: AppTokens.success,
          backgroundColor: AppTokens.success.withValues(alpha: 0.1),
        );
      case StatusVariant.warning:
        return _StatusConfig(
          icon: Icons.warning_amber_outlined,
          color: AppTokens.warning,
          backgroundColor: AppTokens.warning.withValues(alpha: 0.1),
        );
      case StatusVariant.danger:
        return _StatusConfig(
          icon: Icons.error_outline,
          color: AppTokens.error,
          backgroundColor: AppTokens.error.withValues(alpha: 0.1),
        );
      case StatusVariant.neutral:
        return _StatusConfig(
          icon: Icons.info_outline,
          color: AppTokens.textMuted,
          backgroundColor: AppTokens.textMuted.withValues(alpha: 0.1),
        );
    }
  }
}

class _StatusConfig {
  const _StatusConfig({
    required this.icon,
    required this.color,
    required this.backgroundColor,
  });

  final IconData icon;
  final Color color;
  final Color backgroundColor;
}
