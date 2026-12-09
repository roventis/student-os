import 'package:flutter/material.dart';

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
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBody: extendBody,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      body: body,
    );
  }
}
