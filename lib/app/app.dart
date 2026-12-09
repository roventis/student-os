import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/glass_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

/// Root widget: ProviderScope sits in main.dart; this builds the router
/// app with the user's theme choice.
///
/// The [GlassModeScope] installed here carries the persisted glass mode
/// (full frosted glass vs the reduced-blur fallback) to every route, so
/// glass widgets read it with `GlassModeScope.of(context)` and screens
/// can override it locally without touching global state.
class StudentOsApp extends ConsumerWidget {
  const StudentOsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final glassMode = ref.watch(glassModeProvider);
    final router = ref.watch(routerProvider);
    return GlassModeScope(
      mode: glassMode,
      child: MaterialApp.router(
        title: 'Student OS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode.materialMode,
        routerConfig: router,
      ),
    );
  }
}
