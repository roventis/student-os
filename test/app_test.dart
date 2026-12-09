import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/models/user_role.dart';

import 'test_helpers.dart';

void main() {
  group('onboarding', () {
    testWidgets('shows the Learn page first, then advances', (tester) async {
      await pumpApp(tester, onboardingSeen: false, role: null);
      expect(find.text('Learn'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Organise'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Achieve'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
    });

    testWidgets('Skip goes straight to the role picker', (tester) async {
      await pumpApp(tester, onboardingSeen: false, role: null);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Who are you?'), findsOneWidget);
    });

    testWidgets('Get started opens the role picker', (tester) async {
      await pumpApp(tester, onboardingSeen: false, role: null);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(find.text('Who are you?'), findsOneWidget);
    });
  });

  group('role picker', () {
    testWidgets('lists all seven roles', (tester) async {
      await pumpApp(tester, role: null);
      for (final role in UserRole.values) {
        expect(find.text(role.displayName), findsOneWidget);
      }
    });

    testWidgets('picking Student opens the student dashboard', (tester) async {
      await pumpApp(tester, role: null);
      // The Student card sits below the fold; ensureVisible scrolls the
      // enclosing SingleChildScrollView (scrollUntilVisible cannot pick
      // between the two Scrollables on this screen).
      await tester.ensureVisible(find.text('Student'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Student'));
      // Let navigation complete and HomeScreen mount first, then advance
      // past its 600ms skeleton timer (pumpAndSettle alone never fires it).
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.textContaining('Good morning, Aarav'), findsOneWidget);
      expect(find.text('DEMO DATA — not real records'), findsWidgets);
    });
  });

  group('dashboards', () {
    testWidgets('student dashboard renders all sections', (tester) async {
      await pumpApp(tester, role: UserRole.student);
      expect(find.text("Today's classes"), findsOneWidget);
      expect(find.text('Upcoming assignments'), findsOneWidget);
      expect(find.text('AI Study Assistant'), findsOneWidget);
      expect(find.text('Announcements'), findsOneWidget);
      expect(find.text('Data Structures'), findsWidgets);
      expect(find.text('90%'), findsOneWidget);
    });

    testWidgets('faculty dashboard renders', (tester) async {
      await pumpApp(tester, role: UserRole.faculty);
      expect(find.text('Pending evaluations'), findsOneWidget);
      expect(find.text('Assignments to review'), findsOneWidget);
      expect(find.text('Class performance'), findsOneWidget);
      expect(find.text('Mark'), findsWidgets);
    });

    testWidgets('institution admin dashboard renders', (tester) async {
      await pumpApp(tester, role: UserRole.institutionAdmin);
      expect(find.text('Total students'), findsOneWidget);
      expect(find.text('Faculty'), findsOneWidget);
      expect(find.text('Academic alerts'), findsOneWidget);
      expect(find.text('Fee collection'), findsOneWidget);
    });

    testWidgets('principal dashboard renders its own leadership overview', (
      tester,
    ) async {
      await pumpApp(tester, role: UserRole.principal);
      expect(find.textContaining('Good morning, Principal'), findsOneWidget);
      expect(find.text('Total students'), findsOneWidget);
      expect(find.text('Pending institutional actions'), findsOneWidget);
      expect(find.text('Performance trends'), findsOneWidget);
      expect(find.text('Department comparison'), findsOneWidget);
    });

    testWidgets('HOD dashboard renders department overview', (tester) async {
      await pumpApp(tester, role: UserRole.hod);
      expect(
        find.textContaining('Good morning, Head of Department'),
        findsOneWidget,
      );
      expect(find.text('Faculty assignments'), findsOneWidget);
      expect(find.text('Pending approvals'), findsOneWidget);
      expect(find.text('Examination preparation'), findsOneWidget);
    });

    testWidgets('super admin dashboard renders platform overview', (
      tester,
    ) async {
      await pumpApp(tester, role: UserRole.superAdmin);
      expect(find.textContaining('Good morning, Super Admin'), findsOneWidget);
      expect(find.text('Platform health'), findsOneWidget);
      expect(find.text('Institution onboarding'), findsOneWidget);
      expect(find.text('User management'), findsOneWidget);
      expect(find.text('Not connected'), findsOneWidget);
    });

    testWidgets('parent dashboard renders linked student', (tester) async {
      await pumpApp(tester, role: UserRole.parent);
      expect(find.text('Aarav Sharma'), findsWidgets);
      expect(find.text('Fee balance'), findsOneWidget);
      expect(find.text('Recent marks'), findsOneWidget);
      expect(find.text('Data Structures'), findsWidgets);
    });
  });

  group('navigation', () {
    testWidgets('bottom nav reaches Schedule, Tasks, AI and Profile', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapNav(tester, 1);
      expect(find.text('Daily'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);

      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);

      await tapNav(tester, 3);
      expect(find.text('AI Study Assistant'), findsOneWidget);
      expect(
        find.textContaining('AI backend not connected in Phase 1'),
        findsOneWidget,
      );

      await tapNav(tester, 4);
      expect(find.text('Switch role'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('schedule daily/weekly toggle switches views', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 1);
      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      expect(find.text('Tue'), findsOneWidget);
      // The schedule screen now has two scrollables (the horizontal
      // subject-chip row and the weekly list), so scope the scroll to
      // the weekly list. The finder is keyed on the ListView itself —
      // not on a visible row — because rows scroll out of the tree
      // and are disposed while dragging.
      await tester.scrollUntilVisible(
        find.text('Fri'),
        200,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('schedule-weekly-list')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Fri'), findsOneWidget);
    });
  });

  group('tasks', () {
    testWidgets('add, toggle and empty-state flow', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 2);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Prepare physics notes');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Prepare physics notes'), findsOneWidget);

      // Toggle every unchecked task to done -> "All done!" empty state.
      while (find
          .byWidgetPredicate((w) => w is Checkbox && w.value == false)
          .evaluate()
          .isNotEmpty) {
        await tester.tap(
          find
              .byWidgetPredicate((w) => w is Checkbox && w.value == false)
              .first,
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('All done!'), findsOneWidget);
    });

    testWidgets('add dialog validates empty input', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 2);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a task name'), findsOneWidget);
    });
  });

  group('AI assistant', () {
    testWidgets('canned reply answers a concept question', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 3);
      await tester.enterText(find.byType(TextField), 'Explain photosynthesis');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.textContaining('plants convert sunlight'), findsOneWidget);
    });

    testWidgets('refuses to fabricate official records', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 3);
      await tester.enterText(find.byType(TextField), 'What are my grades?');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("can't access official records"),
        findsOneWidget,
      );
    });
  });

  group('attendance marking', () {
    testWidgets('faculty can open marking and toggle a student', (
      tester,
    ) async {
      await pumpApp(tester, role: UserRole.faculty);
      // The per-class Mark buttons sit below the fold at the 800x600 test
      // surface; a real user scrolls to them, so do the same here.
      await tester.ensureVisible(find.text('Mark').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark').first);
      await tester.pumpAndSettle();
      expect(find.text('Mark attendance'), findsOneWidget);
      await tester.tap(find.textContaining('Data Structures').first);
      await tester.pumpAndSettle();
      expect(find.text('Aarav Sharma'), findsOneWidget);
      await tester.tap(find.text('Absent').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save attendance'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Attendance saved locally'), findsOneWidget);
    });
  });

  group('notifications states', () {
    testWidgets('offline shows the error state with Retry', (tester) async {
      await pumpApp(tester, offline: true);
      await tapNav(tester, 4);
      await tester.ensureVisible(find.text('Notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('online loads the announcement list', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 4);
      await tester.ensureVisible(find.text('Notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Mid-term timetable published'), findsOneWidget);
    });
  });

  group('settings', () {
    testWidgets('theme switcher and offline toggle render', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 4);
      // Wave 3b grew the profile screen — scroll the tile into view.
      await tester.ensureVisible(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Simulate offline (demo)'), findsOneWidget);
    });
  });

  group('responsive layouts', () {
    testWidgets('student dashboard renders at 360x640', (tester) async {
      await pumpApp(tester, surfaceSize: const Size(360, 640));
      expect(find.text("Today's classes"), findsOneWidget);
    });

    testWidgets('student dashboard renders at 411x914', (tester) async {
      await pumpApp(tester, surfaceSize: const Size(411, 914));
      expect(find.text("Today's classes"), findsOneWidget);
      expect(find.text('AI Study Assistant'), findsOneWidget);
    });
  });
}
