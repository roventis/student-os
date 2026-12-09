import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Resolved surface recipe for one [SurfaceVariant] in the current theme.
///
/// This is the single place variant + brightness turn into concrete
/// colours and shadow — widgets read it, they never recompute a recipe
/// themselves. Every fill is opaque: there is no blur and no translucency
/// anywhere in the surface system (see `SurfaceTokens`).
class SurfaceMaterial {
  const SurfaceMaterial({
    required this.fill,
    required this.border,
    required this.shadows,
  });

  /// Opaque fill for the variant in the current theme.
  final Color fill;

  /// Hairline outline for the variant in the current theme.
  final Color border;

  final List<BoxShadow> shadows;

  static SurfaceMaterial of(BuildContext context, SurfaceVariant variant) {
    final brightness = Theme.of(context).brightness;
    return SurfaceMaterial(
      fill: SurfaceTokens.fill(variant, brightness),
      border: SurfaceTokens.border(variant, brightness),
      shadows: SurfaceTokens.shadows(variant, brightness),
    );
  }
}

/// The surface primitive every surface widget is built on: one opaque
/// fill, one hairline border, one restrained shadow.
///
/// There is deliberately no [BackdropFilter] here and none anywhere in
/// the surface system — the Phase 1.6 glass system was removed in
/// Phase 1.8 because translucent, blurred surfaces made text contrast
/// depend on whatever happened to sit behind the card and cost a blur
/// filter per surface. Opaque fills keep the WCAG 2.2 AA pairs from
/// `test/surface_contrast_test.dart` true on every screen, in both
/// themes, with no compositing caveats.
///
/// Surfaces may be nested (an inner panel uses the `secondary` variant
/// on a `primary` card), but keep nesting shallow — one inner level —
/// and never put body text on a `secondary` fill inside a `secondary`
/// fill; the contrast pairs are specified per variant, not per nesting
/// depth.
///
/// Text placed on a [SurfaceSurface] must use the theme's `onSurface` /
/// `onSurfaceVariant` colours: those pairs pass WCAG 2.2 AA (≥4.5:1)
/// against every variant fill (see `test/surface_contrast_test.dart`).
/// Never put primary-coloured body text on a surface — primary is for
/// icons and large text only.
class SurfaceSurface extends StatelessWidget {
  const SurfaceSurface({
    super.key,
    required this.child,
    this.variant = SurfaceVariant.primary,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;

  /// Which material recipe to use. Defaults to [SurfaceVariant.primary].
  final SurfaceVariant variant;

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
    final material = SurfaceMaterial.of(context, variant);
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
