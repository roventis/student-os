import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_role.dart';
import '../services/prefs_service.dart';

/// Dashboard personalization: which sections a dashboard shows, and in
/// what order. Local-only, persisted per role in SharedPreferences as a
/// small JSON object (`order` + `hidden`). There is no backend to sync
/// to; the UI labels it "On this device".
///
/// Only the Student and Faculty dashboards support personalization in
/// Phase 1.8 wave 3b — they are the two dashboards whose sections are
/// user-relevant content. The other five roles keep their fixed
/// brief-§6 order; [defaultsFor] returns null for them, and the
/// customise entry point is not shown there.
///
/// Unknown keys in stored JSON (e.g. a section removed by a later
/// redesign) are dropped; missing keys fall back to the default order,
/// so a stored layout can never hide a section that no longer exists
/// or crash on an unknown key.
class DashboardLayout {
  const DashboardLayout({required this.order, required this.hidden});

  final List<String> order;
  final Set<String> hidden;

  /// Sections in display order, with hidden ones removed.
  List<String> get visible => order.where((k) => !hidden.contains(k)).toList();

  DashboardLayout copyWith({List<String>? order, Set<String>? hidden}) {
    return DashboardLayout(
      order: order ?? this.order,
      hidden: hidden ?? this.hidden,
    );
  }

  Map<String, Object> toJson() => {'order': order, 'hidden': hidden.toList()};

  static DashboardLayout fromJson(
    Map<String, Object?> json,
    List<String> defaults,
  ) {
    final storedOrder = (json['order'] as List?)
        ?.whereType<String>()
        .where(defaults.contains)
        .toList();
    final storedHidden = (json['hidden'] as List?)
        ?.whereType<String>()
        .where(defaults.contains)
        .toSet();
    // Any default section missing from the stored order is appended in
    // default position, so new sections appear instead of vanishing.
    final order = <String>[
      ...?storedOrder,
      for (final key in defaults)
        if (!(storedOrder ?? const <String>[]).contains(key)) key,
    ];
    return DashboardLayout(order: order, hidden: storedHidden ?? <String>{});
  }
}

/// Default section order per supported role, with the display label the
/// customise sheet shows for each section.
class DashboardSections {
  const DashboardSections._();

  static const Map<String, String> student = {
    'upNext': 'Up next',
    'academicSummary': 'Academic summary',
    'todaysClasses': "Today's classes",
    'assignments': 'Upcoming assignments',
    'studyPlanner': 'Study planner',
    'attendance': 'Attendance summary',
    'assessments': 'Upcoming assessments',
    'productivity': 'Productivity',
    'aiAssistant': 'AI Study Assistant',
    'announcements': 'Announcements',
    'quickActions': 'Quick actions',
  };

  static const Map<String, String> faculty = {
    'profile': 'Profile',
    'upNext': 'Up next · Mark attendance',
    'metrics': 'Pending work',
    'schedule': "Today's teaching schedule",
    'subjects': 'Assigned subjects',
    'attendance': 'Attendance summary',
    'reviews': 'Pending assignment reviews',
    'exams': 'Upcoming examinations',
    'performance': 'Class performance',
    'students': 'Students in Section A',
  };

  static Map<String, String>? defaultsFor(UserRole role) {
    switch (role) {
      case UserRole.student:
        return student;
      case UserRole.faculty:
        return faculty;
      case UserRole.superAdmin:
      case UserRole.institutionAdmin:
      case UserRole.principal:
      case UserRole.hod:
      case UserRole.parent:
        return null;
    }
  }
}

class DashboardLayoutNotifier
    extends FamilyNotifier<DashboardLayout, UserRole> {
  UserRole get role => arg;

  String get _key => 'student_os.dashboard_layout.${role.name}';

  @override
  DashboardLayout build(UserRole role) {
    final defaults = DashboardSections.defaultsFor(role);
    if (defaults == null) {
      return const DashboardLayout(order: [], hidden: {});
    }
    final stored = PrefsService.getString(_key);
    if (stored == null) {
      return DashboardLayout(order: defaults.keys.toList(), hidden: {});
    }
    try {
      final decoded = jsonDecode(stored) as Map<String, Object?>;
      return DashboardLayout.fromJson(decoded, defaults.keys.toList());
    } on FormatException {
      return DashboardLayout(order: defaults.keys.toList(), hidden: {});
    }
  }

  Future<void> _save() async {
    await PrefsService.setString(_key, jsonEncode(state.toJson()));
  }

  /// Replaces the whole layout at once (used by the customise sheet's
  /// Apply, which stages order + hidden set together).
  Future<void> apply(DashboardLayout layout) async {
    state = layout;
    await _save();
  }

  Future<void> setVisible(String key, bool visible) async {
    final hidden = {...state.hidden};
    if (visible) {
      hidden.remove(key);
    } else {
      hidden.add(key);
    }
    state = state.copyWith(hidden: hidden);
    await _save();
  }

  Future<void> move(String key, int delta) async {
    final order = [...state.order];
    final index = order.indexOf(key);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= order.length) return;
    order.removeAt(index);
    order.insert(target, key);
    state = state.copyWith(order: order);
    await _save();
  }

  Future<void> reset() async {
    final defaults = DashboardSections.defaultsFor(role);
    if (defaults == null) return;
    state = DashboardLayout(order: defaults.keys.toList(), hidden: {});
    await _save();
  }
}

final dashboardLayoutProvider =
    NotifierProvider.family<DashboardLayoutNotifier, DashboardLayout, UserRole>(
      DashboardLayoutNotifier.new,
    );
