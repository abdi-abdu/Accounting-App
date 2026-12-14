import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';

/// Responsive breakpoint helpers.
enum ScreenSize {
  compact, // phone portrait (< 600)
  medium, // tablet portrait, phone landscape (600 to 1024)
  expanded, // tablet landscape, desktop (> 1024)
}

extension ScreenSizeExtension on BuildContext {
  /// Current screen size category based on width
  ScreenSize get screenSize {
    final width = MediaQuery.of(this).size.width;
    if (width < AppTokens.breakpointCompact) {
      return ScreenSize.compact;
    } else if (width < AppTokens.breakpointMedium) {
      return ScreenSize.medium;
    } else {
      return ScreenSize.expanded;
    }
  }

  /// True if screen width is compact (< 600)
  bool get isCompact => screenSize == ScreenSize.compact;

  /// True if screen width is medium (600 to 1024)
  bool get isMedium => screenSize == ScreenSize.medium;

  /// True if screen width is expanded (> 1024)
  bool get isExpanded => screenSize == ScreenSize.expanded;

  /// True if screen width is medium or expanded (>= 600)
  bool get isWide => !isCompact;
}
