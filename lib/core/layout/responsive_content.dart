import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';

/// Centers content with a maximum width on wide screens.
/// On compact screens, content spans full width.
/// Used for forms and lists that should not stretch too wide.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = AppTokens.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
