import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/tasks_provider.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/states.dart';

/// Personal task manager (Phase 7 scope, local-only in Phase 1).
/// Add with validation, toggle done, delete with confirmation. When every
/// task is done — or the list is empty — an empty state is shown.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add a task'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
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
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (added == true) {
      ref.read(tasksProvider.notifier).add(controller.text);
    }
    controller.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String title,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"$title" will be removed from your list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(tasksProvider.notifier).remove(id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final theme = Theme.of(context);
    final allDone = tasks.isNotEmpty && tasks.every((t) => t.done);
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
            else if (allDone)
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
            else
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Dismissible(
                      key: ValueKey(task.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusM,
                          ),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (_) async {
                        await _confirmDelete(context, ref, task.id, task.title);
                        return false;
                      },
                      child: Card(
                        margin: const EdgeInsets.only(
                          bottom: AppTokens.space12,
                        ),
                        child: CheckboxListTile(
                          value: task.done,
                          onChanged: (_) =>
                              ref.read(tasksProvider.notifier).toggle(task.id),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.done
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.done
                                  ? theme.colorScheme.onSurfaceVariant
                                  : null,
                            ),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          secondary: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Delete task',
                            onPressed: () => _confirmDelete(
                              context,
                              ref,
                              task.id,
                              task.title,
                            ),
                          ),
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
