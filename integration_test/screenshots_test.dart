// Screenshot walk for Student OS — one testWidgets per stop, so the
// Android surface conversion (see below) is reverted between stops.
//
// WHERE THE SCREENSHOTS LAND (Flutter 3.35.7, verified against the
// installed SDK — NOT the host cwd, NOT build/ by default):
//
// `binding.takeScreenshot(name)` does NOT write a file. On Android/iOS
// it asks the native plugin (`captureScreenshot`, UiAutomation/view
// capture —
// packages/integration_test/android/.../IntegrationTestPlugin.java) for
// PNG bytes and appends `{screenshotName, bytes}` to
// `reportData['screenshots']`
// (packages/integration_test/lib/integration_test.dart, takeScreenshot).
// Files appear only on the HOST side, and only if the driver handles them:
//   * `flutter drive` with the default `integrationDriver()` writes the
//     whole response — screenshots embedded as base64 — to a single JSON
//     file, `<testOutputsDirectory>/integration_response_data.json`.
//     `testOutputsDirectory` is `$FLUTTER_TEST_OUTPUTS_DIR` when set,
//     otherwise `build/` (so by default
//     `build/integration_response_data.json`). No per-name PNG files.
//   * `flutter drive` with the extended driver (`integrationDriver` from
//     package:integration_test/integration_test_driver_extended.dart,
//     called with an `onScreenshot` callback) calls
//     `onScreenshot(name, bytes, args)` once per screenshot; the driver
//     callback itself must write `<name>.png` — that is the route that
//     produces one PNG file per name below. (In Flutter 3.35.7 the entry
//     point is named `integrationDriver`, not `integrationDriverExtended`.)
//   * Plain `flutter test integration_test` has NO screenshot/file
//     handling in flutter_tools: nothing lands on disk; the bytes live
//     only in the test result's reportData.
//
// WORKFLOW NOTE: to collect one PNG per name below, run this file with
// `flutter drive` and a driver that uses `integrationDriver` (from
// integration_test_driver_extended.dart) with an `onScreenshot` callback
// writing `<name>.png` into the artifacts directory. The 12 names below
// are the contract.
//
// Android only: `convertFlutterSurfaceToImage()` must be called (and a
// frame pumped) before `takeScreenshot`; after conversion the Flutter
// surface is an image, so each stop does all navigation FIRST, then
// converts, pumps once, and screenshots. The binding's tearDown reverts
// the surface at the end of each test.
//
// These tests CANNOT run on the dev VM (no device/emulator). Run in CI
// on an Android emulator.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/theme_provider.dart';

import 'helpers.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Converts the Android surface to an image, pumps one frame, then
  /// captures the screenshot under [name]. Call only after the stop is
  /// fully navigated to and settled.
  Future<void> shoot(WidgetTester tester, String name) async {
    await binding.convertFlutterSurfaceToImage();
    await tester.pump(const Duration(milliseconds: 300));
    await binding.takeScreenshot(name);
  }

  group('screenshots', () {
    testWidgets('onboarding', (tester) async {
      await resetState();
      await pumpApp(tester, onboardingSeen: false, role: null);
      await shoot(tester, 'onboarding');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('role picker', (tester) async {
      await resetState();
      await pumpApp(tester, role: null);
      await shoot(tester, 'role_picker');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('student dashboard dark', (tester) async {
      await resetState();
      await pumpApp(tester, themeMode: AppThemeMode.dark);
      await shoot(tester, 'student_dashboard_dark');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('student dashboard light', (tester) async {
      await resetState();
      await pumpApp(tester, themeMode: AppThemeMode.light);
      await shoot(tester, 'student_dashboard_light');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('faculty dashboard', (tester) async {
      await resetState();
      await pumpApp(tester, role: UserRole.faculty);
      await shoot(tester, 'faculty_dashboard');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('institution admin dashboard', (tester) async {
      await resetState();
      await pumpApp(tester, role: UserRole.institutionAdmin);
      await shoot(tester, 'institution_admin_dashboard');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('attendance', (tester) async {
      await resetState();
      await pumpApp(tester, role: UserRole.faculty);
      await tester.ensureVisible(find.text('Mark').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark').first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Data Structures').first);
      await tester.pumpAndSettle();
      expect(find.text('Aarav Sharma'), findsOneWidget);
      await shoot(tester, 'attendance');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('schedule', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 1);
      await shoot(tester, 'schedule');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('tasks', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 2);
      await shoot(tester, 'tasks');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('search', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Data Structures');
      await tester.pumpAndSettle();
      expect(find.text('Classes'), findsOneWidget);
      await shoot(tester, 'search');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('ai assistant', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 3);
      await shoot(tester, 'ai_assistant');
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('settings', (tester) async {
      await resetState();
      await pumpApp(tester);
      await openSettings(tester);
      await shoot(tester, 'settings');
    }, timeout: const Timeout(Duration(minutes: 5)));
  });
}
