/// ALL Phase 1 demo data lives in this one file.
///
/// Nothing here is a real record. Every dashboard that renders these values
/// shows a visible "DEMO DATA" chip (see [DemoBanner]). Real institutional
/// data arrives with the Phase 2/3 backend; this file is deleted or replaced
/// then, never merged with real data.
library;

import 'models/demo_models.dart';

class DemoData {
  DemoData._();

  static const String studentName = 'Aarav Sharma';
  static const String institutionName = 'Roventis Institute of Technology';
  static const String academicYear = '2026–27 · Semester 4';

  // --- Student dashboard -------------------------------------------------
  static const int attendanceAttended = 86;
  static const int attendanceTotal = 96;
  static const int studyStreakDays = 12;
  static const int examCountdownDays = 18;
  static const String examName = 'Semester 4 Mid-Terms';

  static const List<DemoClass> todaysClasses = [
    DemoClass(
      subject: 'Data Structures',
      faculty: 'Dr. Meera Nair',
      room: 'LH-204',
      start: '09:00',
      end: '10:00',
      day: 'Today',
    ),
    DemoClass(
      subject: 'Database Systems',
      faculty: 'Prof. Arjun Rao',
      room: 'Lab 3',
      start: '10:15',
      end: '11:15',
      day: 'Today',
    ),
    DemoClass(
      subject: 'Operating Systems',
      faculty: 'Dr. Kavya Menon',
      room: 'LH-101',
      start: '11:30',
      end: '12:30',
      day: 'Today',
    ),
  ];

  static const List<DemoAssignment> upcomingAssignments = [
    DemoAssignment(
      title: 'Binary Trees worksheet',
      subject: 'Data Structures',
      due: 'Tomorrow',
      status: 'Pending',
    ),
    DemoAssignment(
      title: 'ER diagram — library system',
      subject: 'Database Systems',
      due: 'Fri, 12 Dec',
      status: 'Pending',
    ),
  ];

  static const List<DemoAnnouncement> announcements = [
    DemoAnnouncement(
      title: 'Mid-term timetable published',
      body:
          'Semester 4 mid-term examinations begin 26 Dec. Check the '
          'Schedule tab for your hall allocation.',
      date: '08 Dec 2026',
      tag: 'Exams',
    ),
    DemoAnnouncement(
      title: 'Library hours extended',
      body: 'The central library now stays open till 9 PM during exam weeks.',
      date: '06 Dec 2026',
      tag: 'Campus',
    ),
    DemoAnnouncement(
      title: 'Fee installment 2 due 15 Dec',
      body:
          'Second installment of semester fees is due 15 Dec. Pay via the '
          'fees section once Phase 6 ships.',
      date: '05 Dec 2026',
      tag: 'Fees',
    ),
  ];

  // --- Weekly timetable ---------------------------------------------------
  static const List<DemoClass> weeklyTimetable = [
    DemoClass(
      subject: 'Data Structures',
      faculty: 'Dr. Meera Nair',
      room: 'LH-204',
      start: '09:00',
      end: '10:00',
      day: 'Mon',
    ),
    DemoClass(
      subject: 'Database Systems',
      faculty: 'Prof. Arjun Rao',
      room: 'Lab 3',
      start: '10:15',
      end: '11:15',
      day: 'Mon',
    ),
    DemoClass(
      subject: 'Operating Systems',
      faculty: 'Dr. Kavya Menon',
      room: 'LH-101',
      start: '11:30',
      end: '12:30',
      day: 'Mon',
    ),
    DemoClass(
      subject: 'Mathematics IV',
      faculty: 'Dr. Suresh Iyer',
      room: 'LH-204',
      start: '09:00',
      end: '10:00',
      day: 'Tue',
    ),
    DemoClass(
      subject: 'Data Structures Lab',
      faculty: 'Dr. Meera Nair',
      room: 'Lab 1',
      start: '10:15',
      end: '12:30',
      day: 'Tue',
    ),
    DemoClass(
      subject: 'Computer Networks',
      faculty: 'Prof. Anita Desai',
      room: 'LH-102',
      start: '09:00',
      end: '10:00',
      day: 'Wed',
    ),
    DemoClass(
      subject: 'Database Systems',
      faculty: 'Prof. Arjun Rao',
      room: 'Lab 3',
      start: '10:15',
      end: '11:15',
      day: 'Wed',
    ),
    DemoClass(
      subject: 'Operating Systems',
      faculty: 'Dr. Kavya Menon',
      room: 'LH-101',
      start: '11:30',
      end: '12:30',
      day: 'Wed',
    ),
    DemoClass(
      subject: 'Data Structures',
      faculty: 'Dr. Meera Nair',
      room: 'LH-204',
      start: '09:00',
      end: '10:00',
      day: 'Thu',
    ),
    DemoClass(
      subject: 'Mathematics IV',
      faculty: 'Dr. Suresh Iyer',
      room: 'LH-204',
      start: '10:15',
      end: '11:15',
      day: 'Thu',
    ),
    DemoClass(
      subject: 'Computer Networks Lab',
      faculty: 'Prof. Anita Desai',
      room: 'Lab 2',
      start: '11:30',
      end: '12:30',
      day: 'Thu',
    ),
    DemoClass(
      subject: 'Database Systems',
      faculty: 'Prof. Arjun Rao',
      room: 'Lab 3',
      start: '09:00',
      end: '10:00',
      day: 'Fri',
    ),
    DemoClass(
      subject: 'Operating Systems Lab',
      faculty: 'Dr. Kavya Menon',
      room: 'Lab 1',
      start: '10:15',
      end: '12:30',
      day: 'Fri',
    ),
  ];

