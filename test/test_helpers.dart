import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/app/app.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/onboarding_provider.dart';
import 'package:student_os/core/providers/role_provider.dart';
import 'package:student_os/core/providers/schedule_provider.dart';
import 'package:student_os/core/providers/tasks_provider.dart';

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

/// Pumps the full app with onboarding/role state forced via overrides.
/// Defaults: onboarding seen, role = student.
Future<void> pumpApp(
  WidgetTester tester, {
  bool onboardingSeen = true,
  UserRole? role = UserRole.student,
  bool offline = false,
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingProvider.overrideWith(
          () => onboardingSeen ? _SeenOnboarding() : _UnseenOnboarding(),
        ),
        roleProvider.overrideWith(() => _FixedRole(role)),
        if (offline) offlineProvider.overrideWith(() => _OfflineOn()),
        // Fixed Wednesday 08:33, before the first demo class (09:00):
        // the schedule "Now" state is deterministic instead of depending
        // on the wall-clock time the suite runs at (see
        // schedule_provider.dart).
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
