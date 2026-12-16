import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../blocs/tasks/task_bloc.dart';
import '../../data/models/task.dart';
import 'priority_chip.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task});

  final Task task;

  static final _dateFormat = DateFormat('EEE, d MMM y  h:mm a');

  Future<void> _confirmDelete(BuildContext context) async {
    final bloc = context.read<TaskBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be permanently deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) bloc.add(TaskDeleted(task.id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdue = task.isOverdue;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/tasks/${task.id}/edit', extra: task),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.completed,
                onChanged: (value) => context
                    .read<TaskBloc>()
                    .add(TaskCompletionChanged(task.id, value ?? false)),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: task.completed ? TextDecoration.lineThrough : null,
                          color: task.completed ? muted : null,
                        ),
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PriorityChip(priority: task.priority),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(
                              overdue ? Icons.warning_amber_rounded : Icons.schedule,
                              size: 16,
                              color: overdue ? theme.colorScheme.error : muted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              overdue
                                  ? 'Overdue · ${_dateFormat.format(task.dueDate)}'
                                  : _dateFormat.format(task.dueDate),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: overdue ? theme.colorScheme.error : muted,
                              ),
                            ),
                          ]),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Task options',
                onSelected: (value) {
                  if (value == 'edit') {
                    context.push('/tasks/${task.id}/edit', extra: task);
                  } else {
                    _confirmDelete(context);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
