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

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();
        expect(find.text('Theme set to Dark'), findsOneWidget);
        expect(
          Theme.of(tester.element(find.text('Appearance'))).brightness,
          Brightness.dark,
        );

        await tester.tap(find.text('Light'));
        await tester.pumpAndSettle();
        expect(find.text('Theme set to Light'), findsOneWidget);
        expect(
          Theme.of(tester.element(find.text('Appearance'))).brightness,
          Brightness.light,
        );

        await tester.tap(find.text('System'));
        await tester.pumpAndSettle();
        expect(find.text('Theme set to System'), findsOneWidget);
        // System brightness follows the device and is not asserted here.
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'theme choice persists across a fresh app pump',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await openSettings(tester);
        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();
        expect(find.text('Theme set to Dark'), findsOneWidget);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('student_os.theme_mode'), 'dark');

        // Fresh pump with the real (live) theme provider reads the stored
        // choice back and renders dark. The router is not overridden, so
        // the app stays on the settings screen.
        await pumpApp(tester, themeMode: null);
        expect(
          Theme.of(tester.element(find.text('Appearance'))).brightness,
          Brightness.dark,
        );
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('schedule', () {
    testWidgets('daily/weekly switching', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 1);
      expect(find.text('Daily'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Data Structures'), findsWidgets);

      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      expect(find.text('Tue'), findsOneWidget);
      // The schedule screen has two scrollables (the horizontal
      // subject-chip row and the weekly list), so scope the scroll to
      // the keyed weekly list.
      await tester.scrollUntilVisible(
        find.text('Fri'),
        200,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('schedule-weekly-list')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Fri'), findsOneWidget);

      await tester.tap(find.text('Daily'));
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsOneWidget);
    }, timeout: const Timeout(Duration(minutes: 5)));
  });

  group('tasks', () {
    testWidgets('create a task', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Prepare physics notes');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Prepare physics notes'), findsOneWidget);
      expect(find.text('3 pending · 1 done'), findsOneWidget);
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('complete a task', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 2);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Prepare physics notes');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byWidgetPredicate(
          (w) =>
              w is Checkbox &&
              w.semanticLabel == 'Mark Prepare physics notes as done',
        ),
      );
      await tester.pumpAndSettle();
      // The checkbox flips to its "mark as not done" state.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Checkbox &&
              w.semanticLabel == 'Mark Prepare physics notes as not done',
        ),
        findsOneWidget,
      );
      expect(find.text('2 pending · 2 done'), findsOneWidget);
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('delete a completed task', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 2);
      // Seed t3 'Read OS chapter 4' is done; its row carries the
      // semantic label 'Read OS chapter 4, Today, Low priority, done'.
      // Rows render in seed order (t1, t2, t3), so t3's delete button
      // is the third 'Delete task' tooltip on the screen.
      expect(find.text('Read OS chapter 4'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete task').at(2));
      await tester.pumpAndSettle();
      expect(find.text('Delete task?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Read OS chapter 4'), findsNothing);
      expect(find.text('2 pending · 0 done'), findsOneWidget);
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('filter tasks by status', (tester) async {
      await resetState();
      await pumpApp(tester);
      await tapNav(tester, 2);

      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Filter tasks'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      // Only the completed seed task remains visible.
      expect(find.text('Read OS chapter 4'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsNothing);
      expect(find.text('Finish DBMS ER diagram'), findsNothing);
      expect(find.text('Filter • active'), findsOneWidget);
    }, timeout: const Timeout(Duration(minutes: 5)));
  });

  group('AI assistant', () {
    testWidgets(
      'demo interface renders with greeting and suggestions',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await tapNav(tester, 3);
        expect(find.text('AI Study Assistant'), findsOneWidget);
        expect(
          find.textContaining("Hi, I'm your study assistant (demo)"),
          findsOneWidget,
        );
        expect(
          find.textContaining('AI backend not connected in Phase 1'),
          findsOneWidget,
        );
        expect(find.text('Explain photosynthesis'), findsOneWidget);
        expect(find.text('Binary trees'), findsOneWidget);
        expect(find.text('Make a revision plan'), findsOneWidget);
        expect(find.text('Give me a practice question'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'canned reply answers a concept question',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await tapNav(tester, 3);
        await tester.enterText(
          find.byType(TextField),
          'Explain photosynthesis',
        );
        await tester.tap(find.byIcon(Icons.send));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(find.textContaining('plants convert sunlight'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('notifications', () {
    testWidgets(
      'notifications screen loads the announcement list',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await tapNav(tester, 4);
        await tester.ensureVisible(find.text('Notifications'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Notifications'));
        // The screen simulates a 500ms load; pumpAndSettle alone never
        // fires it (same convention as pumpApp/tapNav/pickRole above),
        // so advance past it explicitly before settling.
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Mid-term timetable published'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'notification detail opens from the list and returns',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await tapNav(tester, 4);
        await tester.ensureVisible(find.text('Notifications'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Notifications'));
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mid-term timetable published'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('mid-term examinations begin'),
          findsOneWidget,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Mid-term timetable published'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('search', () {
    testWidgets(
      'search groups results and opens a class result',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        expect(find.text('Try searching for'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'Data Structures');
        await tester.pumpAndSettle();
        expect(find.text('Classes'), findsOneWidget);
        // .last: the result row wins over the search field's text.
        await tester.tap(find.text('Data Structures').last);
        await tester.pumpAndSettle();
        expect(find.text('Daily'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets(
      'search empty state offers Clear search',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'zzzzqqq');
        await tester.pumpAndSettle();
        expect(find.text('No results for "zzzzqqq"'), findsOneWidget);
        await tester.tap(find.text('Clear search'));
        await tester.pumpAndSettle();
        expect(find.text('Try searching for'), findsOneWidget);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });

  group('profile and settings', () {
    testWidgets(
      'profile screen renders identity and actions',
      (tester) async {
        await resetState();
        await pumpApp(tester);
        await tapNav(tester, 4);
        expect(find.text('Aarav Sharma'), findsWidgets);
        expect(find.text('Switch role'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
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
        // Wave 3b rebuild: Display, Accessibility, Notifications and
        // Account sections alongside the original ones.
        expect(find.text('Display'), findsOneWidget);
        expect(find.text('Accessibility'), findsOneWidget);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Account'), findsOneWidget);
        expect(find.text('Device default'), findsOneWidget);
        expect(find.text('Reduced motion'), findsOneWidget);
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
