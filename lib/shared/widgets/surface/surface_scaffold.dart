import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// System UI styling for surface screens.
///
/// The app is edge-to-edge: the status bar is transparent and its icons
/// must contrast the theme background (dark icons on the ivory light
/// background, light icons on the midnight dark background), and the
/// Android navigation bar is painted the theme surface colour so the
/// gesture area reads as part of the app, not a black strip. Without
/// this, the dark theme shows dark status-bar icons on a dark
/// background — invisible.
///
/// Every screen that renders through [SurfaceScaffold] (and the app
/// shell in `lib/app/router.dart`, which wraps the shell scaffold) gets
/// this style; both call sites compute the same value from the theme,
/// so nesting is harmless.
SystemUiOverlayStyle surfaceSystemUiStyle(BuildContext context) {
  final theme = Theme.of(context);
  final isLight = theme.brightness == Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
    statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
    systemNavigationBarColor: theme.colorScheme.surface,
    systemNavigationBarIconBrightness: isLight
        ? Brightness.dark
        : Brightness.light,
  );
}

/// App-level scaffold for the surface system: a plain [Scaffold] on the
/// theme's scaffold background colour.
///
/// Phase 1.6 painted a gradient + ambient orbs behind every route
/// so frosted surfaces had something to blur. The surface system has
/// no blur and no translucency, so there is nothing behind the content
/// to paint — the scaffold background is the theme background
/// (`#F5F3EE` ivory in light, `#080D20` midnight in dark) and cards sit
/// on it as opaque surfaces.
///
/// This is the background root the app shell renders — routing,
/// navigation and business logic are untouched; only the surface the
/// screens sit on changes.
///
/// Phase 1.8 wave 3a: the scaffold applies [surfaceSystemUiStyle] so
/// status-bar and navigation-bar chrome always match the theme, and
/// the app shell wraps its body in a top [SafeArea] (see
/// `lib/app/router.dart`) so content never renders under the status
/// bar. The scaffold itself does not add safe-area padding — screens
/// that need it (the shell) add it explicitly, so a screen with its
/// own [AppBar] (which already insets for the status bar) is not
/// double-padded.
class SurfaceScaffold extends StatelessWidget {
  const SurfaceScaffold({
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

  /// Passed through to [Scaffold]. The shell keeps this false so a
  /// nested screen's FAB / bottom input row is never covered by the
  /// navigation bar.
  final bool extendBody;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: surfaceSystemUiStyle(context),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        extendBody: extendBody,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        appBar: appBar,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
        body: body,
      ),
    );
  }
}
