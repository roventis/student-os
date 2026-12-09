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
/// see `test/glass_contrast_test.dart` for the computed ratios, including
/// text on glass composited over the worst-case orb background. Base
/// semantic colours (icons/fills) meet the 3:1 non-text threshold; the
/// `*Text` variants meet 4.5:1 for body text.
///
/// Phase 1.6 is the glassmorphic redesign: dark glass is the showcase
/// (deep midnight `#080D20`, indigo `#5146D8`, electric violet `#8378FF`,
/// cool cyan `#54C8E8`); light glass is separately designed (soft ivory
/// `#F5F3EE` background, white translucent surfaces, fine neutral borders,
/// dark readable text, restrained indigo/violet highlights) — not an
/// inversion of dark. Glass material recipes live in [GlassTokens].
abstract final class AppTokens {
  // --- Brand -----------------------------------------------------------------
  /// Deepest midnight — dark glass background base.
  static const Color midnightNavy = Color(0xFF0A0F24);

  /// Dark glass scaffold base (deeper than [midnightNavy]).
  static const Color midnightNavyDark = Color(0xFF080D20);

  /// Dark glass surface base (cards sit on this).
  static const Color darkNavy = Color(0xFF101A35);

  /// Soft ivory — light glass background base.
  static const Color ivory = Color(0xFFF5F3EE);

  static const Color offWhite = Color(0xFFF7F8FA);

  /// Indigo — primary in both themes (light: white text, 6.53:1).
  static const Color primaryLight = Color(0xFF5146D8);

  /// Electric violet — primary in dark (dark text, 5.51:1).
  static const Color primaryDark = Color(0xFF8378FF);

  static const Color primaryContainerLight = Color(0xFFE3E1FB);
  static const Color primaryContainerDark = Color(0xFF2A2A5E);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF0A0F24);
  static const Color onPrimaryContainerLight = Color(0xFF221D5C);
  static const Color onPrimaryContainerDark = Color(0xFFE4E4FB);

  // --- Secondary -------------------------------------------------------------
  /// Deep cyan — secondary in light (white text, 5.36:1).
  static const Color secondaryLight = Color(0xFF0E7490);

  /// Cool cyan — secondary in dark (dark text, 9.76:1).
  static const Color secondaryDark = Color(0xFF54C8E8);

  static const Color secondaryContainerLight = Color(0xFFCDEFF8);
  static const Color secondaryContainerDark = Color(0xFF143A4A);
  static const Color onSecondaryLight = Color(0xFFFFFFFF);
  static const Color onSecondaryDark = Color(0xFF0A0F24);
  static const Color onSecondaryContainerLight = Color(0xFF0C4A5E);
  static const Color onSecondaryContainerDark = Color(0xFFB3E9F7);

  // --- Tertiary --------------------------------------------------------------
  /// Violet — tertiary in light (white text, 5.70:1).
  static const Color tertiaryLight = Color(0xFF7C3AED);

  /// Light violet — tertiary in dark (dark text, 8.47:1).
  static const Color tertiaryDark = Color(0xFFA5A6F5);

  static const Color tertiaryContainerLight = Color(0xFFEDE9FE);
  static const Color tertiaryContainerDark = Color(0xFF2E2E5E);
  static const Color onTertiaryLight = Color(0xFFFFFFFF);
  static const Color onTertiaryDark = Color(0xFF0A0F24);
  static const Color onTertiaryContainerLight = Color(0xFF3B1A7A);
  static const Color onTertiaryContainerDark = Color(0xFFE4E4FB);

  // --- Text ------------------------------------------------------------------
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate100 = Color(0xFFF1F5F9);

  /// Primary body text. Light: slate 900 on white (17.85:1).
  /// Dark: soft white `#F4F6FF` on `#101A35` (15.95:1).
  static const Color textPrimaryLight = slate900;
  static const Color textPrimaryDark = Color(0xFFF4F6FF);

  /// Secondary body text. Light: slate 600 on white (7.58:1).
  /// Dark: muted blue-grey `#A5B0CB` on `#101A35` (7.92:1).
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textSecondaryDark = Color(0xFFA5B0CB);

  /// Disabled / inactive text. Both pass 4.5:1 on surface even though
  /// WCAG exempts disabled controls (light 4.76:1, dark 6.71:1).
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
  static const Color surfaceDark = Color(0xFF101A35);
  static const Color backgroundLight = ivory;
  static const Color backgroundDark = Color(0xFF080D20);
  static const Color surfaceContainerLowLight = Color(0xFFF7F5F0);
  static const Color surfaceContainerLowDark = Color(0xFF0A1024);
  static const Color surfaceContainerLight = Color(0xFFEFEDE6);
  static const Color surfaceContainerDark = Color(0xFF131C38);
  static const Color surfaceContainerHighLight = Color(0xFFE6E2D6);
  static const Color surfaceContainerHighDark = Color(0xFF182242);
  static const Color surfaceContainerHighestLight = Color(0xFFDAD5C6);
  static const Color surfaceContainerHighestDark = Color(0xFF1F2A4D);
  static const Color surfaceElevatedLight = Color(0xFFFFFFFF);
  static const Color surfaceElevatedDark = Color(0xFF1F2A4D);

  // --- Borders ------------------------------------------------------------------
  /// Hairline border for cards and dividers (decorative, not a boundary).
  static const Color outlineVariantLight = Color(0xFFE4E1D8);
  static const Color outlineVariantDark = Color(0xFF24304F);

  /// Decorative outline. Do not use where a boundary must hit 3:1 —
  /// use [outlineStrongLight]/[outlineStrongDark] there (e.g. inputs).
  static const Color outlineLight = Color(0xFFC9C4B4);
  static const Color outlineDark = Color(0xFF3B4767);

  /// Boundary outline (3:1+ against surface): light 4.76:1, dark 6.71:1.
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

