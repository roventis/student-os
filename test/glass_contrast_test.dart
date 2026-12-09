import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/theme/tokens.dart';

/// WCAG 2.2 AA contrast verification for the Phase 1.6 glass tokens.
///
/// This is the numeric gate from the design-token-contrast skill: it
/// measures the *tokens*, not rendered pixels, so a fix here is fixed
/// everywhere. Ratios are computed from the real token constants
/// ([AppTokens]/[GlassTokens]), including alpha compositing — a
/// translucent glass fill is measured as its *effective* colour (fill
/// composited over the worst-case background behind it: two decorative
/// orbs overlapping on the scaffold gradient base).
///
/// Targets: normal text ≥ 4.5:1, large text / non-text (icons, borders,
/// primary accents) ≥ 3:1. The ratios printed here are the same values
/// recorded in DESIGN_SYSTEM.md; if a token changes, this test fails
/// until the doc and the token agree again.
void main() {
  group('wcag contrast', () {
    test('luminance helper matches known values', () {
      // White on black is 21:1; #767676 on white is 4.54:1.
      expect(contrastRatio(Colors.white, Colors.black), closeTo(21, 0.01));
      expect(
        contrastRatio(const Color(0xFF767676), Colors.white),
        closeTo(4.54, 0.02),
      );
    });

    test('dark theme: text on plain surfaces', () {
      const surface = AppTokens.surfaceDark; // #101A35
      const background = AppTokens.backgroundDark; // #080D20
      expectRatio(
        'dark primary text on surface',
        AppTokens.textPrimaryDark,
        surface,
        4.5,
      );
      expectRatio(
        'dark secondary text on surface',
        AppTokens.textSecondaryDark,
        surface,
        4.5,
      );
      expectRatio(
        'dark primary text on background',
        AppTokens.textPrimaryDark,
        background,
        4.5,
      );
      expectRatio(
        'dark secondary text on background',
        AppTokens.textSecondaryDark,
        background,
        4.5,
      );
      expectRatio(
        'dark disabled text on surface',
        AppTokens.disabledDark,
        surface,
        4.5,
      );
      expectRatio(
        'dark outlineStrong boundary on surface',
        AppTokens.outlineStrongDark,
        surface,
        3.0,
      );
    });

    test('dark theme: text on glass (worst-case orb overlap)', () {
      for (final variant in GlassVariant.values) {
        final effective = effectiveGlassFill(variant, Brightness.dark);
        expectRatio(
          'dark ${variant.name} primary text on glass',
          AppTokens.textPrimaryDark,
          effective,
          4.5,
        );
        expectRatio(
          'dark ${variant.name} secondary text on glass',
          AppTokens.textSecondaryDark,
          effective,
          4.5,
        );
        // Primary as an accent on glass: large text / icons only (3:1).
        expectRatio(
          'dark ${variant.name} primary accent on glass',
          AppTokens.primaryDark,
          effective,
          3.0,
        );
      }
      // Opaque fallback fills (reduced mode) — no compositing needed.
      for (final variant in GlassVariant.values) {
        final fill = GlassTokens.fallbackFill(variant, Brightness.dark);
        expectRatio(
          'dark ${variant.name} primary text on fallback',
          AppTokens.textPrimaryDark,
          fill,
          4.5,
        );
        expectRatio(
          'dark ${variant.name} secondary text on fallback',
          AppTokens.textSecondaryDark,
          fill,
          4.5,
        );
      }
    });

    test('dark theme: colour-role pairs', () {
      expectRatio(
        'dark onPrimary on primary',
        AppTokens.onPrimaryDark,
        AppTokens.primaryDark,
        4.5,
      );
      expectRatio(
        'dark onSecondary on secondary',
        AppTokens.onSecondaryDark,
        AppTokens.secondaryDark,
        4.5,
      );
      expectRatio(
        'dark onTertiary on tertiary',
        AppTokens.onTertiaryDark,
        AppTokens.tertiaryDark,
        4.5,
      );
      expectRatio(
        'dark onPrimaryContainer on primaryContainer',
        AppTokens.onPrimaryContainerDark,
        AppTokens.primaryContainerDark,
        4.5,
      );
      expectRatio(
        'dark onSecondaryContainer on secondaryContainer',
        AppTokens.onSecondaryContainerDark,
        AppTokens.secondaryContainerDark,
        4.5,
      );
      expectRatio(
        'dark onTertiaryContainer on tertiaryContainer',
        AppTokens.onTertiaryContainerDark,
        AppTokens.tertiaryContainerDark,
        4.5,
      );
      expectRatio(
        'dark error text on surface',
        AppTokens.errorTextDark,
        AppTokens.surfaceDark,
        4.5,
      );
      expectRatio(
        'dark success text on surface',
        AppTokens.successTextDark,
        AppTokens.surfaceDark,
        4.5,
      );
      expectRatio(
        'dark warning text on surface',
        AppTokens.warningTextDark,
        AppTokens.surfaceDark,
        4.5,
      );
      expectRatio(
        'dark info text on surface',
        AppTokens.infoTextDark,
        AppTokens.surfaceDark,
        4.5,
      );
    });

    test('light theme: text on plain surfaces', () {
      const surface = AppTokens.surfaceLight; // #FFFFFF
      const background = AppTokens.backgroundLight; // #F5F3EE ivory
      expectRatio(
        'light primary text on surface',
        AppTokens.textPrimaryLight,
        surface,
        4.5,
      );
      expectRatio(
        'light secondary text on surface',
        AppTokens.textSecondaryLight,
        surface,
        4.5,
      );
      expectRatio(
        'light primary text on background',
        AppTokens.textPrimaryLight,
        background,
        4.5,
      );
      expectRatio(
        'light secondary text on background',
        AppTokens.textSecondaryLight,
        background,
        4.5,
      );
      expectRatio(
        'light disabled text on surface',
        AppTokens.disabledLight,
        surface,
        4.5,
      );
      expectRatio(
        'light outlineStrong boundary on surface',
        AppTokens.outlineStrongLight,
        surface,
        3.0,
      );
    });

    test('light theme: text on glass (worst-case orb overlap)', () {
      for (final variant in GlassVariant.values) {
        final effective = effectiveGlassFill(variant, Brightness.light);
        expectRatio(
          'light ${variant.name} primary text on glass',
          AppTokens.textPrimaryLight,
          effective,
          4.5,
        );
        expectRatio(
          'light ${variant.name} secondary text on glass',
          AppTokens.textSecondaryLight,
          effective,
          4.5,
        );
        expectRatio(
          'light ${variant.name} primary accent on glass',
          AppTokens.primaryLight,
          effective,
          3.0,
        );
      }
      for (final variant in GlassVariant.values) {
        final fill = GlassTokens.fallbackFill(variant, Brightness.light);
        expectRatio(
          'light ${variant.name} primary text on fallback',
          AppTokens.textPrimaryLight,
          fill,
          4.5,
        );
        expectRatio(
          'light ${variant.name} secondary text on fallback',
          AppTokens.textSecondaryLight,
          fill,
          4.5,
        );
      }
    });

    test('light theme: colour-role pairs', () {
      expectRatio(
        'light onPrimary on primary',
        AppTokens.onPrimaryLight,
        AppTokens.primaryLight,
        4.5,
      );
      expectRatio(
        'light onSecondary on secondary',
        AppTokens.onSecondaryLight,
        AppTokens.secondaryLight,
        4.5,
      );
      expectRatio(
        'light onTertiary on tertiary',
        AppTokens.onTertiaryLight,
        AppTokens.tertiaryLight,
        4.5,
      );
      expectRatio(
        'light onPrimaryContainer on primaryContainer',
        AppTokens.onPrimaryContainerLight,
        AppTokens.primaryContainerLight,
        4.5,
      );
      expectRatio(
        'light onSecondaryContainer on secondaryContainer',
        AppTokens.onSecondaryContainerLight,
        AppTokens.secondaryContainerLight,
        4.5,
      );
      expectRatio(
        'light onTertiaryContainer on tertiaryContainer',
        AppTokens.onTertiaryContainerLight,
        AppTokens.tertiaryContainerLight,
        4.5,
      );
      expectRatio(
        'light error text on surface',
        AppTokens.errorTextLight,
        AppTokens.surfaceLight,
        4.5,
      );
      expectRatio(
        'light success text on surface',
        AppTokens.successTextLight,
        AppTokens.surfaceLight,
        4.5,
      );
      expectRatio(
        'light warning text on surface',
        AppTokens.warningTextLight,
        AppTokens.surfaceLight,
        4.5,
      );
      expectRatio(
        'light info text on surface',
        AppTokens.infoTextLight,
        AppTokens.surfaceLight,
        4.5,
      );
    });
  });
}

