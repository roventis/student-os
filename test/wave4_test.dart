import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/app/app.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/onboarding_provider.dart';
import 'package:student_os/core/providers/role_provider.dart';
import 'package:student_os/core/providers/schedule_provider.dart';
import 'package:student_os/core/providers/theme_provider.dart';

import 'test_helpers.dart';

/// Wave 4 (2026-12-09) visual-QA responsive audit tests: the 320dp /
/// 1.5x-text extreme for every screen the wave-3b matrix had not yet
/// exercised at that combination, plus the 411dp width gap and a
/// reduced-motion render check.
///
/// Every test asserts `tester.takeException()` is null, so any
/// RenderFlex overflow at the exercised size/scale fails the test.
/// Screens that scroll lazily are scrolled end-to-end (settings,
/// profile) so below-fold rows are laid out too — an overflow that
/// only exists below the fold must still fail here.
class _SeenOnboarding4 extends OnboardingNotifier {
  @override
  bool build() => true;
}

class _UnseenOnboarding4 extends OnboardingNotifier {
  @override
  bool build() => false;
}

class _FixedRole4 extends RoleNotifier {
  _FixedRole4(this.role);
  final UserRole? role;
  @override
  UserRole? build() => role;
}

class _FixedTheme4 extends ThemeNotifier {
  _FixedTheme4(this.mode);
  final AppThemeMode mode;
  @override
  AppThemeMode build() => mode;
}

Future<void> pumpWave4(
  WidgetTester tester, {
  UserRole? role = UserRole.student,
  bool onboardingSeen = true,
  AppThemeMode themeMode = AppThemeMode.system,
  Size? surfaceSize,
  double? textScaleFactor,
  bool disableAnimations = false,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  Widget app = ProviderScope(
    overrides: [
      onboardingProvider.overrideWith(
        () => onboardingSeen ? _SeenOnboarding4() : _UnseenOnboarding4(),
      ),
      roleProvider.overrideWith(() => _FixedRole4(role)),
      themeProvider.overrideWith(() => _FixedTheme4(themeMode)),
      scheduleNowProvider.overrideWithValue(DateTime(2026, 12, 9, 8, 33)),
    ],
    child: const StudentOsApp(),
  );
  final base = MediaQueryData.fromView(tester.view);
  if (textScaleFactor != null || disableAnimations) {
    app = MediaQuery(
      data: base.copyWith(
        textScaler: textScaleFactor == null
            ? base.textScaler
            : TextScaler.linear(textScaleFactor),
        disableAnimations: disableAnimations,
      ),
      child: app,
    );
  }
  await tester.pumpWidget(app);
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

/// Scrolls a SingleChildScrollView screen end-to-end by dragging up
/// in steps, laying out every row (ListView-style lazy screens build
/// rows on demand, so a single pump only proves the first viewport).
Future<void> scrollToEnd(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
  }
  await tester.drag(
    find.byType(SingleChildScrollView).first,
    const Offset(0, 6000),
  );
  await tester.pumpAndSettle();
}

/// Opens Settings from the profile tab (tile below the fold on the
/// taller wave-3b profile — scroll it into view first).
Future<void> openSettings4(WidgetTester tester) async {
  await tapNav(tester, 4);
  await tester.ensureVisible(find.text('Settings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
  expect(find.text('Appearance'), findsOneWidget);
}

void main() {
  group('wave 4 responsive', () {
    testWidgets('settings at 320dp, 1.5x text', (tester) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      await openSettings4(tester);
      // Lay out every section, including the below-fold ones.
      for (final section in [
        'Appearance',
        'Display',
        'Accessibility',
        'Notifications',
        'Account',
        'Connectivity',
        'About',
      ]) {
        await tester.ensureVisible(find.text(section).first);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('profile at 320dp, 1.5x text', (tester) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      await tapNav(tester, 4);
      await scrollToEnd(tester);
      await tester.ensureVisible(find.text('Switch role'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Fee balance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('notifications at 320dp, 1.5x text, dark theme', (
      tester,
    ) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
        themeMode: AppThemeMode.dark,
      );
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Mid-term timetable published'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -800));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('AI assistant at 320dp, 1.5x text', (tester) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      await tapNav(tester, 3);
      expect(find.text('AI Study Assistant'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('schedule weekly at 320dp, 1.5x text', (tester) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      await tapNav(tester, 1);
      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      // 'Tue' sits below the fold at 1.5x text — the weekly list is
      // lazy, so drag it down before asserting.
      final weeklyList = find.byKey(const Key('schedule-weekly-list'));
      await tester.drag(weeklyList, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Tue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tasks at 320dp, 1.5x text, filter sheet open', (tester) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Filter tasks'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('attendance at 320dp, 1.5x text', (tester) async {
      await pumpWave4(
        tester,
        role: UserRole.faculty,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      await tester.ensureVisible(find.text('Mark').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark').first);
      await tester.pumpAndSettle();
      expect(find.text('Mark attendance'), findsOneWidget);
      await tester.tap(find.textContaining('Data Structures').first);
      await tester.pumpAndSettle();
      expect(find.text('Aarav Sharma'), findsOneWidget);
      await tester.ensureVisible(find.text('Save attendance'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('onboarding pages at 320dp, 1.5x text', (tester) async {
      await pumpWave4(
        tester,
        onboardingSeen: false,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      for (final title in ['Learn', 'Organise', 'Achieve']) {
        expect(find.text(title), findsOneWidget);
        final next = find.text('Next');
        if (next.evaluate().isNotEmpty) {
          await tester.tap(next);
          await tester.pumpAndSettle();
        }
      }
      expect(find.text('Get started'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('role picker at 320dp, 1.5x text', (tester) async {
      await pumpWave4(
        tester,
        onboardingSeen: true,
        role: null,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
      );
      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Super Admin'), findsOneWidget);
      await tester.ensureVisible(find.text('Super Admin'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('student dashboard at 411dp, light theme', (tester) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(411, 914),
        themeMode: AppThemeMode.light,
      );
      expect(find.text("Today's classes"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('faculty dashboard at 393dp, 1.3x text, dark theme', (
      tester,
    ) async {
      await pumpWave4(
        tester,
        role: UserRole.faculty,
        surfaceSize: const Size(393, 852),
        textScaleFactor: 1.3,
        themeMode: AppThemeMode.dark,
      );
      expect(find.text('Mark attendance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('wave 4 reduced motion', () {
    testWidgets('dashboard and AI screen render with animations off', (
      tester,
    ) async {
      await pumpWave4(
        tester,
        surfaceSize: const Size(360, 640),
        disableAnimations: true,
      );
      expect(find.text("Today's classes"), findsOneWidget);
      await tapNav(tester, 3);
      expect(find.text('AI Study Assistant'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
