import 'package:flutter/material.dart';

/// Student OS design tokens.
///
/// Single source of truth for colour, radius, spacing and motion. Widgets
/// must read from here (or from [Theme.of]) — never hardcode hex values in
/// screens. See DESIGN_SYSTEM.md for usage rules.
///
/// Colour roles are defined per brightness so light and dark stay
/// independently controllable (no seed, no dynamic colour). Every text pair
/// was verified against WCAG 2.2 AA (normal text 4.5:1, large text 3:1) —
/// see the contrast table in the Phase 1.5 report. Base semantic colours
/// (icons/fills) meet the 3:1 non-text threshold; the `*Text` variants meet
/// 4.5:1 for body text.
abstract final class AppTokens {
  // --- Brand (unchanged from Phase 1) --------------------------------------
  static const Color midnightNavy = Color(0xFF0A0F24);
  static const Color midnightNavyDark = Color(0xFF0B1226);
  static const Color offWhite = Color(0xFFF7F8FA);
  static const Color primaryLight = Color(0xFF5B5BD6);
  static const Color primaryDark = Color(0xFF7C7CF4);
  static const Color primaryContainerLight = Color(0xFFE4E4FB);
  static const Color primaryContainerDark = Color(0xFF2A2A5E);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF0A0F24);
  static const Color onPrimaryContainerLight = Color(0xFF0A0F24);
  static const Color onPrimaryContainerDark = Color(0xFFE4E4FB);

  // --- Secondary -------------------------------------------------------------
  static const Color secondaryLight = Color(0xFF4F46A8);
  static const Color secondaryDark = Color(0xFFA5A6F5);
  static const Color secondaryContainerLight = Color(0xFFE8E7F9);
  static const Color secondaryContainerDark = Color(0xFF2E2E5E);
  static const Color onSecondaryLight = Color(0xFFFFFFFF);
  static const Color onSecondaryDark = Color(0xFF0A0F24);
  static const Color onSecondaryContainerLight = Color(0xFF0A0F24);
  static const Color onSecondaryContainerDark = Color(0xFFE4E4FB);

  // --- Tertiary --------------------------------------------------------------
  static const Color tertiaryLight = Color(0xFF0E7490);
  static const Color tertiaryDark = Color(0xFF67E8F9);
  static const Color tertiaryContainerLight = Color(0xFFCFFAFE);
  static const Color tertiaryContainerDark = Color(0xFF155E75);
  static const Color onTertiaryLight = Color(0xFFFFFFFF);
  static const Color onTertiaryDark = Color(0xFF0A0F24);
  static const Color onTertiaryContainerLight = Color(0xFF164E63);
  static const Color onTertiaryContainerDark = Color(0xFFA5F3FC);

  // --- Text ------------------------------------------------------------------
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate100 = Color(0xFFF1F5F9);

  /// Primary body text. Light: slate 900 on white (17.85:1).
  /// Dark: slate 100 on #141B33 (15.53:1).
  static const Color textPrimaryLight = slate900;
  static const Color textPrimaryDark = Color(0xFFF1F5F9);

  /// Secondary body text. Light: slate 600 on white (7.58:1).
  /// Dark: slate 400 on #141B33 (6.64:1).
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  /// Disabled / inactive text. Both pass 4.5:1 on surface even though
  /// WCAG exempts disabled controls (light 4.76:1, dark 6.64:1).
  static const Color disabledLight = Color(0xFF64748B);
  static const Color disabledDark = Color(0xFF94A3B8);

  // --- Semantic: base colours (icons, fills, graphics — 3:1) ----------------
  // Kept at their Phase 1 values; the `*Text` variants below are the
  // 4.5:1-safe colours for body text.
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color successDark = Color(0xFF4ADE80);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color errorDark = Color(0xFFF87171);
  static const Color infoLight = Color(0xFF0284C7);
  static const Color infoDark = Color(0xFF38BDF8);

  // --- Semantic: text colours (4.5:1 on surface) -----------------------------
  static const Color successTextLight = Color(0xFF15803D);
  static const Color successTextDark = Color(0xFF4ADE80);
  static const Color warningTextLight = Color(0xFFB45309);
  static const Color warningTextDark = Color(0xFFFBBF24);
  static const Color errorTextLight = Color(0xFFDC2626);
  static const Color errorTextDark = Color(0xFFF87171);
  static const Color infoTextLight = Color(0xFF0369A1);
  static const Color infoTextDark = Color(0xFF38BDF8);

  // --- Semantic: container fills for badges (icon + text, never colour only) -
  static const Color successContainerLight = Color(0xFFDCFCE7);
  static const Color onSuccessContainerLight = Color(0xFF14532D);
  static const Color successContainerDark = Color(0xFF14532D);
  static const Color onSuccessContainerDark = Color(0xFFBBF7D0);
  static const Color warningContainerLight = Color(0xFFFEF3C7);
  static const Color onWarningContainerLight = Color(0xFF78350F);
  static const Color warningContainerDark = Color(0xFF78350F);
  static const Color onWarningContainerDark = Color(0xFFFDE68A);
  static const Color errorContainerLight = Color(0xFFFEE2E2);
  static const Color onErrorContainerLight = Color(0xFF7F1D1D);
  static const Color errorContainerDark = Color(0xFF450A0A);
  static const Color onErrorContainerDark = Color(0xFFFECACA);
  static const Color infoContainerLight = Color(0xFFE0F2FE);
  static const Color onInfoContainerLight = Color(0xFF0C4A6E);
  static const Color infoContainerDark = Color(0xFF0C4A6E);
  static const Color onInfoContainerDark = Color(0xFFBAE6FD);
  static const Color neutralContainerLight = Color(0xFFF1F5F9);
  static const Color onNeutralContainerLight = Color(0xFF334155);
  static const Color neutralContainerDark = Color(0xFF1E2745);
  static const Color onNeutralContainerDark = Color(0xFFE2E8F0);

  // --- Surfaces -----------------------------------------------------------------
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF141B33);
  static const Color backgroundLight = offWhite;
  static const Color backgroundDark = Color(0xFF0B1226);
  static const Color surfaceContainerLowLight = Color(0xFFF7F8FA);
  static const Color surfaceContainerLowDark = Color(0xFF0B1226);
  static const Color surfaceContainerLight = Color(0xFFF1F5F9);
  static const Color surfaceContainerDark = Color(0xFF121A30);
  static const Color surfaceContainerHighLight = Color(0xFFE8EDF3);
  static const Color surfaceContainerHighDark = Color(0xFF182036);
  static const Color surfaceContainerHighestLight = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighestDark = Color(0xFF1E2745);
  static const Color surfaceElevatedLight = Color(0xFFFFFFFF);
  static const Color surfaceElevatedDark = Color(0xFF1E2745);

  // --- Borders ------------------------------------------------------------------
  /// Hairline border for cards and dividers (decorative, not a boundary).
  static const Color outlineVariantLight = Color(0xFFE2E8F0);
  static const Color outlineVariantDark = Color(0xFF1E293B);

  /// Decorative outline. Do not use where a boundary must hit 3:1 —
  /// use [outlineStrongLight]/[outlineStrongDark] there (e.g. inputs).
  static const Color outlineLight = Color(0xFFCBD5E1);
  static const Color outlineDark = Color(0xFF334155);

  /// Boundary outline (3:1+ against surface): light 4.76:1, dark 6.64:1.
  static const Color outlineStrongLight = Color(0xFF64748B);
  static const Color outlineStrongDark = Color(0xFF94A3B8);

  // --- Inverse / scrim / shadow --------------------------------------------------
  static const Color inverseSurfaceLight = midnightNavy;
  static const Color onInverseSurfaceLight = offWhite;
  static const Color inverseSurfaceDark = offWhite;
  static const Color onInverseSurfaceDark = midnightNavy;
  static const Color inversePrimaryLight = primaryDark;
  static const Color inversePrimaryDark = primaryLight;
  static const Color shadowLight = Color(0x1A0A0F24);
  static const Color shadowDark = Color(0x66000000);
  static const Color scrimLight = Color(0x660A0F24);
  static const Color scrimDark = Color(0x99000000);

  // --- Radii (Material 3, restrained) -------------------------------------------
  static const double radiusS = 12;
  static const double radiusM = 16;
  static const double radiusL = 20;
  static const double radiusXL = 28;

  /// Buttons and inputs.
  static const double radiusButton = 14;
  static const double radiusInput = 14;

  /// Bottom sheets and dialogs.
  static const double radiusSheet = 28;

  /// Hero elements only (never on information-dense cards).
  static const double radiusHero = 32;

  /// Pills.
  static const double radiusFull = 999;

  // --- Spacing: 8pt grid ---------------------------------------------------------
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space40 = 40;
  static const double space48 = 48;

  // --- Touch targets (mobile-design skill: Android minimum 48dp) -------------------
  static const double minTouchTarget = 48;

  // --- Responsive breakpoints (flutter-build-responsive-layout skill) ---------------
  static const double compactMaxWidth = 600;
  static const double contentMaxWidth = 720;
}

