import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/theme_provider.dart';
import 'package:student_os/shared/widgets/surface/surface.dart';

import 'phase15_helpers.dart';
import 'test_helpers.dart';

/// Phase 1.8 wave 3a tests: the rebuilt app shell (system areas, header
/// system, bottom navigation) and the redesigned role dashboards
/// (distinct information architecture per role, responsive layouts,
/// text scaling, reduced motion).
///
/// Overflow is asserted implicitly: the framework fails a test on any
/// RenderFlex overflow, so a test that renders without exception proves
/// the layout fits. Every string asserted here was read from the screen
/// it belongs to (no invented copy).
void main() {
  const greetings = <UserRole, String>{
    UserRole.student: 'Good morning, Aarav',
    UserRole.faculty: 'Good morning, Dr. Meera Nair',
    UserRole.institutionAdmin: 'Good morning, Institution Admin',
    UserRole.principal: 'Good morning, Principal',
    UserRole.hod: 'Good morning, Head of Department',
    UserRole.superAdmin: 'Good morning, Super Admin',
    UserRole.parent: 'Good morning, Parent',
  };
  const distinctSections = <UserRole, String>{
    UserRole.student: "Today's classes",
    UserRole.faculty: "Today's teaching schedule",
    UserRole.institutionAdmin: 'Institution overview',
    UserRole.principal: 'Pending institutional actions',
    UserRole.hod: 'Faculty assignments',
    UserRole.superAdmin: 'Platform health',
    UserRole.parent: 'Recent marks',
  };

  group('phase 1.8 wave 3a shell structure', () {
    testWidgets('bottom nav has five labelled destinations, Home selected', (
      tester,
    ) async {
      await pumpApp15(tester);
      expect(find.byType(SurfaceNavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      // Labels collide with in-page quick-action tiles ('Schedule',
      // 'Tasks', 'AI Tutor'), so scope the finders to the nav bar.
      for (final label in [
        'Home',
        'Schedule',
        'Tasks',
        'AI Tutor',
        'Profile',
      ]) {
        expect(
          find.widgetWithText(NavigationDestination, label),
          findsOneWidget,
        );
      }
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
      // Selected state is never colour-only: the bar uses a
      // primaryContainer indicator pill (see the design system §D.4).
      expect(bar.indicatorColor, isNotNull);
    });

    testWidgets('status-bar icons are dark on the light theme', (tester) async {
      await pumpApp15(tester, themeMode: AppThemeMode.light);
      final regions = tester.widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(regions, isNotEmpty);
      expect(
        regions.any((r) => r.value.statusBarIconBrightness == Brightness.dark),
        isTrue,
      );
      expect(
        regions.any((r) => r.value.systemNavigationBarColor != null),
        isTrue,
      );
    });

    testWidgets('status-bar icons are light on the dark theme', (tester) async {
      await pumpApp15(tester, themeMode: AppThemeMode.dark);
      final regions = tester.widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(regions, isNotEmpty);
      expect(
        regions.any((r) => r.value.statusBarIconBrightness == Brightness.light),
        isTrue,
      );
    });

    testWidgets('dashboard content starts below a 47dp status-bar inset', (
      tester,
    ) async {
      // A phone with a 47dp status bar and a 34dp gesture bar.
      // SafeArea reads MediaQuery padding, which the test binding
      // takes from view.padding (not viewPadding) — set that.
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.resetPadding);
      await pumpApp15(
        tester,
        logicalSize: const Size(360, 800),
        devicePixelRatio: 1.0,
      );
      // Without the shell SafeArea the greeting would sit at ~40dp
      // (16dp body padding + eyebrow + gap), under the status bar.
      final top = tester.getTopLeft(find.text('Good morning, Aarav')).dy;
      expect(top, greaterThanOrEqualTo(47));
    });

    testWidgets('nav labels clear a 34dp gesture bar', (tester) async {
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.resetPadding);
      await pumpApp15(
        tester,
        logicalSize: const Size(360, 800),
        devicePixelRatio: 1.0,
      );
      // The bar itself extends to the screen edge (opaque surface, no
      // gap), but its labels sit above the gesture area: the framework
      // NavigationBar applies its own bottom SafeArea.
      final barRect = tester.getRect(find.byType(SurfaceNavigationBar));
      expect(barRect.bottom, 800);
      final labelBottom = tester.getBottomRight(find.text('Home')).dy;
      expect(labelBottom, lessThanOrEqualTo(800 - 34));
    });
  });

  group('phase 1.8 wave 3a dashboard headers', () {
    for (final entry in greetings.entries) {
      testWidgets(
        '${entry.key.displayName} header: greeting, date line, actions',
        (tester) async {
          await pumpApp15(tester, role: entry.key);
          expect(find.text(entry.value), findsOneWidget);
          // The date line comes from the fixed test clock
          // (Wednesday 2026-12-09 08:33).
          expect(
            find.textContaining('Wednesday, 9 December 2026'),
            findsOneWidget,
          );
          expect(find.text(distinctSections[entry.key]!), findsOneWidget);
          // One header, one of each action: notifications + avatar.
          expect(find.byTooltip('Notifications'), findsOneWidget);
          expect(find.byTooltip('Open profile'), findsOneWidget);
        },
      );
    }

    testWidgets('student up-next card shows the first class', (tester) async {
      await pumpApp15(tester);
      expect(find.text('UP NEXT · 09:00–10:00'), findsOneWidget);
      expect(find.text('Quick actions'), findsOneWidget);
      expect(find.text('Academic summary'), findsOneWidget);
      expect(find.text('Attendance summary'), findsOneWidget);
    });

    testWidgets('faculty up-next card keeps the one-handed Mark action', (
      tester,
    ) async {
      await pumpApp15(tester, role: UserRole.faculty);
      expect(find.text('UP NEXT · MARK ATTENDANCE'), findsOneWidget);
      expect(find.text('Mark attendance'), findsOneWidget);
    });
  });

  group('phase 1.8 wave 3a navigation between dashboards', () {
    testWidgets('switch role from profile swaps the dashboard', (tester) async {
      await pumpApp15(tester);
      expect(find.text("Today's classes"), findsOneWidget);

      await tapNav(tester, 4);
      await tester.tap(find.text('Switch role'));
      await tester.pumpAndSettle();
      expect(find.text('Who are you?'), findsOneWidget);

      await tester.ensureVisible(find.text('Faculty'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Faculty'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();
      expect(find.text('Pending evaluations'), findsOneWidget);
      expect(find.text('Good morning, Dr. Meera Nair'), findsOneWidget);

      // And back the other way.
      await tapNav(tester, 4);
      await tester.tap(find.text('Switch role'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Student'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Student'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();
      expect(find.text("Today's classes"), findsOneWidget);
      expect(find.text('Good morning, Aarav'), findsOneWidget);
    });

    testWidgets('bottom nav preserves each tab and returns home', (
      tester,
    ) async {
      await pumpApp15(tester);
      await tapNav(tester, 1);
      expect(find.text('Daily'), findsOneWidget);
      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);
      await tapNav(tester, 0);
      expect(find.text("Today's classes"), findsOneWidget);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
    });
  });

  group('phase 1.8 wave 3a responsive layouts', () {
    const sizes = [Size(320, 568), Size(430, 932)];
    for (final size in sizes) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';
      for (final entry in distinctSections.entries) {
        testWidgets('${entry.key.displayName} dashboard renders at $label', (
          tester,
        ) async {
          await pumpApp15(
            tester,
            role: entry.key,
            logicalSize: size,
            deviceFont: true,
          );
          expect(find.text(entry.value), findsOneWidget);
          expect(find.text(greetings[entry.key]!), findsOneWidget);
        });
      }
    }
  });

  group('phase 1.8 wave 3a text scaling', () {
    for (final scale in [1.3, 1.5]) {
      testWidgets('student dashboard renders at ${scale}x text scale', (
        tester,
      ) async {
        await pumpApp15(tester, textScaleFactor: scale, deviceFont: true);
        expect(find.text("Today's classes"), findsOneWidget);
        expect(find.text('AI Study Assistant'), findsOneWidget);
        expect(find.text('Upcoming assignments'), findsOneWidget);
      });

      testWidgets('faculty dashboard renders at ${scale}x text scale', (
        tester,
      ) async {
        await pumpApp15(
          tester,
          role: UserRole.faculty,
          textScaleFactor: scale,
          deviceFont: true,
        );
        expect(find.text('Pending evaluations'), findsOneWidget);
        expect(find.text('Class performance'), findsOneWidget);
        expect(find.text('Mark attendance'), findsOneWidget);
      });
    }
  });

  group('phase 1.8 wave 3a dark theme', () {
    testWidgets('student dashboard renders at 320x568 in dark theme', (
      tester,
    ) async {
      await pumpApp15(
        tester,
        themeMode: AppThemeMode.dark,
        logicalSize: const Size(320, 568),
        deviceFont: true,
      );
      expect(find.text("Today's classes"), findsOneWidget);
      final context = tester.element(find.text("Today's classes"));
      expect(Theme.of(context).brightness, Brightness.dark);
    });

    testWidgets('principal dashboard renders at 430x932 in dark theme', (
      tester,
    ) async {
      await pumpApp15(
        tester,
        role: UserRole.principal,
        themeMode: AppThemeMode.dark,
        logicalSize: const Size(430, 932),
        deviceFont: true,
      );
      expect(find.text('Pending institutional actions'), findsOneWidget);
      final context = tester.element(
        find.text('Pending institutional actions'),
      );
      expect(Theme.of(context).brightness, Brightness.dark);
    });
  });

  group('phase 1.8 wave 3a reduced motion', () {
    testWidgets('student dashboard renders with animations disabled', (
      tester,
    ) async {
      await pumpApp15(tester, disableAnimations: true);
      expect(find.text("Today's classes"), findsOneWidget);
      expect(find.text('Good morning, Aarav'), findsOneWidget);
    });
  });
}
