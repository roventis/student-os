import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/theme_provider.dart';

import 'phase15_helpers.dart';

/// Phase 1.5 golden renders: pixel captures of the real widgets at phone
/// size (360x800 logical, DPR 3.0) with the Roboto device font.
///
/// NEVER regenerate these to hide a regression: if a golden fails after
/// generation, fix the UI or the test, not the golden. Goldens render with
/// the test environment's rasterizer, not a device GPU, and the font is
/// the Roboto fixture in test/fixtures/ (the app's device font) — see
/// docs/phases/phase-1.5/screenshots/README.md.
void main() {
  Future<void> pumpPhone(
    WidgetTester tester, {
    UserRole? role = UserRole.student,
    AppThemeMode? themeMode = AppThemeMode.system,
    bool onboardingSeen = true,
  }) async {
    await pumpApp15(
      tester,
      role: role,
      themeMode: themeMode,
      onboardingSeen: onboardingSeen,
      logicalSize: const Size(360, 800),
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

  testWidgets('golden: student dashboard, light', (tester) async {
    await pumpPhone(tester, themeMode: AppThemeMode.light);
    await capture(tester, 'student_dashboard_light');
  });

  testWidgets('golden: student dashboard, dark', (tester) async {
    await pumpPhone(tester, themeMode: AppThemeMode.dark);
    await capture(tester, 'student_dashboard_dark');
  });

  testWidgets('golden: faculty dashboard, light', (tester) async {
    await pumpPhone(tester, role: UserRole.faculty);
    await capture(tester, 'faculty_dashboard_light');
  });

  testWidgets('golden: onboarding page 1', (tester) async {
    await pumpPhone(tester, onboardingSeen: false, role: null);
    expect(find.text('Learn'), findsOneWidget);
    await capture(tester, 'onboarding_page_1');
  });

  testWidgets('golden: role picker', (tester) async {
    await pumpPhone(tester, role: null);
    expect(find.text('Who are you?'), findsOneWidget);
    await capture(tester, 'role_picker');
  });
}