/// Motion tokens — single reconciled palette (Phase 1.5 skill audit §8).
///
/// Durations: micro-feedback 140ms, press 160ms, card 240ms, screen 280ms,
/// onboarding/hero 350ms, stagger step 40ms. The stagger total budget
/// (480ms) is our design decision, not an M3 value — M3 publishes no
/// stagger values. Curves: [standard] is the M3 emphasized easing
/// (verified to exist in Flutter 3.35.7); [emphasizedDecelerate] for
/// entrances, [emphasizedAccelerate] for exits.
abstract final class AppMotion {
  static const Duration micro = Duration(milliseconds: 140);
  static const Duration press = Duration(milliseconds: 160);
  static const Duration card = Duration(milliseconds: 240);
  static const Duration screen = Duration(milliseconds: 280);
  static const Duration onboarding = Duration(milliseconds: 350);
  static const Duration staggerStep = Duration(milliseconds: 40);

  /// Total entrance budget for a staggered group; delays are capped so
  /// last-child delay + [screen] never exceeds this (480ms < 500ms).
  static const Duration staggerBudget = Duration(milliseconds: 480);

  static const Curve standard = Curves.easeInOutCubicEmphasized;
  static const Curve emphasizedDecelerate = Curves.easeOutCubic;
  static const Curve emphasizedAccelerate = Curves.easeInCubic;
}
