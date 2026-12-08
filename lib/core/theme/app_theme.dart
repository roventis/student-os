import 'package:flutter/material.dart';

import 'tokens.dart';

/// Light and dark Material 3 themes for Student OS.
///
/// Built from explicit [ColorScheme]s (not a seed) so light and dark stay
/// independently controllable. Typography uses the M3 type scale with the
/// platform default font (Roboto on Android) — no downloaded fonts in
/// Phase 1, so the APK never fails on a missing asset.
abstract final class AppTheme {
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppTokens.primaryLight,
    onPrimary: Colors.white,
    primaryContainer: AppTokens.primaryContainerLight,
    onPrimaryContainer: AppTokens.midnightNavy,
    secondary: Color(0xFF4F46A8),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE8E7F9),
    onSecondaryContainer: AppTokens.midnightNavy,
    tertiary: Color(0xFF0E7490),
    onTertiary: Colors.white,
    error: AppTokens.error,
    onError: Colors.white,
    surface: AppTokens.surfaceLight,
    onSurface: AppTokens.slate900,
    surfaceContainerHighest: AppTokens.slate100,
    onSurfaceVariant: AppTokens.slate500,
    outline: AppTokens.slate300,
    outlineVariant: Color(0xFFE2E8F0),
    shadow: Color(0x1A0A0F24),
    scrim: Color(0x660A0F24),
    inverseSurface: AppTokens.midnightNavy,
    onInverseSurface: AppTokens.offWhite,
    inversePrimary: AppTokens.primaryDark,
    surfaceTint: AppTokens.primaryLight,
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppTokens.primaryDark,
    onPrimary: AppTokens.midnightNavy,
    primaryContainer: AppTokens.primaryContainerDark,
    onPrimaryContainer: Color(0xFFE4E4FB),
    secondary: Color(0xFFA5A6F5),
    onSecondary: AppTokens.midnightNavy,
    secondaryContainer: Color(0xFF2E2E5E),
    onSecondaryContainer: Color(0xFFE4E4FB),
    tertiary: Color(0xFF67E8F9),
    onTertiary: AppTokens.midnightNavy,
    error: Color(0xFFF87171),
    onError: AppTokens.midnightNavy,
    surface: AppTokens.surfaceDark,
    onSurface: Color(0xFFF1F5F9),
    surfaceContainerHighest: Color(0xFF1E2745),
    onSurfaceVariant: Color(0xFF94A3B8),
    outline: Color(0xFF334155),
    outlineVariant: Color(0xFF1E293B),
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: AppTokens.offWhite,
    onInverseSurface: AppTokens.midnightNavy,
    inversePrimary: AppTokens.primaryLight,
    surfaceTint: AppTokens.primaryDark,
  );

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.brightness == Brightness.light
          ? AppTokens.offWhite
          : AppTokens.backgroundDark,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.brightness == Brightness.light
            ? AppTokens.offWhite
            : AppTokens.backgroundDark,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // NOTE: Size.fromHeight would set min width to infinity and
          // crash buttons placed in a Row — use an explicit zero min width.
          minimumSize: const Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusM),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusM),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppTokens.minTouchTarget, 40),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusXL),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
        ),
      ),
    );
  }

  static ThemeData get light => _base(_lightScheme);

  static ThemeData get dark => _base(_darkScheme);
}
