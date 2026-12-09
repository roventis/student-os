/// Demo data models for Student OS Phase 1.
///
/// Every value shown from these models is labelled DEMO DATA in the UI.
/// No model here represents a real student, mark, fee or attendance record.
library;

/// Task/assignment priority: low, medium or high.
enum AssignmentPriority { low, medium, high }

class DemoClass {
  const DemoClass({
    required this.subject,
    required this.faculty,
    required this.room,
    required this.start,
    required this.end,
    required this.day,
  });

  final String subject;
  final String faculty;
  final String room;
  final String start;
  final String end;
  final String day;
}

class DemoAssignment {
  const DemoAssignment({
    required this.title,
    required this.subject,
    required this.due,
    required this.status,
  });

  final String title;
  final String subject;
  final String due;
  final String status; // 'Pending' | 'Submitted' | 'Overdue'
}

class DemoAnnouncement {
  const DemoAnnouncement({
    required this.title,
    required this.body,
    required this.date,
    required this.tag,
  });

  final String title;
  final String body;
  final String date;
  final String tag;
}

class DemoMark {
  const DemoMark({
    required this.subject,
    required this.score,
    required this.total,
  });

  final String subject;
  final int score;
  final int total;
}

class DemoStudent {
  const DemoStudent({
    required this.name,
    required this.admissionNo,
    required this.course,
    required this.section,
  });

  final String name;
  final String admissionNo;
  final String course;
  final String section;
}

class DemoTaskItem {
  const DemoTaskItem({
    required this.id,
    required this.title,
    required this.done,
    this.priority = AssignmentPriority.medium,
  });

  final String id;
  final String title;
  final bool done;

  /// Demo priority. Seeded tasks carry theirs; tasks added in the app
  /// take the priority chosen in the add dialog (Medium by default).
  final AssignmentPriority priority;

  DemoTaskItem copyWith({
    String? id,
    String? title,
    bool? done,
    AssignmentPriority? priority,
  }) {
    return DemoTaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
      priority: priority ?? this.priority,
    );
  }
}
