// Shared pump/setup helpers for the integration tests.
//
// These mirror test/test_helpers.dart and the pumpApp16 helper in
// test/phase16_test.dart (same overrides, same fixed schedule clock, same
// 600 ms home-skeleton advance) but are self-contained here: integration
// tests run on a real device/emulator against the real SharedPreferences
// store, so state is reset by clearing that store instead of by installing
// a mock.
//
// Integration tests CANNOT run on this dev VM (no device/emulator); they
// run in CI on an Android emulator via `flutter test integration_test`.
// See integration_test/screenshots_test.dart for where screenshots land.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_os/app/app.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/glass_provider.dart';
import 'package:student_os/core/providers/onboarding_provider.dart';
import 'package:student_os/core/providers/role_provider.dart';
import 'package:student_os/core/providers/schedule_provider.dart';
import 'package:student_os/core/providers/tasks_provider.dart';
import 'package:student_os/core/providers/theme_provider.dart';
import 'package:student_os/core/services/prefs_service.dart';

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

class _FixedTheme extends ThemeNotifier {
  _FixedTheme(this.mode);
  final AppThemeMode mode;
  @override
  AppThemeMode build() => mode;
}

class _LiveTheme extends ThemeNotifier {
  // No build() override: reads the stored mode from PrefsService, like
  // the real provider. Used by the persistence tests.
}

class _FixedGlassMode extends GlassNotifier {
  _FixedGlassMode(this.mode);
  final GlassMode mode;
  @override
  GlassMode build() => mode;
}

class _LiveGlassMode extends GlassNotifier {
  // No build() override: reads the stored mode from PrefsService, like
  // the real provider. Used by the persistence tests.
}

class _OfflineOn extends OfflineNotifier {
  @override
  bool build() => true;
}

class _OfflineOff extends OfflineNotifier {
  @override
  bool build() => false;
}

/// Clears the real on-device SharedPreferences store so each test starts
/// from a blank slate (no stored role, onboarding flag, theme or glass
/// mode). Call at the start of every test.
Future<void> resetState() async {
  await PrefsService.init();
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
}

/// Pumps the real [StudentOsApp] with onboarding/role/theme/glass/offline
/// state forced via Riverpod overrides.
///
/// Defaults: onboarding seen, role = student, system theme, full glass.
/// Pass `themeMode: null` / `glassMode: null` to use the LIVE providers
/// (which read the persisted choice from SharedPreferences) — that is
/// how the persistence tests verify a stored choice survives a fresh pump.
///
/// The schedule clock is fixed at Wednesday 2026-12-09 08:33, before the
/// first demo class (09:00), so the "Now" state is deterministic.
Future<void> pumpApp(
  WidgetTester tester, {
  bool onboardingSeen = true,
  UserRole? role = UserRole.student,
  bool offline = false,
  AppThemeMode? themeMode = AppThemeMode.system,
  GlassMode? glassMode = GlassMode.full,
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  // All overrides are always present (even when a value is the default):
  // Riverpod forbids changing the override count when the same
  // ProviderScope element is updated by a second pumpWidget in one test.
  await tester.pumpWidget(
    ProviderScope(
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
        glassModeProvider.overrideWith(
          () =>
              glassMode == null ? _LiveGlassMode() : _FixedGlassMode(glassMode),
        ),
        // Fixed Wednesday 08:33, before the first demo class (09:00).
        scheduleNowProvider.overrideWith((ref) => DateTime(2026, 12, 9, 8, 33)),
      ],
      child: const StudentOsApp(),
    ),
  );
  // Advance past the home skeleton timer (600ms) and any delayed loads.
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

/// Taps a bottom-navigation destination by index (labels collide with
/// in-page action buttons, so text lookup is ambiguous).
/// 0 Home, 1 Schedule, 2 Tasks, 3 AI Tutor, 4 Profile.
Future<void> tapNav(WidgetTester tester, int index) async {
  await tester.tap(find.byType(NavigationDestination).at(index));
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

/// Opens Settings from the Profile tab (Profile -> Settings row).
Future<void> openSettings(WidgetTester tester) async {
  await tapNav(tester, 4);
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
  expect(find.text('Appearance'), findsOneWidget);
}

/// Completes onboarding via Skip and picks [role] on the role picker,
/// leaving the app on that role's dashboard. Shared by the role tests
/// and the screenshots test.
Future<void> pickRole(WidgetTester tester, UserRole role) async {
  await tester.ensureVisible(find.text(role.displayName));
  await tester.pumpAndSettle();
  await tester.tap(find.text(role.displayName));
  // Let navigation complete and HomeScreen mount first, then advance
  // past its 600ms skeleton timer (pumpAndSettle alone never fires it).
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}
