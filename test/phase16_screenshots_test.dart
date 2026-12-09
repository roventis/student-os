import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/theme_provider.dart';

import 'phase15_helpers.dart';
import 'test_helpers.dart';

/// Phase 1.6 screenshot captures: plain golden renders (no assertions
/// beyond the capture itself) of every screen, at phone size (360x800
/// logical, DPR 3.0) with the Roboto device font, light theme unless the
/// name says dark.
///
/// These are golden-test renders of the actual widgets, NOT screenshots
/// from a running build on a device — see
/// docs/phases/phase-1.6/screenshots/README.md.
///
/// Institution Admin is NOT skipped here (unlike Phase 1.5): the 1.6
/// redesign rebuilt the dashboard on glass panels and the test-font
/// overflow that forced the 1.5 skip is gone — both renders pass cleanly
/// and are pinned by test/phase16_test.dart.
void main() {
  Future<void> pumpPhone(
    WidgetTester tester, {
    UserRole? role = UserRole.student,
    AppThemeMode? themeMode = AppThemeMode.system,
    bool onboardingSeen = true,
    Size logicalSize = const Size(360, 800),
  }) async {
    await pumpApp15(
      tester,
      role: role,
      themeMode: themeMode,
      onboardingSeen: onboardingSeen,
      logicalSize: logicalSize,
      devicePixelRatio: 3.0,
      deviceFont: true,
    );
  }

  Future<void> capture(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('screenshot: onboarding page 1', (tester) async {
    await pumpPhone(tester, onboardingSeen: false, role: null);
    expect(find.text('Learn'), findsOneWidget);
    await capture(tester, 'phase16_onboarding_page_1');
  });

  testWidgets('screenshot: role picker', (tester) async {
    await pumpPhone(tester, role: null);
    expect(find.text('Who are you?'), findsOneWidget);
    await capture(tester, 'phase16_role_picker');
  });

  testWidgets('screenshot: student dashboard, light', (tester) async {
    await pumpPhone(tester, themeMode: AppThemeMode.light);
    await capture(tester, 'phase16_student_dashboard_light');
  });

  testWidgets('screenshot: student dashboard, dark', (tester) async {
    await pumpPhone(tester, themeMode: AppThemeMode.dark);
    await capture(tester, 'phase16_student_dashboard_dark');
  });

  testWidgets('screenshot: faculty dashboard, light', (tester) async {
    await pumpPhone(tester, role: UserRole.faculty);
    await capture(tester, 'phase16_faculty_dashboard_light');
  });

  testWidgets('screenshot: faculty dashboard, dark', (tester) async {
    await pumpPhone(
      tester,
      role: UserRole.faculty,
      themeMode: AppThemeMode.dark,
    );
    await capture(tester, 'phase16_faculty_dashboard_dark');
  });

  testWidgets('screenshot: institution admin dashboard, light', (tester) async {
    await pumpPhone(tester, role: UserRole.institutionAdmin);
    await capture(tester, 'phase16_institution_admin_dashboard_light');
  });

  testWidgets('screenshot: institution admin dashboard, dark', (tester) async {
    await pumpPhone(
      tester,
      role: UserRole.institutionAdmin,
      themeMode: AppThemeMode.dark,
    );
    await capture(tester, 'phase16_institution_admin_dashboard_dark');
  });

  testWidgets('screenshot: principal dashboard, light', (tester) async {
    await pumpPhone(tester, role: UserRole.principal);
    await capture(tester, 'phase16_principal_dashboard_light');
  });

  testWidgets('screenshot: principal dashboard, dark', (tester) async {
    await pumpPhone(
      tester,
      role: UserRole.principal,
      themeMode: AppThemeMode.dark,
    );
    await capture(tester, 'phase16_principal_dashboard_dark');
  });

  testWidgets('screenshot: HOD dashboard, light', (tester) async {
    await pumpPhone(tester, role: UserRole.hod);
    await capture(tester, 'phase16_hod_dashboard_light');
  });

  testWidgets('screenshot: HOD dashboard, dark', (tester) async {
    await pumpPhone(tester, role: UserRole.hod, themeMode: AppThemeMode.dark);
    await capture(tester, 'phase16_hod_dashboard_dark');
  });

  testWidgets('screenshot: super admin dashboard, light', (tester) async {
    await pumpPhone(tester, role: UserRole.superAdmin);
    await capture(tester, 'phase16_super_admin_dashboard_light');
  });

  testWidgets('screenshot: super admin dashboard, dark', (tester) async {
    await pumpPhone(
      tester,
      role: UserRole.superAdmin,
      themeMode: AppThemeMode.dark,
    );
    await capture(tester, 'phase16_super_admin_dashboard_dark');
  });

  testWidgets('screenshot: parent dashboard, light', (tester) async {
    await pumpPhone(tester, role: UserRole.parent);
    await capture(tester, 'phase16_parent_dashboard_light');
  });

  testWidgets('screenshot: parent dashboard, dark', (tester) async {
    await pumpPhone(
      tester,
      role: UserRole.parent,
      themeMode: AppThemeMode.dark,
    );
    await capture(tester, 'phase16_parent_dashboard_dark');
  });

  // No schedule capture in this file: the schedule screen is the one
  // screen that is NOT time-stable — its daily view marks the class
  // "in session" from the wall clock (DateTime.now), so a pixel golden
  // passes outside class hours and fails during them (09:00–10:00,
  // 10:15–11:15, 11:30–12:30). The Phase 1.5 schedule golden
  // (test/goldens/schedule_light.png) has the same flake — it was
  // regenerated 2026-12-09 08:33 UTC in the no-class state and fails
  // while a class is in session; see docs/phases/phase-1.6-report.md §9.
  // The 1.6 schedule screenshot in docs/phases/phase-1.6/screenshots/
  // was captured once (2026-12-09 ~09:00 UTC, Data Structures in
  // session) as a documentation artifact and is not pinned by a test.
  // Do not re-add a schedule pixel golden without first making the
  // "now" state injectable (lib change, needs a phase decision).

  testWidgets('screenshot: tasks', (tester) async {
    await pumpPhone(tester);
    await tapNav(tester, 2);
    await capture(tester, 'phase16_tasks_light');
  });

  // Captured at 480x800, not the standard 360x800: at 360 the 'Mark all'
  // row and the Present/Absent segmented buttons overflow by 44px/48px in
  // the engine test font (TextButton/SegmentedButton labels use the theme
  // text style, which the Roboto wrapper cannot reach). Measured in
  // Roboto the same row is ~247px against 328px available, so it fits on
  // a real device with ~80px slack — a test-environment artifact, not a
  // layout bug. At 480 the test font fits and the render is stripe-free.
  testWidgets('screenshot: attendance', (tester) async {
    await pumpPhone(
      tester,
      role: UserRole.faculty,
      logicalSize: const Size(480, 800),
    );
    await tester.ensureVisible(find.text('Mark').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark').first);
    await tester.pumpAndSettle();
    expect(find.text('Mark attendance'), findsOneWidget);
    await tester.tap(find.textContaining('Data Structures').first);
    await tester.pumpAndSettle();
    expect(find.text('Aarav Sharma'), findsOneWidget);
    await capture(tester, 'phase16_attendance_light');
  });

  testWidgets('screenshot: AI assistant', (tester) async {
    await pumpPhone(tester);
    await tapNav(tester, 3);
    await capture(tester, 'phase16_ai_assistant_light');
  });

  testWidgets('screenshot: notifications', (tester) async {
    await pumpPhone(tester);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Mid-term timetable published'), findsOneWidget);
    await capture(tester, 'phase16_notifications_light');
  });

  testWidgets('screenshot: profile', (tester) async {
    await pumpPhone(tester);
    await tapNav(tester, 4);
    await capture(tester, 'phase16_profile_light');
  });

  testWidgets('screenshot: settings', (tester) async {
    await pumpPhone(tester);
    await tapNav(tester, 4);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await capture(tester, 'phase16_settings_light');
  });
}
