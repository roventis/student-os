import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/display_prefs_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

/// Root widget: ProviderScope sits in main.dart; this builds the router
/// app with the user's theme choice and display preferences.
///
/// Phase 1.8 removed the glass-mode setting (and its provider/scope):
/// the surface system has no mode to carry, so the app root only watches
/// the theme provider.
///
/// Wave 3b: the root also applies the local display preferences
/// ([displayPrefsProvider]) — density via `ThemeData.visualDensity`,
/// text size as a minimum `TextScaler` floor, and the app-level reduced
/// motion preference ORed with the system's `disableAnimations`. All
/// three are local-only (see the provider); "System" text size leaves
/// the device scaler untouched.
class StudentOsApp extends ConsumerWidget {
  const StudentOsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final displayPrefs = ref.watch(displayPrefsProvider);
    final router = ref.watch(routerProvider);
    final density = displayPrefs.density.visualDensity;
    return MaterialApp.router(
      title: 'Student OS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(visualDensity: density),
      darkTheme: AppTheme.dark.copyWith(visualDensity: density),
      themeMode: themeMode.materialMode,
      routerConfig: router,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final minScale = displayPrefs.textSize.minScale;
        // A floor only: the scaler is raised to at least minScale and a
        // larger device setting is never reduced.
        //
        // Do NOT use `TextScaler.clamp(minScaleFactor:)` here. The
        // ambient scaler is a platform SystemTextScaler, whose clamp
        // builds a _ClampedTextScaler; framework widgets below us
        // (e.g. NavigationBar, via MediaQuery.withClampedTextScaling
        // with a max below the floor) clamp it again, and
        // _ClampedTextScaler asserts max > min — a 1.3x floor plus a
        // 1.0x max trips it. Instead, compare the ambient scaler's
        // effective scale and swap in a plain linear scaler only when
        // the ambient is below the floor; above the floor the ambient
        // scaler (and its platform curve) is kept untouched.
        final ambient = mediaQuery.textScaler;
        final textScaler =
            minScale == null || ambient.scale(100) >= minScale * 100
            ? ambient
            : TextScaler.linear(minScale);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: textScaler,
            disableAnimations:
                mediaQuery.disableAnimations || displayPrefs.reducedMotion,
          ),
          child: child!,
        );
      },
    );
  }
}
