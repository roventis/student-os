import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/theme/app_theme.dart';
import 'package:student_os/core/theme/tokens.dart';
import 'package:student_os/core/utils/academic_calc.dart';
import 'package:student_os/core/demo_data.dart';

void main() {
  group('design tokens', () {
    test('brand colours match the spec', () {
      expect(AppTokens.midnightNavy, const Color(0xFF0A0F24));
      // Phase 1.6 glass palette (deliberate spec change from Phase 1.5's
      // #5B5BD6 / #7C7CF4): indigo primary, electric-violet dark primary.
      expect(AppTokens.midnightNavyDark, const Color(0xFF080D20));
      expect(AppTokens.ivory, const Color(0xFFF5F3EE));
      expect(AppTokens.offWhite, const Color(0xFFF7F8FA));
      expect(AppTokens.primaryLight, const Color(0xFF5146D8));
      expect(AppTokens.primaryDark, const Color(0xFF8378FF));
      expect(AppTokens.secondaryLight, const Color(0xFF0E7490));
      expect(AppTokens.secondaryDark, const Color(0xFF54C8E8));
      expect(AppTokens.success, const Color(0xFF16A34A));
      expect(AppTokens.warning, const Color(0xFFD97706));
      expect(AppTokens.error, const Color(0xFFDC2626));
    });

    test('radii and spacing follow the 8pt grid', () {
      expect(AppTokens.radiusS, 12);
      expect(AppTokens.radiusM, 16);
      expect(AppTokens.space8, 8);
      expect(AppTokens.space16, 16);
      expect(AppTokens.minTouchTarget, 48);
    });
  });

  group('themes', () {
    test('light theme is light, dark theme is dark', () {
      expect(AppTheme.light.brightness, Brightness.light);
      expect(AppTheme.dark.brightness, Brightness.dark);
      expect(AppTheme.light.colorScheme.brightness, Brightness.light);
      expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    });

    test('light and dark primaries differ and match tokens', () {
      expect(AppTheme.light.colorScheme.primary, AppTokens.primaryLight);
      expect(AppTheme.dark.colorScheme.primary, AppTokens.primaryDark);
      expect(
        AppTheme.light.colorScheme.primary,
        isNot(AppTheme.dark.colorScheme.primary),
      );
    });

    test('both themes use Material 3', () {
      expect(AppTheme.light.useMaterial3, isTrue);
      expect(AppTheme.dark.useMaterial3, isTrue);
    });
  });

  group('demo data integrity', () {
    test('student attendance computes to a sane percentage', () {
      final pct = attendancePercentage(
        attended: DemoData.attendanceAttended,
        total: DemoData.attendanceTotal,
      );
      expect(pct, greaterThan(0));
      expect(pct, lessThanOrEqualTo(100));
    });

    test('every list used by a screen is non-empty', () {
      expect(DemoData.todaysClasses, isNotEmpty);
      expect(DemoData.upcomingAssignments, isNotEmpty);
      expect(DemoData.announcements, isNotEmpty);
      expect(DemoData.weeklyTimetable, isNotEmpty);
      expect(DemoData.classStudents, isNotEmpty);
      expect(DemoData.linkedStudentMarks, isNotEmpty);
      expect(DemoData.academicAlerts, isNotEmpty);
      expect(DemoData.seedTasks(), isNotEmpty);
    });

    test('no mark exceeds its total', () {
      for (final mark in DemoData.linkedStudentMarks) {
        expect(mark.score, lessThanOrEqualTo(mark.total));
        expect(mark.score, greaterThanOrEqualTo(0));
      }
    });

    test('weekly timetable covers every weekday', () {
      final days = DemoData.weeklyTimetable.map((c) => c.day).toSet();
      for (final day in DemoData.weekDays) {
        expect(days, contains(day));
      }
    });

    test('fee balance from demo numbers is positive', () {
      expect(
        feeBalance(totalFee: 85000, paid: 66500),
        DemoData.parentFeeBalance,
      );
    });
  });
}
