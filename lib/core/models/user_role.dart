/// User roles for Student OS.
///
/// Phase 1 note: roles select which dashboard shell is shown and are
/// documented with their permission notes here. They are NOT enforced in
/// Phase 1 — backend RBAC enforcement lands in Phase 2 (see SECURITY.md).
enum UserRole {
  superAdmin,
  institutionAdmin,
  principal,
  hod,
  faculty,
  student,
  parent,
}

extension UserRoleInfo on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.institutionAdmin:
        return 'Institution Admin';
      case UserRole.principal:
        return 'Principal';
      case UserRole.hod:
        return 'Head of Department';
      case UserRole.faculty:
        return 'Faculty';
      case UserRole.student:
        return 'Student';
      case UserRole.parent:
        return 'Parent';
    }
  }

  String get shortName {
    switch (this) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.institutionAdmin:
        return 'Admin';
      case UserRole.principal:
        return 'Principal';
      case UserRole.hod:
        return 'HOD';
      case UserRole.faculty:
        return 'Faculty';
      case UserRole.student:
        return 'Student';
      case UserRole.parent:
        return 'Parent';
    }
  }

  /// Short, honest description of what this role may do in the product.
  /// Backend enforcement of these permissions is a Phase 2 deliverable.
  String get description {
    switch (this) {
      case UserRole.superAdmin:
        return 'Manages the platform, institutions and platform-wide settings.';
      case UserRole.institutionAdmin:
        return 'Manages one institution: people, structure, fees and announcements.';
      case UserRole.principal:
        return 'Institution-wide academic oversight, reports and approvals.';
      case UserRole.hod:
        return 'Manages a department: faculty, subjects and class performance.';
      case UserRole.faculty:
        return 'Teaches classes, marks attendance, sets assignments and enters marks.';
      case UserRole.student:
        return 'Views classes, attendance, results and manages personal study.';
      case UserRole.parent:
        return 'Views a linked student\'s attendance, marks and fee status.';
    }
  }

  /// Permissions this role will hold once Phase 2 backend RBAC is live.
  /// Listed here for documentation; not enforced by the Phase 1 client.
  List<String> get plannedPermissions {
    switch (this) {
      case UserRole.superAdmin:
        return const ['platform.manage', 'institutions.manage', 'users.manage'];
      case UserRole.institutionAdmin:
        return const [
          'institution.manage',
          'students.manage',
          'faculty.manage',
          'fees.manage',
          'announcements.publish',
        ];
      case UserRole.principal:
        return const [
          'institution.view',
          'reports.view',
          'approvals.decide',
          'announcements.publish',
        ];
      case UserRole.hod:
        return const [
          'department.manage',
          'subjects.manage',
          'faculty.view',
          'reports.department.view',
        ];
      case UserRole.faculty:
        return const [
          'attendance.mark',
          'marks.enter',
          'assignments.create',
          'classes.view',
        ];
      case UserRole.student:
        return const [
          'own.records.view',
          'productivity.manage',
          'ai.assistant.use',
        ];
      case UserRole.parent:
        return const ['linked.student.view', 'fees.view'];
    }
  }
}