/// Glass material variants.
///
/// The three variants are the whole vocabulary — screens pick one, they
/// never invent a fourth blur/alpha combination:
///
/// * [GlassVariant.primary] — prominent dashboard panels and hero cards:
///   strongest tint, strongest blur.
/// * [GlassVariant.secondary] — smaller info cards, tiles, list rows:
///   lighter tint, lighter blur, so dense content stays calm.
/// * [GlassVariant.floating] — navigation bars, dialogs, bottom sheets,
///   floating controls: most opaque and most blurred, because they float
///   over scrolling content and must stay legible while moving.
enum GlassVariant { primary, secondary, floating }

/// Glass material tokens — the frosted-glass recipes for [GlassVariant].
///
/// Every value is per brightness: dark glass is a dark-navy tint over the
/// midnight gradient; light glass is a white tint over the ivory
/// gradient. The fills are translucent by design; their *effective*
/// colour (fill composited over the worst-case orb background) is what
/// the contrast test in `test/glass_contrast_test.dart` measures — text
/// on glass passes WCAG 2.2 AA (≥4.5:1) even where two decorative orbs
/// overlap behind the surface.
///
/// Performance rules baked into the recipes (see DESIGN_SYSTEM.md):
/// blur is scoped to one [BackdropFilter] per surface, never nested, and
/// never applied full-screen. The reduced-blur fallback ([GlassMode])
/// replaces every recipe with its opaque [fallbackFill] and drops the
/// filter entirely.
abstract final class GlassTokens {
  // --- Blur radii (sigma) -------------------------------------------------------
  static const double blurPrimary = 20;
  static const double blurSecondary = 12;
  static const double blurFloating = 24;

  /// Blur sigma for a variant. Zero in the reduced mode is handled by
  /// [GlassMaterial] (it skips the filter), not by this token.
  static double blurSigma(GlassVariant variant) => switch (variant) {
    GlassVariant.primary => blurPrimary,
    GlassVariant.secondary => blurSecondary,
    GlassVariant.floating => blurFloating,
  };

  // --- Fills --------------------------------------------------------------------
  /// Dark glass tint base (a deep navy, not pure black, so the glass
  /// keeps the midnight identity even where the background is plain).
  static const Color fillDark = Color(0xFF141D38);

  /// Dark floating tint base (slightly lighter/deeper than [fillDark]).
  static const Color fillFloatingDark = Color(0xFF182242);

  /// Light glass tint is pure white; the ivory background warms it.
  static const Color fillLight = Color(0xFFFFFFFF);

  /// Translucent fill colour (alpha baked in) for a variant + brightness.
  static Color fill(GlassVariant variant, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    return switch ((variant, isLight)) {
      (GlassVariant.primary, false) => fillDark.withValues(alpha: 0.62),
      (GlassVariant.secondary, false) => fillDark.withValues(alpha: 0.45),
      (GlassVariant.floating, false) => fillFloatingDark.withValues(
        alpha: 0.72,
      ),
      (GlassVariant.primary, true) => fillLight.withValues(alpha: 0.62),
      (GlassVariant.secondary, true) => fillLight.withValues(alpha: 0.45),
      (GlassVariant.floating, true) => fillLight.withValues(alpha: 0.78),
    };
  }

  /// Opaque fallback fill used when blur is reduced ([GlassMode.reduced]):
  /// the same tint at full opacity, so the layout and the colour story
  /// survive with zero blur cost.
  static Color fallbackFill(GlassVariant variant, Brightness brightness) {
    if (brightness == Brightness.light) return fillLight;
    return variant == GlassVariant.floating ? fillFloatingDark : fillDark;
  }

