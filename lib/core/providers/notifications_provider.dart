import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../demo_data.dart';
import '../services/prefs_service.dart';

/// Notification category preferences: one on/off switch per announcement
/// category (the tags in [DemoData.announcements]). Off categories are
/// hidden from the notifications list. Local-only, persisted per
/// category in SharedPreferences; there is no backend or push service
/// in Phase 1, so nothing is delivered — this only filters the local
/// demo list, and Settings says so.
class NotificationPrefsNotifier extends Notifier<Map<String, bool>> {
  static String _keyFor(String tag) =>
      'student_os.notif_${tag.toLowerCase()}';

  @override
  Map<String, bool> build() {
    return {
      for (final tag in DemoData.notificationTags)
        tag: PrefsService.getBool(_keyFor(tag)) ?? true,
    };
  }

  bool isEnabled(String tag) => state[tag] ?? true;

  Future<void> setEnabled(String tag, bool enabled) async {
    state = {...state, tag: enabled};
    await PrefsService.setBool(_keyFor(tag), enabled);
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, Map<String, bool>>(
      NotificationPrefsNotifier.new,
    );

/// Which announcements have been read (indices into
/// [DemoData.announcements]). In-memory only in Phase 1: opening an
/// announcement's detail marks it read, which clears its unread dot and
/// semibold title. Nothing persists — the demo list is re-seeded on
/// every launch, so read state does not survive a restart, and the UI
/// does not claim otherwise.
class ReadNotificationsNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => {};

  bool isRead(int index) => state.contains(index);

  void markRead(int index) {
    if (!state.contains(index)) state = {...state, index};
  }

  void markAllRead() {
    state = {
      for (var i = 0; i < DemoData.announcements.length; i++) i,
    };
  }
}

final readNotificationsProvider =
    NotifierProvider<ReadNotificationsNotifier, Set<int>>(
      ReadNotificationsNotifier.new,
    );
