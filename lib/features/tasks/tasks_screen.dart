import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/demo_models.dart';
import '../../core/providers/tasks_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import '../../shared/widgets/states.dart';

/// Personal task manager (Phase 7 scope, local-only in Phase 1).
/// Add with validation, toggle done, delete with confirmation.
///
/// Phase 1.6: rows are surface surface panels with priority and due-date
/// indicators; the filter sheet and the delete/add dialogs are surface
/// overlays. Priorities and due dates are demo metadata derived from
/// the seeded tasks (see [_priorityFor] / [_dueFor]); tasks added in
/// the app are Medium priority with no due date until the task model
/// gains those fields in a later phase. Filtering never hides the add /
/// toggle / delete operations.
///
/// Phase 1.6 FIX: when every task is done, the "All done!" celebration
/// is a header above the list — the completed tasks stay visible and
/// manageable (toggle back, delete) instead of being hidden behind an
/// empty state.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

enum _StatusFilter { all, pending, done }

extension on _StatusFilter {
  String get label => switch (this) {
    _StatusFilter.all => 'All',
    _StatusFilter.pending => 'Pending',
    _StatusFilter.done => 'Done',
  };
}

enum _PriorityFilter { all, high, medium, low }

extension on _PriorityFilter {
  String get label => switch (this) {
    _PriorityFilter.all => 'All priorities',
    _PriorityFilter.high => 'High',
    _PriorityFilter.medium => 'Medium',
    _PriorityFilter.low => 'Low',
  };
}

/// Demo priority for the seeded tasks, keyed by seed id. Anything else
/// (user-added tasks) is Medium.
AssignmentPriority _priorityFor(DemoTaskItem task) {
  return switch (task.id) {
    't1' => AssignmentPriority.high,
    't2' => AssignmentPriority.medium,
    't3' => AssignmentPriority.low,
    _ => AssignmentPriority.medium,
  };
}

/// Demo due date for the seeded tasks, keyed by seed id. User-added tasks
/// have no due date yet.
String? _dueFor(DemoTaskItem task) {
  return switch (task.id) {
    't1' => 'Tomorrow',
    't2' => 'Fri, 12 Dec',
    't3' => 'Today',
    _ => null,
  };
}

BadgeTone _toneFor(AssignmentPriority priority) {
  return switch (priority) {
    AssignmentPriority.high => BadgeTone.error,
    AssignmentPriority.medium => BadgeTone.warning,
    AssignmentPriority.low => BadgeTone.neutral,
  };
}

IconData _iconFor(AssignmentPriority priority) {
  return switch (priority) {
    AssignmentPriority.high => Icons.arrow_upward,
    AssignmentPriority.medium => Icons.remove,
    AssignmentPriority.low => Icons.arrow_downward,
  };
}

