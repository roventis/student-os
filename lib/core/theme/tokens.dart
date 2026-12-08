import 'package:flutter/material.dart';

/// Student OS design tokens.
///
/// Single source of truth for colour, radius and spacing. Widgets must read
/// from here (or from [Theme.of]) — never hardcode hex values in screens.
/// See DESIGN_SYSTEM.md for usage rules.
abstract final class AppTokens {
  // --- Brand ---------------------------------------------------------------
  static const Color midnightNavy = Color(0xFF0A0F24);
  static const Color midnightNavyDark = Color(0xFF0B1226);
  static const Color offWhite = Color(0xFFF7F8FA);
  static const Color primaryLight = Color(0xFF5B5BD6);
  static const Color primaryDark = Color(0xFF7C7CF4);
  static const Color primaryContainerLight = Color(0xFFE4E4FB);
  static const Color primaryContainerDark = Color(0xFF2A2A5E);

  // --- Text ------------------------------------------------------------------
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate100 = Color(0xFFF1F5F9);

  // --- Semantic ---------------------------------------------------------------
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);

  // --- Surfaces -----------------------------------------------------------------
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF141B33);
  static const Color backgroundDark = Color(0xFF0B1226);

  // --- Radii (Material 3, restrained) -------------------------------------------
  static const double radiusS = 12;
  static const double radiusM = 16;
  static const double radiusL = 20;
  static const double radiusXL = 28;

  // --- Spacing: 8pt grid ---------------------------------------------------------
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;

  // --- Touch targets (mobile-design skill: Android minimum 48dp) -------------------
  static const double minTouchTarget = 48;

  // --- Responsive breakpoints (flutter-build-responsive-layout skill) ---------------
  static const double compactMaxWidth = 600;
  static const double contentMaxWidth = 720;
}
