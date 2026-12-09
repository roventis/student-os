import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/prefs_service.dart';

/// Display density: how tightly content is packed.
///
/// `comfortable` is the default (standard `VisualDensity`); `compact`
/// uses `VisualDensity.compact`, which tightens list tiles, switches,
/// checkboxes and radios. It is a local, on-device preference only —
/// there is no backend to sync it to, and the setting says so in the UI.
/// Persisted in SharedPreferences; in widget tests the service is never
/// initialised, so reads fall back to the defaults.
enum AppDensity { comfortable, compact }

extension AppDensityX on AppDensity {
  String get label {
    switch (this) {
      case AppDensity.comfortable:
        return 'Comfortable';
      case AppDensity.compact:
        return 'Compact';
    }
  }

  VisualDensity get visualDensity {
    switch (this) {
      case AppDensity.comfortable:
        return VisualDensity.standard;
      case AppDensity.compact:
        return VisualDensity.compact;
    }
  }
}

/// App-level text size: follows the device by default, or forces a
/// minimum scale. `large` clamps the ambient scaler to at least 1.3x,
/// `extraLarge` to at least 1.5x — a device setting larger than the
/// chosen floor is never reduced. This is a local preference only.
enum AppTextSize { system, large, extraLarge }

extension AppTextSizeX on AppTextSize {
  /// Labelled 'Device default' (not 'System') so it never collides
  /// with the theme mode's 'System' option on the same screen.
  String get label {
    switch (this) {
      case AppTextSize.system:
        return 'Device default';
      case AppTextSize.large:
        return 'Large';
      case AppTextSize.extraLarge:
        return 'Extra large';
    }
  }

  /// The minimum text scale this choice guarantees.
  double? get minScale {
    switch (this) {
      case AppTextSize.system:
        return null;
      case AppTextSize.large:
        return 1.3;
      case AppTextSize.extraLarge:
        return 1.5;
    }
  }
}

/// Local display preferences (density, text size, reduced motion).
///
/// One notifier owns all three because Settings and the dashboard
/// "Customise" sheet both edit them, and the app root reads all three
/// at once to build the `MediaQuery`/`ThemeData` overrides. Reduced
/// motion here is the *app* preference: it ORs with the system's
/// `MediaQuery.disableAnimations` — either one disables entrances.
class DisplayPrefs {
  const DisplayPrefs({
    this.density = AppDensity.comfortable,
    this.textSize = AppTextSize.system,
    this.reducedMotion = false,
  });

  final AppDensity density;
  final AppTextSize textSize;
  final bool reducedMotion;

  DisplayPrefs copyWith({
    AppDensity? density,
    AppTextSize? textSize,
    bool? reducedMotion,
  }) {
    return DisplayPrefs(
      density: density ?? this.density,
      textSize: textSize ?? this.textSize,
      reducedMotion: reducedMotion ?? this.reducedMotion,
    );
  }
}

class DisplayPrefsNotifier extends Notifier<DisplayPrefs> {
  static const _densityKey = 'student_os.density';
  static const _textSizeKey = 'student_os.text_size';
  static const _reducedMotionKey = 'student_os.reduced_motion';

  @override
  DisplayPrefs build() {
    final density = AppDensity.values.firstWhere(
      (d) => d.name == PrefsService.getString(_densityKey),
      orElse: () => AppDensity.comfortable,
    );
    final textSize = AppTextSize.values.firstWhere(
      (t) => t.name == PrefsService.getString(_textSizeKey),
      orElse: () => AppTextSize.system,
    );
    return DisplayPrefs(
      density: density,
      textSize: textSize,
      reducedMotion: PrefsService.getBool(_reducedMotionKey) ?? false,
    );
  }

  Future<void> setDensity(AppDensity density) async {
    state = state.copyWith(density: density);
    await PrefsService.setString(_densityKey, density.name);
  }

  Future<void> setTextSize(AppTextSize textSize) async {
    state = state.copyWith(textSize: textSize);
    await PrefsService.setString(_textSizeKey, textSize.name);
  }

  Future<void> setReducedMotion(bool value) async {
    state = state.copyWith(reducedMotion: value);
    await PrefsService.setBool(_reducedMotionKey, value);
  }
}

final displayPrefsProvider =
    NotifierProvider<DisplayPrefsNotifier, DisplayPrefs>(
      DisplayPrefsNotifier.new,
    );