String _priorityLabel(AssignmentPriority priority) {
  return switch (priority) {
    AssignmentPriority.high => 'High',
    AssignmentPriority.medium => 'Medium',
    AssignmentPriority.low => 'Low',
  };
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  _StatusFilter _status = _StatusFilter.all;
  _PriorityFilter _priority = _PriorityFilter.all;

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final title = await SurfaceDialog.show<String>(
      context,
      title: const Text('Add a task'),
      content: const _AddTaskForm(),
      semanticLabel: 'Add a task',
    );
    if (title != null) {
      ref.read(tasksProvider.notifier).add(title);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String title,
  ) async {
    final confirmed = await SurfaceDialog.show<bool>(
      context,
      title: const Text('Delete task?'),
      content: Text('"$title" will be removed from your list.'),
      semanticLabel: 'Delete task?',
      actions: [
        TextButton(
          // The dialog lives on the root navigator (showDialog's
          // useRootNavigator default); the screen sits under go_router's
          // branch navigator, so a plain Navigator.of(context).pop()
          // would pop the page, not the dialog.
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
          child: const Text('Delete'),
        ),
      ],
    );
    if (confirmed == true) {
      ref.read(tasksProvider.notifier).remove(id);
    }
  }

  Future<void> _openFilters(BuildContext context) async {
    final pending = ValueNotifier<(_StatusFilter, _PriorityFilter)>((
      _status,
      _priority,
    ));
    await showSurfaceBottomSheet<void>(
      context,
      title: 'Filter tasks',
      onApply: () {
        final (status, priority) = pending.value;
        setState(() {
          _status = status;
          _priority = priority;
        });
        Navigator.of(context).pop();
      },
      onReset: () {
        pending.value = (_StatusFilter.all, _PriorityFilter.all);
      },
      children: [
        ValueListenableBuilder<(_StatusFilter, _PriorityFilter)>(
          valueListenable: pending,
          builder: (context, value, _) {
            final (status, priority) = value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status', style: AppTypography.cardTitle),
                RadioGroup<_StatusFilter>(
                  groupValue: status,
                  onChanged: (next) {
                    if (next != null) pending.value = (next, priority);
                  },
                  child: Column(
                    children: _StatusFilter.values
                        .map(
                          (option) => RadioListTile<_StatusFilter>(
                            value: option,
                            title: Text(option.label),
                            contentPadding: EdgeInsets.zero,
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text('Priority', style: AppTypography.cardTitle),
                RadioGroup<_PriorityFilter>(
                  groupValue: priority,
                  onChanged: (next) {
                    if (next != null) pending.value = (status, next);
                  },
                  child: Column(
                    children: _PriorityFilter.values
                        .map(
                          (option) => RadioListTile<_PriorityFilter>(
                            value: option,
                            title: Text(option.label),
                            contentPadding: EdgeInsets.zero,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
    pending.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final allDone = tasks.isNotEmpty && tasks.every((t) => t.done);
    final pendingCount = tasks.where((t) => !t.done).length;
    final doneCount = tasks.length - pendingCount;
    final filtersActive =
        _status != _StatusFilter.all || _priority != _PriorityFilter.all;
    final filtered = tasks.where((task) {
      final matchesStatus = switch (_status) {
        _StatusFilter.all => true,
        _StatusFilter.pending => !task.done,
        _StatusFilter.done => task.done,
      };
      final matchesPriority = switch (_priority) {
        _PriorityFilter.all => true,
        _PriorityFilter.high => _priorityFor(task) == AssignmentPriority.high,
        _PriorityFilter.medium =>
          _priorityFor(task) == AssignmentPriority.medium,
        _PriorityFilter.low => _priorityFor(task) == AssignmentPriority.low,
      };
      return matchesStatus && matchesPriority;
    }).toList();
    // Inside the app shell: transparent so the shell's surface background
    // shows through the surface panels.
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const SurfaceAppBar(title: Text('Tasks')),
      floatingActionButton: SurfaceFloatingActionButton(
        icon: Icons.add,
        tooltip: 'Add task',
        onPressed: () => _showAddDialog(context, ref),
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DemoBanner(),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      tasks.isEmpty
                          ? 'No tasks'
                          : '$pendingCount pending · $doneCount done',
                      style: AppTypography.sectionTitle,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openFilters(context),
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(filtersActive ? 'Filter • active' : 'Filter'),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            if (tasks.isEmpty)
              Expanded(
                child: EmptyState(
                  icon: Icons.check_circle_outline,
                  title: 'No tasks yet',
                  message:
                      'Add your first task to start organising '
                      'your study.',
                  actionLabel: 'Add a task',
                  onAction: () => _showAddDialog(context, ref),
                ),
              )
            else if (filtered.isEmpty)
              Expanded(
                child: EmptyState(
                  icon: Icons.search_off_outlined,
                  title: 'No matching tasks',
                  message: 'No tasks match the current filters.',
                  actionLabel: 'Clear filters',
                  onAction: () => setState(() {
                    _status = _StatusFilter.all;
                    _priority = _PriorityFilter.all;
                  }),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length + (allDone ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Phase 1.6 fix: "All done!" is a celebration header
                    // above the list, not a replacement for it — the
                    // completed tasks stay toggleable and deletable.
                    if (allDone && index == 0) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: AppTokens.space12),
                        child: _AllDoneBanner(),
                      );
                    }
                    final task = filtered[index - (allDone ? 1 : 0)];
                    final priority = _priorityFor(task);
                    final due = _dueFor(task);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppTokens.space12),
                      child: _TaskRow(
                        task: task,
                        priority: priority,
                        due: due,
                        onToggle: () =>
                            ref.read(tasksProvider.notifier).toggle(task.id),
                        onDelete: () =>
                            _confirmDelete(context, ref, task.id, task.title),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Celebration header shown above the list when every task is done.
/// The list itself stays visible below it, so completed tasks remain
/// manageable.
class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfaceCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.celebration_outlined,
              color: theme.colorScheme.primary,
              semanticLabel: 'All done',
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('All done!', style: AppTypography.cardTitle),
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Every task is complete. Add a new one when you are '
                  'ready.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One task row: checkbox, title, due date + priority badge, delete.
/// The whole row is a surface surface panel; swipe-to-delete (end to
/// start) still works and asks for confirmation first.
class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.priority,
    required this.due,
    required this.onToggle,
    required this.onDelete,
  });

  final DemoTaskItem task;
  final AssignmentPriority priority;
  final String? due;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppTokens.space20),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
        ),
        child: Icon(Icons.delete, color: theme.colorScheme.onError),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      child: SurfacePanel(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space8,
          vertical: AppTokens.space8,
        ),
        semanticLabel:
            '${task.title}, ${due ?? 'no due date'}, '
            '${_priorityLabel(priority)} priority, '
            '${task.done ? 'done' : 'pending'}',
        child: Row(
          children: [
            Checkbox(
              value: task.done,
              onChanged: (_) => onToggle(),
              semanticLabel: task.done
                  ? 'Mark ${task.title} as not done'
                  : 'Mark ${task.title} as done',
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: AppTypography.cardTitle.copyWith(
                      decoration: task.done ? TextDecoration.lineThrough : null,
                      color: task.done
                          ? theme.colorScheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Row(
                    children: [
                      Icon(
                        Icons.event_outlined,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppTokens.space4),
                      Expanded(
                        child: Text(
                          due == null ? 'No due date' : 'Due $due',
                          style: AppTypography.bodySmall.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      SurfaceStatusBadge(
                        tone: _toneFor(priority),
                        label: _priorityLabel(priority),
                        icon: _iconFor(priority),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete task',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

/// Add-task form shown inside the surface dialog. Owns its
/// [TextEditingController] and disposes it in its own [State.dispose] —
/// disposing it from the caller right after `showDialog` returns breaks
/// the field while the pop animation runs.
///
/// Validation is local: an empty name shows "Enter a task name" under
/// the field and keeps the dialog open; a valid name pops the trimmed
/// title back to the caller.
class _AddTaskForm extends StatefulWidget {
  const _AddTaskForm();

  @override
  State<_AddTaskForm> createState() => _AddTaskFormState();
}

class _AddTaskFormState extends State<_AddTaskForm> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Enter a task name');
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceInputField(
          controller: _controller,
          label: 'Task',
          hint: 'e.g. Revise chapter 5',
          errorText: _error,
          textInputAction: TextInputAction.done,
          autofocus: true,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: AppTokens.space16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: AppTokens.space8),
            FilledButton(onPressed: _submit, child: const Text('Add')),
          ],
        ),
      ],
    );
  }
}
