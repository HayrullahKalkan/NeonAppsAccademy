import 'package:flutter/material.dart';

import 'package:task_master/features/tasks/domain/entities/task.dart';

enum _TaskAction { edit, delete }

class TaskCard extends StatelessWidget {
  final Task task;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: task.isCompleted,
              shape: const CircleBorder(),
              semanticLabel:
                  'Mark ${task.title} as ${task.isCompleted ? 'pending' : 'completed'}',
              onChanged: onToggle == null
                  ? null
                  : (value) => onToggle?.call(value!),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                  if (task.dueDate != null) ...[
                    const SizedBox(height: 8),
                    _TaskDueDate(date: task.dueDate!),
                  ],
                ],
              ),
            ),
            PopupMenuButton<_TaskAction>(
              enabled: onEdit != null && onDelete != null,
              tooltip: 'Task options',
              onSelected: (action) {
                switch (action) {
                  case _TaskAction.edit:
                    onEdit?.call();
                    break;
                  case _TaskAction.delete:
                    onDelete?.call();
                    break;
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _TaskAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                  ),
                ),
                PopupMenuItem(
                  value: _TaskAction.delete,
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskDueDate extends StatelessWidget {
  final DateTime date;

  const _TaskDueDate({required this.date});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    final formattedDate = MaterialLocalizations.of(context)
        .formatMediumDate(date);

    return Row(
      children: [
        Icon(Icons.calendar_today_outlined, color: color, size: 14),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            formattedDate,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