  // --- Borders ------------------------------------------------------------------
  /// The glass edge: a light-catching hairline. Dark glass uses white at
  /// low alpha; light glass uses white at high alpha over the ivory
  /// background (a neutral hairline would read as a flat card edge).
  static Color border(GlassVariant variant, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final alpha = switch ((variant, isLight)) {
      (GlassVariant.primary, false) => 0.20,
      (GlassVariant.secondary, false) => 0.14,
      (GlassVariant.floating, false) => 0.26,
      (GlassVariant.primary, true) => 0.75,
      (GlassVariant.secondary, true) => 0.60,
      (GlassVariant.floating, true) => 0.90,
    };
    return Colors.white.withValues(alpha: alpha);
  }

  /// Fallback border (reduced mode): the theme's hairline outline, since
  /// there is no translucency left for a white edge to catch.
  static Color fallbackBorder(Brightness brightness) =>
      brightness == Brightness.light
      ? AppTokens.outlineVariantLight
      : AppTokens.outlineVariantDark;

  // --- Shadows ------------------------------------------------------------------
  /// Soft, restrained drop shadow per variant. Dark glass shadows are
  /// black; light glass shadows are navy at low alpha (a warm shadow
  /// would muddy the ivory background).
  static List<BoxShadow> shadows(GlassVariant variant, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final color = isLight ? const Color(0x1A0A0F24) : const Color(0x40000000);
    final (blur, spread, dy) = switch (variant) {
      GlassVariant.primary => (24.0, 0.0, 8.0),
      GlassVariant.secondary => (16.0, 0.0, 4.0),
      GlassVariant.floating => (32.0, 0.0, 12.0),
    };
    return [
      BoxShadow(
        color: color,
        blurRadius: blur,
        spreadRadius: spread,
        offset: Offset(0, dy),
      ),
    ];
  }

  // --- Background: gradient + ambient orbs --------------------------------------
  /// Dark scaffold gradient: deep midnight → dark navy → glass surface.
  static const List<Color> gradientDark = [
    Color(0xFF080D20),
    Color(0xFF0E1730),
    Color(0xFF101A35),
  ];

  /// Light scaffold gradient: soft ivory → warm white → white.
  static const List<Color> gradientLight = [
    Color(0xFFF5F3EE),
    Color(0xFFFAF8F3),
    Color(0xFFFFFFFF),
  ];

  /// Decorative orb colours (dark). Kept at low alpha so the worst-case
  /// background behind any glass surface stays dark enough for AA text —
  /// see the contrast test. Positions are set by [GlassBackground].
  static const Color orbIndigoDark = Color(0xFF5146D8);
  static const double orbIndigoAlphaDark = 0.32;
  static const Color orbVioletDark = Color(0xFF8378FF);
  static const double orbVioletAlphaDark = 0.26;
  static const Color orbCyanDark = Color(0xFF54C8E8);
  static const double orbCyanAlphaDark = 0.22;

  /// Decorative orb colours (light). Subtle by design: light glass is
  /// already bright, so orbs are whispers, not washes.
  static const Color orbIndigoLight = Color(0xFF5146D8);
  static const double orbIndigoAlphaLight = 0.12;
  static const Color orbVioletLight = Color(0xFF8378FF);
  static const double orbVioletAlphaLight = 0.10;
  static const Color orbCyanLight = Color(0xFF54C8E8);
  static const double orbCyanAlphaLight = 0.10;

  /// Orb diameter (logical px) — large enough to read as ambient light,
  /// small enough that no orb covers a whole screen.
  static const double orbDiameter = 320;
}

/// Motion tokens — single reconciled palette (Phase 1.5 skill audit §8),
/// extended in Phase 1.6 with [hero].
///
/// Durations: micro-feedback 140ms, press 160ms, card 240ms, screen 280ms,
/// onboarding/hero 350–400ms, stagger step 40ms. The stagger total budget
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

  /// Hero moments (350–450ms band): large glass entrances, onboarding
  /// hero, dashboard header reveals.
  static const Duration hero = Duration(milliseconds: 400);

  static const Duration staggerStep = Duration(milliseconds: 40);

  /// Total entrance budget for a staggered group; delays are capped so
  /// last-child delay + [screen] never exceeds this (480ms < 500ms).
  static const Duration staggerBudget = Duration(milliseconds: 480);

  static const Curve standard = Curves.easeInOutCubicEmphasized;
  static const Curve emphasizedDecelerate = Curves.easeOutCubic;
  static const Curve emphasizedAccelerate = Curves.easeInCubic;
}
