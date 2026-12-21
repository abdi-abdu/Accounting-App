import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// List row card: rounded row with leading slot, title, subtitle, trailing.
/// Minimum height 64dp, entire row tappable with at least 48dp touch target.
/// Subtitle can be either a String or a Widget for custom content (chips, etc).
class ListRowCard extends StatelessWidget {
  const ListRowCard({
    super.key,
    this.leading,
    required this.title,
    this.titleStyle,
    this.subtitle,
    this.subtitleStyle,
    this.trailing,
    this.onTap,
  });

  final Widget? leading;
  final String title;
  final TextStyle? titleStyle;
  final dynamic subtitle; // String or Widget
  final TextStyle? subtitleStyle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppTokens.spacing16,
        vertical: AppTokens.spacing4,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minListRowHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spacing16),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: AppTokens.spacing16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: titleStyle ?? theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppTokens.spacing4),
                        if (subtitle is String)
                          Text(
                            subtitle as String,
                            style: subtitleStyle ?? theme.textTheme.bodySmall?.copyWith(
                              color: AppTokens.textMuted,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        else
                          subtitle as Widget,
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppTokens.spacing16),
                  Flexible(
                    child: trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
