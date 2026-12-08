import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_role.dart';
import '../services/prefs_service.dart';
import 'router_refresh.dart';

/// Currently selected role, or null before the user picks one on the
/// role-picker screen. Phase 1 stores the choice locally only.
class RoleNotifier extends Notifier<UserRole?> {
  static const _key = 'student_os.role';

  @override
  UserRole? build() {
    final stored = PrefsService.getString(_key);
    if (stored == null) return null;
    return UserRole.values.firstWhere(
      (r) => r.name == stored,
      orElse: () => UserRole.student,
    );
  }

  Future<void> select(UserRole role) async {
    state = role;
    await PrefsService.setString(_key, role.name);
    refreshRouter(ref);
  }

  Future<void> clear() async {
    state = null;
    await PrefsService.remove(_key);
    refreshRouter(ref);
  }
}

final roleProvider = NotifierProvider<RoleNotifier, UserRole?>(
  RoleNotifier.new,
);
