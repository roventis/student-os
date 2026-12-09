import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// The glass background: a layered gradient with three ambient orbs.
///
/// The gradient runs top → bottom (deep midnight → dark navy in dark,
/// soft ivory → white in light). The orbs are soft radial-gradient
/// circles — no blur filter is used to draw them, so the background
/// itself costs one paint, not a [BackdropFilter]. Orbs sit mostly
/// off-screen at the corners, so they tint the edges of the glass
/// surfaces floating above them without ever sitting behind body text
/// at full strength; their alphas are capped so text on glass still
/// passes WCAG 2.2 AA even where two orbs overlap (see
/// `test/glass_contrast_test.dart`).
///
/// This widget is the background root of [GlassScaffold]. It is painted
/// once per route — never per card — and never scrolls with content.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final gradient = isLight
        ? GlassTokens.gradientLight
        : GlassTokens.gradientDark;
    final indigo = isLight
        ? GlassTokens.orbIndigoLight.withValues(
            alpha: GlassTokens.orbIndigoAlphaLight,
          )
        : GlassTokens.orbIndigoDark.withValues(
            alpha: GlassTokens.orbIndigoAlphaDark,
          );
    final violet = isLight
        ? GlassTokens.orbVioletLight.withValues(
            alpha: GlassTokens.orbVioletAlphaLight,
          )
        : GlassTokens.orbVioletDark.withValues(
            alpha: GlassTokens.orbVioletAlphaDark,
          );
    final cyan = isLight
        ? GlassTokens.orbCyanLight.withValues(
            alpha: GlassTokens.orbCyanAlphaLight,
          )
        : GlassTokens.orbCyanDark.withValues(
            alpha: GlassTokens.orbCyanAlphaDark,
          );

    Widget orb(Color color, Alignment alignment) {
      return Align(
        alignment: alignment,
        child: Container(
          width: GlassTokens.orbDiameter,
          height: GlassTokens.orbDiameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradient,
        ),
      ),
      child: Stack(
        children: [
          // Orbs are decorative: excluded from semantics.
          ExcludeSemantics(
            child: Stack(
              children: [
                orb(indigo, Alignment.topLeft),
                orb(violet, Alignment.topRight),
                orb(cyan, Alignment.bottomLeft),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// App-level scaffold for the glass system: the [GlassBackground] painted
/// once behind the route, with the route's content above it.
///
/// This is the background root the app shell renders — routing,
/// navigation and business logic are untouched; only the surface the
/// screens sit on changes. Screens that have not been redesigned yet
/// keep their existing (opaque) cards, which stay fully readable over
/// the gradient because their fills are opaque.
///
/// Set [extendBody] to true when a glass navigation bar or FAB floats
/// over scrolling content (the shell does this). The scaffold
/// background itself is transparent — the gradient is the background.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.extendBody = false,
    this.resizeToAvoidBottomInset,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// When true, [body] extends behind [bottomNavigationBar] /
  /// [floatingActionButton] so glass chrome floats over content.
  /// WARNING: only use this when the screen has no FAB or bottom input
  /// row of its own — with it true, a nested scaffold's FAB docks at
  /// the very bottom of the body and the nav bar's blur layer covers
  /// it and intercepts its taps. The app shell keeps this false.
  final bool extendBody;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: extendBody,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      body: Stack(
        children: [
          const Positioned.fill(child: GlassBackground()),
          Positioned.fill(child: body),
        ],
      ),
    );
  }
}
