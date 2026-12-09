import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/prefs_service.dart';

/// How much glass the app renders.
///
/// * [GlassMode.full] — the complete frosted-glass experience:
///   translucent fills + a scoped [BackdropFilter] blur per surface.
/// * [GlassMode.reduced] — the opaque fallback: the same tints at full
///   opacity, the same borders (as hairline outlines) and the same
///   layout, but no blur filter at all. For low-end devices, for users
///   who prefer a calmer/flatter UI, and for any screen that opts out
///   locally via [GlassModeScope].
///
/// The choice is persisted in SharedPreferences (key below) and read by
/// the app root, which installs a [GlassModeScope] above the router.
/// Screens never read the provider directly — they read
/// [GlassModeScope.of], so a subtree can override the mode without
/// touching global state.
enum GlassMode { full, reduced }

extension GlassModeX on GlassMode {
  String get label => switch (this) {
    GlassMode.full => 'Full glass',
    GlassMode.reduced => 'Reduced blur',
  };

  /// True when the mode renders a [BackdropFilter] blur.
  bool get usesBlur => this == GlassMode.full;
}

class GlassNotifier extends Notifier<GlassMode> {
  static const _key = 'student_os.glass_mode';

  @override
  GlassMode build() {
    final stored = PrefsService.getString(_key);
    return GlassMode.values.firstWhere(
      (m) => m.name == stored,
      orElse: () => GlassMode.full,
    );
  }

  Future<void> setMode(GlassMode mode) async {
    state = mode;
    await PrefsService.setString(_key, mode.name);
  }
}

final glassModeProvider = NotifierProvider<GlassNotifier, GlassMode>(
  GlassNotifier.new,
);

/// Inherited scope carrying the effective [GlassMode] for a subtree.
///
/// Installed once by the app root (from [glassModeProvider]); any screen
/// or section can wrap itself in a nested [GlassModeScope] to force the
/// reduced fallback locally — e.g. a dense list that would otherwise
/// stack many blur filters — without changing the global setting.
///
/// [GlassModeScope.of] returns the nearest scope's mode, or
/// [GlassMode.full] when no scope is installed (widgets used standalone
/// in tests keep the full-glass look by default).
class GlassModeScope extends InheritedWidget {
  const GlassModeScope({super.key, required this.mode, required super.child});

  final GlassMode mode;

  static GlassMode of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GlassModeScope>();
    return scope?.mode ?? GlassMode.full;
  }

  @override
  bool updateShouldNotify(GlassModeScope oldWidget) => mode != oldWidget.mode;
}
