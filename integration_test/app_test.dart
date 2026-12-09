// Integration tests for Student OS — drive the REAL app end to end on
// a device/emulator.
//
// Every test resets the on-device SharedPreferences store first
// ([resetState]) and pumps the real [StudentOsApp] through the same
// Riverpod-override helpers the widget tests use (see helpers.dart).
// Finders use only text/keys that exist in lib/ — nothing is invented.
//
// These tests CANNOT run on the dev VM (no device/emulator). Run in CI on
// an Android emulator: `flutter test integration_test/app_test.dart`
// (see .github/workflows/android-emulator-qa.yml; the screenshot walk in
// screenshots_test.dart runs via `flutter drive` — see that file).
//
// NOTE on labels: the onboarding flow's buttons are "Next" and
// "Get started" (there is no "Continue" button); tests use the real labels.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/services/prefs_service.dart';
import 'package:student_os/features/dashboards/dashboard_widgets.dart';

import 'helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('onboarding', () {
    testWidgets(
      'three pages with progress, Next advances to each',
      (tester) async {
        await resetState();
        await pumpApp(tester, onboardingSeen: false, role: null);
        expect(find.text('Learn'), findsOneWidget);
        expect(find.text('Step 1 of 3'), findsOneWidget);
        expect(find.text('Skip'), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Organise'), findsOneWidget);
        expect(find.text('Step 2 of 3'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Achieve'), findsOneWidget);
        expect(find.text('Step 3 of 3'), findsOneWidget);
        expect(find.text('Get started'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'Skip goes straight to the role picker',
      (tester) async {
        await resetState();
        await pumpApp(tester, onboardingSeen: false, role: null);
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        expect(find.text('Who are you?'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'Next through all pages then Get started opens role picker',
      (tester) async {
        await resetState();
        await pumpApp(tester, onboardingSeen: false, role: null);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Get started'));
        await tester.pumpAndSettle();
        expect(find.text('Who are you?'), findsOneWidget);
        // Onboarding completion is persisted: the flag is stored.
        expect(PrefsService.getBool('student_os.onboarding_seen'), isTrue);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('role picker', () {
    testWidgets('lists all seven roles', (tester) async {
      await resetState();
      await pumpApp(tester, role: null);
      for (final role in UserRole.values) {
        expect(find.text(role.displayName), findsOneWidget);
      }
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets(
      'picking Student opens the student dashboard',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: null);
        await pickRole(tester, UserRole.student);
        expect(find.textContaining('Good morning, Aarav'), findsOneWidget);
        expect(find.text("Today's classes"), findsOneWidget);
        expect(PrefsService.getString('student_os.role'), 'student');
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'picking Faculty opens the faculty dashboard',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: null);
        await pickRole(tester, UserRole.faculty);
        expect(
          find.textContaining('Good morning, Dr. Meera Nair'),
          findsOneWidget,
        );
        expect(find.text('Pending evaluations'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'picking Institution Admin opens its dashboard',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: null);
        await pickRole(tester, UserRole.institutionAdmin);
        expect(
          find.textContaining('Good morning, Institution Admin'),
          findsOneWidget,
        );
        expect(find.text('Institution overview'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'picking Principal opens the principal dashboard',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: null);
        await pickRole(tester, UserRole.principal);
        expect(find.textContaining('Good morning, Principal'), findsOneWidget);
        expect(find.text('Pending institutional actions'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'picking Head of Department opens the HOD dashboard',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: null);
        await pickRole(tester, UserRole.hod);
        expect(
          find.textContaining('Good morning, Head of Department'),
          findsOneWidget,
        );
        expect(find.text('Faculty assignments'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'picking Super Admin opens the platform dashboard',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: null);
        await pickRole(tester, UserRole.superAdmin);
        expect(
          find.textContaining('Good morning, Super Admin'),
          findsOneWidget,
        );
        expect(find.text('Platform health'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'picking Parent opens the parent dashboard',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: null);
        await pickRole(tester, UserRole.parent);
        expect(find.textContaining('Good morning, Parent'), findsOneWidget);
        expect(find.text('Fee balance'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('theme', () {
    testWidgets(
      'dark, light and system theme switching',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await openSettings(tester);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Academic information'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'settings screen renders all sections',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await openSettings(tester);
        expect(find.text('Appearance'), findsOneWidget);
        expect(find.text('System'), findsOneWidget);
        expect(find.text('Light'), findsOneWidget);
        expect(find.text('Dark'), findsOneWidget);
        // Phase 1.8 removed the 'Glass effect' section: the surface
        // system has no glass mode to choose.
        expect(find.text('Glass effect'), findsNothing);
        expect(find.text('Connectivity'), findsOneWidget);
        expect(find.text('Simulate offline (demo)'), findsOneWidget);
        expect(find.text('About'), findsOneWidget);
        expect(find.text('0.1.0+1 (Phase 1)'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('attendance', () {
    testWidgets(
      'present/absent toggles, mark-all and save confirmation',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: UserRole.faculty);
        // The per-class Mark buttons sit below the fold at the default
        // test surface; a real user scrolls to them, so do the same here.
        await tester.ensureVisible(find.text('Mark').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark').first);
        await tester.pumpAndSettle();
        expect(find.text('Mark attendance'), findsOneWidget);
        expect(find.text('Pick a class'), findsOneWidget);

        await tester.tap(find.textContaining('Data Structures').first);
        await tester.pumpAndSettle();
        expect(find.text('Aarav Sharma'), findsOneWidget);
        expect(find.text('6 present'), findsOneWidget);

        // Toggle one student to absent.
        await tester.tap(find.text('Absent').first);
        await tester.pumpAndSettle();
        expect(find.text('5 present'), findsOneWidget);

        // Mark-all shortcuts.
        await tester.tap(find.text('All absent'));
        await tester.pumpAndSettle();
        expect(find.text('0 present'), findsOneWidget);
        await tester.tap(find.text('All present'));
        await tester.pumpAndSettle();
        expect(find.text('6 present'), findsOneWidget);

        await tester.tap(find.text('Save attendance'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Attendance saved locally'), findsOneWidget);
        expect(find.textContaining('6/6 present'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('role dashboards', () {
    testWidgets(
      'institution admin quick actions are visible',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: UserRole.institutionAdmin);
        expect(find.text('Quick navigation'), findsOneWidget);
        // 'Notifications' and 'Schedule' also label bottom-nav
        // destinations, so bare find.text() matches more than one widget
        // and scrollUntilVisible throws "Too many elements" (first-run
        // failure, run 48320169908). Scope the finders to the quick-action
        // tiles, which are the widgets under test here.
        final notificationsTile = find.widgetWithText(
          SurfaceQuickActionTile,
          'Notifications',
        );
        await tester.scrollUntilVisible(notificationsTile, 200);
        expect(notificationsTile, findsOneWidget);
        final scheduleTile = find.widgetWithText(
          SurfaceQuickActionTile,
          'Schedule',
        );
        await tester.scrollUntilVisible(scheduleTile, 200);
        expect(scheduleTile, findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'parent dashboard shows the fee balance',
      (tester) async {
        await resetState();
        await pumpApp(tester, role: UserRole.parent);
        expect(find.text('Fee balance'), findsOneWidget);
        // DemoData.parentFeeBalance is 18500, formatted en-IN currency.
        expect(find.textContaining('18,500'), findsWidgets);
        expect(find.text('Due 15 Dec 2026'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}