  static const List<String> weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  // --- Faculty ------------------------------------------------------------
  static const String facultyName = 'Dr. Meera Nair';
  static const int pendingEvaluations = 24;
  static const int assignmentsToReview = 8;
  static const double classAverage = 78.4;

  static const List<DemoStudent> classStudents = [
    DemoStudent(
      name: 'Aarav Sharma',
      admissionNo: 'RIT-2024-011',
      course: 'B.Tech CSE',
      section: 'A',
    ),
    DemoStudent(
      name: 'Diya Patel',
      admissionNo: 'RIT-2024-023',
      course: 'B.Tech CSE',
      section: 'A',
    ),
    DemoStudent(
      name: 'Rohan Gupta',
      admissionNo: 'RIT-2024-037',
      course: 'B.Tech CSE',
      section: 'A',
    ),
    DemoStudent(
      name: 'Ananya Iyer',
      admissionNo: 'RIT-2024-042',
      course: 'B.Tech CSE',
      section: 'A',
    ),
    DemoStudent(
      name: 'Kabir Singh',
      admissionNo: 'RIT-2024-058',
      course: 'B.Tech CSE',
      section: 'A',
    ),
    DemoStudent(
      name: 'Sneha Kulkarni',
      admissionNo: 'RIT-2024-061',
      course: 'B.Tech CSE',
      section: 'A',
    ),
  ];

  // --- Institution admin ----------------------------------------------------
  static const int totalStudents = 2840;
  static const int totalFaculty = 142;
  static const double institutionAttendance = 91.2;
  static const double feeCollectedPercent = 68.0;
  static const double feeCollectedAmount = 48600000;
  static const double feeTargetAmount = 71500000;

  static const List<String> academicAlerts = [
    '3 sections below 75% attendance this week',
    '2 faculty leave requests awaiting approval',
    'Mid-term hall allocation pending for 6 rooms',
  ];

  // --- Parent ---------------------------------------------------------------
  static const double parentFeeBalance = 18500;
  static const List<DemoMark> linkedStudentMarks = [
    DemoMark(subject: 'Data Structures', score: 42, total: 50),
    DemoMark(subject: 'Database Systems', score: 38, total: 50),
    DemoMark(subject: 'Operating Systems', score: 45, total: 50),
    DemoMark(subject: 'Mathematics IV', score: 41, total: 50),
  ];

  /// Announcement categories, in first-appearance order. The
  /// notifications screen groups by these tags, and Settings offers one
  /// on/off preference per tag.
  static List<String> get notificationTags {
    final tags = <String>[];
    for (final a in announcements) {
      if (!tags.contains(a.tag)) tags.add(a.tag);
    }
    return tags;
  }

  // --- Tasks (seed) ---------------------------------------------------------
  static List<DemoTaskItem> seedTasks() => const [
    DemoTaskItem(
      id: 't1',
      title: 'Revise binary trees',
      done: false,
      priority: AssignmentPriority.high,
    ),
    DemoTaskItem(
      id: 't2',
      title: 'Finish DBMS ER diagram',
      done: false,
      priority: AssignmentPriority.medium,
    ),
    DemoTaskItem(
      id: 't3',
      title: 'Read OS chapter 4',
      done: true,
      priority: AssignmentPriority.low,
    ),
  ];
}
