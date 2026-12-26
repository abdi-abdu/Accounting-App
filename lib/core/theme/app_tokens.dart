import 'dart:ui';

/// Design tokens for the SBA App.
/// Phone-first design (360px), warm and friendly feel, rounded shapes.
class AppTokens {
  AppTokens._();

  // ─────────────────────────────────────────────────────────────────────────
  // COLOR PALETTE
  // ─────────────────────────────────────────────────────────────────────────

  /// Primary teal - main brand color for primary actions and navigation
  static const Color primaryTeal = Color(0xFF0F766E);

  /// Primary container - light teal background for highlighted content
  static const Color primaryContainer = Color(0xFFCCFBF1);

  /// Accent amber - for secondary emphasis and warnings
  static const Color accentAmber = Color(0xFFD97706);

  /// Background - warm off-white, easy on the eyes
  static const Color background = Color(0xFFFAF9F6);

  /// Card background - pure white
  static const Color cardBackground = Color(0xFFFFFFFF);

  /// Card outline - subtle stone border
  static const Color cardOutline = Color(0xFFE7E5E4);

  /// Text primary - nearly black for main content
  static const Color textPrimary = Color(0xFF1C1917);

  /// Text muted - warm gray for secondary content
  static const Color textMuted = Color(0xFF57534E);

  /// Success - green for positive states
  static const Color success = Color(0xFF15803D);

  /// Warning - amber/orange for caution states
  static const Color warning = Color(0xFFB45309);

  /// Error - red for error states
  static const Color error = Color(0xFFB91C1C);

  // ─────────────────────────────────────────────────────────────────────────
  // SPACING SCALE
  // ─────────────────────────────────────────────────────────────────────────

  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;

  // ─────────────────────────────────────────────────────────────────────────
  // BORDER RADIUS
  // ─────────────────────────────────────────────────────────────────────────

  /// Radius for text inputs and form fields
  static const double radiusInput = 12.0;

  /// Radius for cards and buttons
  static const double radiusCard = 16.0;

  /// Radius for bottom sheets and dialogs
  static const double radiusSheet = 24.0;

  // ─────────────────────────────────────────────────────────────────────────
  // BREAKPOINTS
  // ─────────────────────────────────────────────────────────────────────────

  /// Compact width: phone portrait (< 600)
  static const double breakpointCompact = 600.0;

  /// Medium width: tablet portrait, phone landscape (600 to 1024)
  static const double breakpointMedium = 1024.0;

  /// Expanded width: tablet landscape, desktop (> 1024)
  // No constant needed - anything above breakpointMedium is expanded

  // ─────────────────────────────────────────────────────────────────────────
  // DIMENSIONS
  // ─────────────────────────────────────────────────────────────────────────

  /// Minimum touch target size (accessibility guideline)
  static const double minTouchTarget = 48.0;

  /// Minimum height for list row cards
  static const double minListRowHeight = 64.0;

  /// Maximum content width on wide screens (centered)
  static const double maxContentWidth = 720.0;

  /// Maximum dialog width
  static const double maxDialogWidth = 560.0;

  /// Avatar size for items
  static const double avatarSize = 40.0;
}
