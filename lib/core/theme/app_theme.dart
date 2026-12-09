import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

/// Light and dark Material 3 themes for Student OS (Phase 1.8 surface
/// system, "Calm Academic Premium").
///
/// Built from explicit [ColorScheme]s assembled entirely from [AppTokens]
/// (no seed, no dynamic colour, no hardcoded hex) so light and dark stay
/// independently controllable. Typography comes from [AppTypography] via the
/// M3 type scale with the platform default font (Roboto on Android) — no
/// downloaded fonts, so the APK never fails on a missing asset.
///
/// Dark is the deep midnight `#080D20` with navy surfaces and lighter
/// tonal primaries (electric violet `#8378FF`, cool cyan `#54C8E8`);
/// light is separately designed (soft ivory `#F5F3EE`, white opaque
/// surfaces, fine neutral borders, dark readable text, restrained
/// indigo/violet highlights) — not an inversion of dark. The surfaces
/// themselves live in `lib/shared/widgets/surface/`; this file only
/// carries the [ColorScheme]s and component themes those widgets read.
///
/// All surfaces are opaque, so the scaffold background is the plain
/// theme background colour and the navigation bar theme is the solid
/// surface colour — [SurfaceScaffold]/[SurfaceNavigationBar] paint no
/// background of their own beyond the theme.
abstract final class AppTheme {
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppTokens.primaryLight,
    onPrimary: AppTokens.onPrimaryLight,
    primaryContainer: AppTokens.primaryContainerLight,
    onPrimaryContainer: AppTokens.onPrimaryContainerLight,
    secondary: AppTokens.secondaryLight,
    onSecondary: AppTokens.onSecondaryLight,
    secondaryContainer: AppTokens.secondaryContainerLight,
    onSecondaryContainer: AppTokens.onSecondaryContainerLight,
    tertiary: AppTokens.tertiaryLight,
    onTertiary: AppTokens.onTertiaryLight,
    tertiaryContainer: AppTokens.tertiaryContainerLight,
    onTertiaryContainer: AppTokens.onTertiaryContainerLight,
    error: AppTokens.error,
    onError: AppTokens.onPrimaryLight,
    errorContainer: AppTokens.errorContainerLight,
    onErrorContainer: AppTokens.onErrorContainerLight,
    surface: AppTokens.surfaceLight,
    onSurface: AppTokens.textPrimaryLight,
    surfaceDim: AppTokens.surfaceContainerLowLight,
    surfaceBright: AppTokens.surfaceLight,
    surfaceContainerLowest: AppTokens.surfaceLight,
    surfaceContainerLow: AppTokens.surfaceContainerLowLight,
    surfaceContainer: AppTokens.surfaceContainerLight,
    surfaceContainerHigh: AppTokens.surfaceContainerHighLight,
    surfaceContainerHighest: AppTokens.surfaceContainerHighestLight,
    onSurfaceVariant: AppTokens.textSecondaryLight,
    outline: AppTokens.outlineLight,
    outlineVariant: AppTokens.outlineVariantLight,
    shadow: AppTokens.shadowLight,
    scrim: AppTokens.scrimLight,
    inverseSurface: AppTokens.inverseSurfaceLight,
    onInverseSurface: AppTokens.onInverseSurfaceLight,
    inversePrimary: AppTokens.inversePrimaryLight,
    surfaceTint: AppTokens.primaryLight,
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppTokens.primaryDark,
    onPrimary: AppTokens.onPrimaryDark,
    primaryContainer: AppTokens.primaryContainerDark,
    onPrimaryContainer: AppTokens.onPrimaryContainerDark,
    secondary: AppTokens.secondaryDark,
    onSecondary: AppTokens.onSecondaryDark,
    secondaryContainer: AppTokens.secondaryContainerDark,
    onSecondaryContainer: AppTokens.onSecondaryContainerDark,
    tertiary: AppTokens.tertiaryDark,
    onTertiary: AppTokens.onTertiaryDark,
    tertiaryContainer: AppTokens.tertiaryContainerDark,
    onTertiaryContainer: AppTokens.onTertiaryContainerDark,
    error: AppTokens.errorDark,
    onError: AppTokens.onPrimaryDark,
    errorContainer: AppTokens.errorContainerDark,
    onErrorContainer: AppTokens.onErrorContainerDark,
    surface: AppTokens.surfaceDark,
    onSurface: AppTokens.textPrimaryDark,
    surfaceDim: AppTokens.backgroundDark,
    surfaceBright: AppTokens.surfaceContainerHighestDark,
    surfaceContainerLowest: AppTokens.backgroundDark,
    surfaceContainerLow: AppTokens.surfaceContainerLowDark,
    surfaceContainer: AppTokens.surfaceContainerDark,
    surfaceContainerHigh: AppTokens.surfaceContainerHighDark,
    surfaceContainerHighest: AppTokens.surfaceContainerHighestDark,
    onSurfaceVariant: AppTokens.textSecondaryDark,
    outline: AppTokens.outlineDark,
    outlineVariant: AppTokens.outlineVariantDark,
    shadow: AppTokens.shadowDark,
    scrim: AppTokens.scrimDark,
    inverseSurface: AppTokens.inverseSurfaceDark,
    onInverseSurface: AppTokens.onInverseSurfaceDark,
    inversePrimary: AppTokens.inversePrimaryDark,
    surfaceTint: AppTokens.primaryDark,
  );

  static ThemeData _base(ColorScheme scheme) {
    final isLight = scheme.brightness == Brightness.light;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: isLight
          ? AppTokens.backgroundLight
          : AppTokens.backgroundDark,
      appBarTheme: AppBarTheme(
        backgroundColor: isLight
            ? AppTokens.backgroundLight
            : AppTokens.backgroundDark,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.pageTitle.copyWith(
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
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        titleTextStyle: AppTypography.pageTitle.copyWith(
          color: scheme.onSurface,
        ),
        contentTextStyle: AppTypography.body.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusSheet),
          ),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // NOTE: Size.fromHeight would set min width to infinity and
          // crash buttons placed in a Row — use an explicit zero min width.
          minimumSize: const Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          textStyle: AppTypography.label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          textStyle: AppTypography.label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppTokens.minTouchTarget, 40),
          textStyle: AppTypography.label,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: BorderSide(
            color: isLight
                ? AppTokens.outlineStrongLight
                : AppTokens.outlineStrongDark,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        labelStyle: AppTypography.bodySmall.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        hintStyle: AppTypography.bodySmall.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        errorStyle: AppTypography.caption.copyWith(color: scheme.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return scheme.outline;
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(0, AppTokens.minTouchTarget),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primaryContainer;
            }
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onPrimaryContainer;
            }
            return scheme.onSurface;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusButton),
            ),
          ),
          textStyle: const WidgetStatePropertyAll(AppTypography.label),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
        ),
        titleTextStyle: AppTypography.cardTitle.copyWith(
          color: scheme.onSurface,
        ),
        subtitleTextStyle: AppTypography.bodySmall.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        leadingAndTrailingTextStyle: AppTypography.bodySmall.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        iconColor: scheme.onSurfaceVariant,
      ),
      navigationBarTheme: NavigationBarThemeData(
        // Opaque: the surface navigation bar sits on the theme surface.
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
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: AppTypography.body.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
        ),
      ),
    );
  }

  static ThemeData get light => _base(_lightScheme);

  static ThemeData get dark => _base(_darkScheme);
}
