import 'package:flutter/material.dart';

import '../layout/breakpoints.dart';
import '../theme/app_tokens.dart';

/// Constrains content to a maximum width on wide screens and centers it.
/// Used for forms, lists, and primary content areas that should not span
/// the full width on tablets and desktops.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = AppTokens.maxContentWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        EdgeInsets.symmetric(
          horizontal: context.isCompact ? AppTokens.spacing16 : AppTokens.spacing24,
        );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: effectivePadding,
          child: child,
        ),
      ),
    );
  }
}
