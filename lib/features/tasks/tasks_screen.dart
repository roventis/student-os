import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/demo_models.dart';
import '../../core/providers/tasks_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/dialogs.dart';
import '../../shared/widgets/states.dart';

/// Personal task manager (Phase 7 scope, local-only in Phase 1).
/// Add with validation, toggle done, delete with confirmation. When every
/// task is done — or the list is empty — an empty state is shown.
///
/// Phase 1.5: every row shows a priority and a due date, and the list can
/// be filtered by status and priority from the filter sheet. Priorities
/// and due dates are demo metadata derived from the seeded tasks (see
/// [_priorityFor] / [_dueFor]); tasks added in the app are Medium priority
/// with no due date until the task model gains those fields in a later
/// phase. Filtering never hides the add / toggle / delete operations.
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
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _AddTaskDialog(),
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
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete task?',
      message: '"$title" will be removed from your list.',
      confirmLabel: 'Delete',
      isDestructive: true,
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
    await showFilterBottomSheet<void>(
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
    final theme = Theme.of(context);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        tooltip: 'Add task',
        child: const Icon(Icons.add),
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
            else if (_status == _StatusFilter.all &&
                _priority == _PriorityFilter.all &&
                allDone)
              Expanded(
                child: EmptyState(
                  icon: Icons.celebration_outlined,
                  title: 'All done!',
                  message:
                      'Every task is complete. Add a new one when '
                      'you are ready.',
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
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final task = filtered[index];
                    final priority = _priorityFor(task);
                    final due = _dueFor(task);
                    return Dismissible(
                      key: ValueKey(task.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(
                          right: AppTokens.space20,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusM,
                          ),
                        ),
                        child: Icon(
                          Icons.delete,
                          color: theme.colorScheme.onError,
                        ),
                      ),
                      confirmDismiss: (_) async {
                        await _confirmDelete(context, ref, task.id, task.title);
                        return false;
                      },
                      child: AppCard(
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
                              onChanged: (_) => ref
                                  .read(tasksProvider.notifier)
                                  .toggle(task.id),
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
                                      decoration: task.done
                                          ? TextDecoration.lineThrough
                                          : null,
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
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: AppTokens.space4),
                                      Expanded(
                                        child: Text(
                                          due == null
                                              ? 'No due date'
                                              : 'Due $due',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                      StatusBadge(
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
                              onPressed: () => _confirmDelete(
                                context,
                                ref,
                                task.id,
                                task.title,
                              ),
                            ),
                          ],
                        ),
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

/// Add-task dialog. Owns its [TextEditingController] and disposes it in its
/// own [State.dispose] — disposing it from the caller right after
/// `showDialog` returns breaks the field while the pop animation runs.
class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog();

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a task'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Task',
            hintText: 'e.g. Revise chapter 5',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Enter a task name';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
