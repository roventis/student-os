import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/app/app.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/onboarding_provider.dart';
import 'package:student_os/core/providers/role_provider.dart';
import 'package:student_os/core/providers/schedule_provider.dart';
import 'package:student_os/core/providers/tasks_provider.dart';
import 'package:student_os/core/providers/theme_provider.dart';

class _SeenOnboarding extends OnboardingNotifier {
  @override
  bool build() => true;
}

class _UnseenOnboarding extends OnboardingNotifier {
  @override
  bool build() => false;
}

class _FixedRole extends RoleNotifier {
  _FixedRole(this.role);
  final UserRole? role;
  @override
  UserRole? build() => role;
}

class _OfflineOn extends OfflineNotifier {
  @override
  bool build() => true;
}

class _FixedTheme extends ThemeNotifier {
  _FixedTheme(this.mode);
  final AppThemeMode mode;
  @override
  AppThemeMode build() => mode;
}

class _LiveTheme extends ThemeNotifier {
  // No build() override: reads the stored mode from PrefsService, like the
  // real provider. Used when a test re-pumps to prove a stored choice is
  // read back (the override count must stay constant across re-pumps).
}

class _OfflineOff extends OfflineNotifier {
  @override
  bool build() => false;
}

bool _deviceFontLoaded = false;

/// Loads the Roboto fixtures (Regular/Medium/Bold) once per test process.
///
/// The app uses the Android system font (Roboto) and its text styles carry
/// no fontFamily, so in `flutter test` they fall back to the engine's test
/// font — which advances ~1em per glyph, roughly twice Roboto's width.
/// That makes width-sensitive layout checks fail spuriously (measured:
/// "Mark attendance" at 13/600 is 195px in the test font vs 99px in
/// Roboto). The fixtures in test/fixtures/ are the Roboto files shipped
/// with the Flutter SDK (Apache 2.0, see Roboto_LICENSE.txt).
///
/// Synchronous file IO on purpose: async `dart:io` reads do not complete
/// inside a test body (the test binding does not drive real IO while the
/// body awaits), so `readAsBytes` hangs here — `readAsBytesSync` works.
Future<void> _loadDeviceFont() async {
  if (_deviceFontLoaded) return;
  final loader = FontLoader('Roboto');
  for (final name in ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold']) {
    final file = File('test/fixtures/$name.ttf');
    if (!file.existsSync()) {
      throw StateError('Missing test font fixture: ${file.path}');
    }
    loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
  }
  await loader.load();
  _deviceFontLoaded = true;
}

/// Phase 1.5 variant of [pumpApp]: same onboarding/role/offline overrides,
/// plus a theme override and a text-scale option.
///
/// [themeMode] forces the app theme. Pass null to use the real
/// [themeProvider] (reads SharedPreferences via PrefsService) — used by
/// the settings-persistence test to prove a stored choice is read back.
/// [logicalSize] + [devicePixelRatio] set the test surface; [textScaleFactor]
/// wraps the app in a MediaQuery with that linear text scaler (verified:
/// the outer MediaQuery reaches inside MaterialApp).
/// [deviceFont] loads the Roboto fixtures and wraps the app in a
/// DefaultTextStyle with fontFamily Roboto, so layout is measured with the
/// same font the app uses on a device. Use it for width-sensitive checks
/// (responsive sizes, goldens); without it the test font's ~2x width
/// produces false overflow failures.
/// [advancePastLoaders] advances past the 600ms home skeleton and the
/// 500ms notifications load; pass false to assert on the loading state.
Future<void> pumpApp15(
  WidgetTester tester, {
  bool onboardingSeen = true,
  UserRole? role = UserRole.student,
  bool offline = false,
  AppThemeMode? themeMode = AppThemeMode.system,
  Size? logicalSize,
  double devicePixelRatio = 1.0,
  double? textScaleFactor,
  bool deviceFont = false,
  bool advancePastLoaders = true,
  bool disableAnimations = false,
}) async {
  if (logicalSize != null) {
    tester.view.physicalSize = Size(
      logicalSize.width * devicePixelRatio,
      logicalSize.height * devicePixelRatio,
    );
    tester.view.devicePixelRatio = devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  // All five overrides are always present (even when a value is the
  // default): Riverpod forbids changing the override count when the same
  // ProviderScope element is updated by a second pumpWidget in one test.
  Widget app = ProviderScope(
    overrides: [
      onboardingProvider.overrideWith(
        () => onboardingSeen ? _SeenOnboarding() : _UnseenOnboarding(),
      ),
      roleProvider.overrideWith(() => _FixedRole(role)),
      themeProvider.overrideWith(
        () => themeMode == null ? _LiveTheme() : _FixedTheme(themeMode),
      ),
      offlineProvider.overrideWith(
        () => offline ? _OfflineOn() : _OfflineOff(),
      ),
      // Fixed Wednesday 08:33, before the first demo class (09:00): the
      // schedule "Now" state — and therefore the schedule golden — is
      // deterministic instead of depending on the wall-clock time the
      // suite runs at (see schedule_provider.dart).
      scheduleNowProvider.overrideWith((ref) => DateTime(2026, 12, 9, 8, 33)),
    ],
    child: const StudentOsApp(),
  );
  if (textScaleFactor != null) {
    final base = MediaQueryData.fromView(tester.view);
    app = MediaQuery(
      data: base.copyWith(textScaler: TextScaler.linear(textScaleFactor)),
      child: app,
    );
  }
  // Reduced motion: MediaQuery.disableAnimations true — entrance
  // animations must skip to their final state (see motion.dart).
  if (disableAnimations) {
    final base = MediaQueryData.fromView(tester.view);
    app = MediaQuery(data: base.copyWith(disableAnimations: true), child: app);
  }
  if (deviceFont) {
    await _loadDeviceFont();
    app = DefaultTextStyle(
      style: const TextStyle(fontFamily: 'Roboto'),
      child: app,
    );
  }
  await tester.pumpWidget(app);
  if (advancePastLoaders) {
    // Advance past the home skeleton timer (600ms) and any delayed loads.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
  }
}
