import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/prefs_service.dart';

/// Recent searches: the last 8 distinct queries, most recent first.
/// Local-only, persisted in SharedPreferences. Saving a query never
/// sends it anywhere — search runs entirely over local demo content.
class SearchHistoryNotifier extends Notifier<List<String>> {
  static const _key = 'student_os.recent_searches';
  static const maxEntries = 8;

  @override
  List<String> build() => PrefsService.getStringList(_key) ?? const [];

  Future<void> add(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final next = [
      trimmed,
      for (final entry in state)
        if (entry.toLowerCase() != trimmed.toLowerCase()) entry,
    ].take(maxEntries).toList();
    state = next;
    await PrefsService.setStringList(_key, next);
  }

  Future<void> clear() async {
    state = const [];
    await PrefsService.remove(_key);
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(
      SearchHistoryNotifier.new,
    );
