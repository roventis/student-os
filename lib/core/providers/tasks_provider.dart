import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../demo_data.dart';
import '../models/demo_models.dart';

/// Local productivity tasks (Phase 1: in-memory only, seeded from demo data).
/// Real persistence + sync land in Phase 7/11; nothing here touches the
/// server because there is no server yet.
class TasksNotifier extends Notifier<List<DemoTaskItem>> {
  @override
  List<DemoTaskItem> build() => DemoData.seedTasks();

  void add(
    String title, {
    AssignmentPriority priority = AssignmentPriority.medium,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    state = [
      ...state,
      DemoTaskItem(
        id: 't${DateTime.now().millisecondsSinceEpoch}',
        title: trimmed,
        done: false,
        priority: priority,
      ),
    ];
  }

  void toggle(String id) {
    state = [
      for (final task in state)
        if (task.id == id) task.copyWith(done: !task.done) else task,
    ];
  }

  void remove(String id) {
    state = state.where((task) => task.id != id).toList();
  }

  void clearCompleted() {
    state = state.where((task) => !task.done).toList();
  }
}

final tasksProvider = NotifierProvider<TasksNotifier, List<DemoTaskItem>>(
  TasksNotifier.new,
);

/// Manual offline simulation for Phase 1.
///
/// No connectivity package is bundled yet: the switch in Settings flips
/// this provider, which drives the offline banner and the error state on
/// the notifications screen. A real Connectivity check lands in Phase 11.
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOffline(bool value) => state = value;
}

final offlineProvider = NotifierProvider<OfflineNotifier, bool>(
  OfflineNotifier.new,
);
