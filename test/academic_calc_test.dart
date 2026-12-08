import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/utils/academic_calc.dart';

void main() {
  group('attendancePercentage', () {
    test('computes the demo student attendance', () {
      final pct = attendancePercentage(attended: 86, total: 96);
      expect(pct, closeTo(89.58, 0.01));
    });

    test('returns 0 when there are no classes', () {
      expect(attendancePercentage(attended: 0, total: 0), 0);
      expect(attendancePercentage(attended: 5, total: 0), 0);
    });

    test('clamps attended to total', () {
      expect(attendancePercentage(attended: 120, total: 100), 100);
    });

    test('returns 100 for full attendance', () {
      expect(attendancePercentage(attended: 40, total: 40), 100);
    });
  });

  group('letterGrade', () {
    test('grade boundaries follow the documented default scale', () {
      expect(letterGrade(95), 'A+');
      expect(letterGrade(90), 'A+');
      expect(letterGrade(85), 'A');
      expect(letterGrade(80), 'A');
      expect(letterGrade(75), 'B+');
      expect(letterGrade(65), 'B');
      expect(letterGrade(55), 'C');
      expect(letterGrade(45), 'D');
      expect(letterGrade(40), 'D');
      expect(letterGrade(39.9), 'F');
      expect(letterGrade(0), 'F');
    });
  });

  group('feeBalance', () {
    test('total minus paid', () {
      expect(feeBalance(totalFee: 85000, paid: 66500), 18500);
    });

    test('never negative', () {
      expect(feeBalance(totalFee: 1000, paid: 1500), 0);
    });

    test('zero when fully paid', () {
      expect(feeBalance(totalFee: 5000, paid: 5000), 0);
    });
  });

  group('daysUntil', () {
    test('counts whole days from a fixed base', () {
      final from = DateTime(2026, 12, 8);
      expect(daysUntil(DateTime(2026, 12, 26), from: from), 18);
      expect(daysUntil(DateTime(2026, 12, 8), from: from), 0);
      expect(daysUntil(DateTime(2026, 12, 1), from: from), -7);
    });
  });
}
