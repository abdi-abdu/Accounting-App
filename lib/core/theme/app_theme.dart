import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Material 3 theme for SBA App.
/// Phone-first design, warm and friendly feel, rounded shapes.
/// Light mode only.
///
/// `fontFamilyFallback` ensures Amharic (Ge'ez script) text renders
/// correctly. Requires NotoSansEthiopic as a bundled asset
/// (see SETUP_GUIDE.md).
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,

        // Explicit color scheme from tokens (not fromSeed)
        colorScheme: const ColorScheme.light(
          primary: AppTokens.primaryTeal,
          primaryContainer: AppTokens.primaryContainer,
          onPrimary: Colors.white,
          onPrimaryContainer: AppTokens.primaryTeal,
          secondary: AppTokens.accentAmber,
          onSecondary: Colors.white,
          surface: AppTokens.background,
          onSurface: AppTokens.textPrimary,
          error: AppTokens.error,
          onError: Colors.white,
          outline: AppTokens.cardOutline,
        ),

        scaffoldBackgroundColor: AppTokens.background,

        // Typography: body text at least 16sp, line height at least 1.4
        // so Ge'ez script is never clipped
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          displayMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          displaySmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          headlineSmall: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          titleSmall: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            height: 1.5,
            color: AppTokens.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            height: 1.5,
            color: AppTokens.textPrimary,
          ),
          bodySmall: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: AppTokens.textMuted,
          ),
          labelLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          labelMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppTokens.textPrimary,
          ),
          labelSmall: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppTokens.textMuted,
          ),
        ),

        fontFamilyFallback: const ['NotoSansEthiopic'],

        // AppBar: comfortable density
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 1,
          backgroundColor: AppTokens.cardBackground,
          foregroundColor: AppTokens.textPrimary,
        ),

        // Cards: white with subtle outline, rounded corners
        cardTheme: const CardThemeData(
          color: AppTokens.cardBackground,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusCard)),
            side: BorderSide(
              color: AppTokens.cardOutline,
              width: 1,
            ),
          ),
          margin: EdgeInsets.all(AppTokens.spacing8),
        ),

        // Buttons: rounded, minimum 48dp high
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTokens.primaryTeal,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, AppTokens.minTouchTarget),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing24,
              vertical: AppTokens.spacing12,
            ),
          ),
        ),

        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppTokens.primaryTeal,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, AppTokens.minTouchTarget),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing24,
              vertical: AppTokens.spacing12,
            ),
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTokens.primaryTeal,
            minimumSize: const Size(0, AppTokens.minTouchTarget),
            side: const BorderSide(color: AppTokens.primaryTeal, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing24,
              vertical: AppTokens.spacing12,
            ),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppTokens.primaryTeal,
            minimumSize: const Size(0, AppTokens.minTouchTarget),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing16,
              vertical: AppTokens.spacing12,
            ),
          ),
        ),

        // FAB: rounded, comfortable size
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: AppTokens.primaryTeal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          ),
        ),

        // Input decoration: rounded corners, comfortable density
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppTokens.cardBackground,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spacing16,
            vertical: AppTokens.spacing16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusInput),
            borderSide: const BorderSide(color: AppTokens.cardOutline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusInput),
            borderSide: const BorderSide(color: AppTokens.cardOutline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusInput),
            borderSide: const BorderSide(
              color: AppTokens.primaryTeal,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusInput),
            borderSide: const BorderSide(color: AppTokens.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusInput),
            borderSide: const BorderSide(
              color: AppTokens.error,
              width: 2,
            ),
          ),
        ),

        // Chips: rounded, comfortable density
        chipTheme: ChipThemeData(
          backgroundColor: AppTokens.primaryContainer,
          labelStyle: const TextStyle(
            color: AppTokens.primaryTeal,
            fontSize: 14,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spacing12,
            vertical: AppTokens.spacing8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          ),
        ),

        // Dialogs: rounded corners
        dialogTheme: const DialogThemeData(
          backgroundColor: AppTokens.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusSheet)),
          ),
          elevation: 2,
        ),

        // Bottom sheets: rounded top corners
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppTokens.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppTokens.radiusSheet),
            ),
          ),
          elevation: 2,
        ),

        // List tiles: comfortable density
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppTokens.spacing16,
            vertical: AppTokens.spacing8,
          ),
          minVerticalPadding: AppTokens.spacing8,
        ),

        // Navigation bar: comfortable density
        navigationBarTheme: NavigationBarThemeData(
          height: 64,
          elevation: 0,
          backgroundColor: AppTokens.cardBackground,
          indicatorColor: AppTokens.primaryContainer,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.primaryTeal,
              );
            }
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTokens.textMuted,
            );
          }),
        ),

        // Navigation rail: comfortable density
        navigationRailTheme: const NavigationRailThemeData(
          elevation: 0,
          backgroundColor: AppTokens.cardBackground,
          selectedIconTheme: IconThemeData(
            color: AppTokens.primaryTeal,
            size: 24,
          ),
          unselectedIconTheme: IconThemeData(
            color: AppTokens.textMuted,
            size: 24,
          ),
          selectedLabelTextStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTokens.primaryTeal,
          ),
          unselectedLabelTextStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTokens.textMuted,
          ),
          indicatorColor: AppTokens.primaryContainer,
        ),

        // Divider: subtle
        dividerTheme: const DividerThemeData(
          color: AppTokens.cardOutline,
          space: 1,
          thickness: 1,
        ),
      );
}
