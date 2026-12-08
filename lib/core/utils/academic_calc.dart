/// Pure academic calculations used by dashboards and covered by unit tests.
///
/// These operate on numbers only. They never invent records: callers pass
/// real (or, in Phase 1, clearly-labelled demo) counts in.
double attendancePercentage({required int attended, required int total}) {
  if (total <= 0) return 0;
  final clamped = attended.clamp(0, total);
  return clamped / total * 100;
}

/// Letter grade for a percentage under the *configurable* default scale
/// documented in DATABASE_DESIGN.md. Institutions will override this scale
/// in Phase 5; the scale itself is never hardcoded into stored records.
String letterGrade(double percentage) {
  if (percentage >= 90) return 'A+';
  if (percentage >= 80) return 'A';
  if (percentage >= 70) return 'B+';
  if (percentage >= 60) return 'B';
  if (percentage >= 50) return 'C';
  if (percentage >= 40) return 'D';
  return 'F';
}

/// Fee balance: total fee minus amount paid. Never negative in display;
/// overpayment is reported as zero balance with the surplus ignored here
/// (Phase 6 records it as advance/credit).
double feeBalance({required double totalFee, required double paid}) {
  final balance = totalFee - paid;
  return balance < 0 ? 0 : balance;
}

/// Whole days from [from] until [target]. Negative when the date passed.
int daysUntil(DateTime target, {DateTime? from}) {
  final base = from ?? DateTime.now();
  final startOfToday = DateTime(base.year, base.month, base.day);
  final startOfTarget = DateTime(target.year, target.month, target.day);
  return startOfTarget.difference(startOfToday).inDays;
}
