import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/providers/glass_provider.dart';
import '../../../core/theme/tokens.dart';

/// Resolved glass recipe for one [GlassVariant] in the current theme and
/// glass mode. This is the single place variant + brightness + mode turn
/// into concrete colours, blur and shadow — widgets read it, they never
/// recompute a recipe themselves.
class GlassMaterial {
  const GlassMaterial({
    required this.fill,
    required this.border,
    required this.blurSigma,
    required this.shadows,
    required this.isReduced,
  });

  /// Translucent fill (full mode) or opaque fallback fill (reduced mode).
  final Color fill;

  /// Light-catching edge (full mode) or hairline outline (reduced mode).
  final Color border;

  /// Blur sigma; 0 in reduced mode (the filter is skipped entirely).
  final double blurSigma;

  final List<BoxShadow> shadows;

  /// True when the reduced-blur fallback is active.
  final bool isReduced;

  static GlassMaterial of(BuildContext context, GlassVariant variant) {
    final brightness = Theme.of(context).brightness;
    final reduced = GlassModeScope.of(context) == GlassMode.reduced;
    if (reduced) {
      return GlassMaterial(
        fill: GlassTokens.fallbackFill(variant, brightness),
        border: GlassTokens.fallbackBorder(brightness),
        blurSigma: 0,
        shadows: GlassTokens.shadows(variant, brightness),
        isReduced: true,
      );
    }
    return GlassMaterial(
      fill: GlassTokens.fill(variant, brightness),
      border: GlassTokens.border(variant, brightness),
      blurSigma: GlassTokens.blurSigma(variant),
      shadows: GlassTokens.shadows(variant, brightness),
      isReduced: false,
    );
  }
}

/// The glass primitive every glass widget is built on: one scoped blur,
/// one translucent fill, one light-catching border, one soft shadow.
///
/// Performance contract (glassmorphism + flutter-dev skills):
/// * The [BackdropFilter] is wrapped in a [ClipRRect], so the blur is
///   clipped to this surface only — never full-screen, never leaking.
/// * The filter sits inside a [RepaintBoundary], so repaints of the
///   content above the glass do not re-run the blur.
/// * Glass surfaces are never nested: a [GlassSurface] child must not
///   contain another [GlassSurface]/[BackdropFilter]. If a surface needs
///   an inner panel, use the opaque container colours from [AppTokens]
///   for the inner element instead.
/// * In [GlassMode.reduced] there is no filter at all — the same widget
///   renders the opaque fallback fill and hairline border.
///
/// Text placed on a [GlassSurface] must use the theme's `onSurface` /
/// `onSurfaceVariant` colours: those pairs pass WCAG 2.2 AA (≥4.5:1)
/// against the fill composited over the worst-case orb background
/// (see `test/glass_contrast_test.dart`). Never put primary-coloured
/// body text on glass — primary is for icons and large text only.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.variant = GlassVariant.primary,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;

  /// Which material recipe to use. Defaults to [GlassVariant.primary].
  final GlassVariant variant;

  final EdgeInsetsGeometry? padding;

  /// Corner radius. Defaults to [AppTokens.radiusM] (16).
  final BorderRadius? borderRadius;

  /// Overrides the recipe border colour (e.g. the error colour for an
  /// invalid input field). The recipe border is used when null.
  final Color? borderColor;

  /// Makes the surface tappable (InkWell with a matching radius).
  final VoidCallback? onTap;

  /// Screen-reader label for the surface. Set it whenever the surface
  /// is tappable or its content is not self-describing.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final material = GlassMaterial.of(context, variant);
    final radius = borderRadius ?? BorderRadius.circular(AppTokens.radiusM);
    final decoration = BoxDecoration(
      color: material.fill,
      borderRadius: radius,
      border: Border.all(color: borderColor ?? material.border),
      boxShadow: material.shadows,
    );

    Widget surface = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );

    if (!material.isReduced) {
      // One scoped blur, isolated from repaints: ClipRRect bounds the
      // filter to this surface, RepaintBoundary keeps content repaints
      // above the glass from re-running the blur.
      surface = RepaintBoundary(
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: material.blurSigma,
              sigmaY: material.blurSigma,
            ),
            child: surface,
          ),
        ),
      );
    }

    if (onTap != null) {
      surface = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: radius, child: surface),
      );
    }

    if (semanticLabel != null) {
      surface = Semantics(
        label: semanticLabel,
        button: onTap != null,
        child: surface,
      );
    }
    return surface;
  }
}