/// Fails the test with the measured ratio when a pair is below [minimum].
void expectRatio(String name, Color fg, Color bg, double minimum) {
  final ratio = contrastRatio(fg, bg);
  expect(
    ratio,
    greaterThanOrEqualTo(minimum),
    reason:
        '$name: ${fg.toARGB32().toRadixString(16)} on '
        '${bg.toARGB32().toRadixString(16)} is '
        '${ratio.toStringAsFixed(2)}:1 (needs $minimum:1)',
  );
}

/// The effective (composited) colour of a glass fill over the worst-case
/// background behind it: the scaffold gradient base with the two
/// brightest decorative orbs overlapping on it.
Color effectiveGlassFill(GlassVariant variant, Brightness brightness) {
  final base = brightness == Brightness.light
      ? AppTokens.backgroundLight
      : AppTokens.backgroundDark;
  final (orb1, orb1Alpha, orb2, orb2Alpha) = brightness == Brightness.light
      ? (
          GlassTokens.orbIndigoLight,
          GlassTokens.orbIndigoAlphaLight,
          GlassTokens.orbVioletLight,
          GlassTokens.orbVioletAlphaLight,
        )
      : (
          GlassTokens.orbIndigoDark,
          GlassTokens.orbIndigoAlphaDark,
          GlassTokens.orbVioletDark,
          GlassTokens.orbVioletAlphaDark,
        );
  final worstCase = composite(
    orb2,
    orb2Alpha,
    composite(orb1, orb1Alpha, base),
  );
  return composite(
    GlassTokens.fill(variant, brightness),
    GlassTokens.fill(variant, brightness).a,
    worstCase,
  );
}

/// Alpha-composites [fg] (with alpha [fgAlpha], 0–1) over opaque [bg].
Color composite(Color fg, double fgAlpha, Color bg) {
  int channel(double f, double b) => (fgAlpha * f + (1 - fgAlpha) * b).round();
  return Color.fromARGB(
    0xFF,
    channel(fg.r * 255, bg.r * 255),
    channel(fg.g * 255, bg.g * 255),
    channel(fg.b * 255, bg.b * 255),
  );
}

/// WCAG 2.2 relative luminance (sRGB, 0–1).
double relativeLuminance(Color color) {
  double linear(double channel) {
    final c = channel / 255;
    return c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4) as double;
  }

  return 0.2126 * linear(color.r * 255) +
      0.7152 * linear(color.g * 255) +
      0.0722 * linear(color.b * 255);
}

/// WCAG contrast ratio between two opaque colours.
double contrastRatio(Color fg, Color bg) {
  final l1 = relativeLuminance(fg);
  final l2 = relativeLuminance(bg);
  final (light, dark) = l1 >= l2 ? (l1, l2) : (l2, l1);
  return (light + 0.05) / (dark + 0.05);
}
