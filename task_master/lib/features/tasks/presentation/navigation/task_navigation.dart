import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';
import '../screens/task_form_screen.dart';

void openTaskForm(BuildContext context, {Task? task}) {
  final cubit = context.read<TaskCubit>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: TaskFormScreen(task: task),
      ),
    ),
  );
}

Future<void> confirmTaskDeletion(BuildContext context, Task task) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: const Text('Delete task?'),
      content: Text('Are you sure you want to delete "${task.title}"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;
  final cubit = context.read<TaskCubit>();
  final success = await cubit.deleteTask(task.id);
  if (!success && context.mounted) {
    _showTaskError(context, cubit, 'Unable to delete task.');
  }
}

Future<void> toggleTask(
  BuildContext context,
  Task task,
  bool isCompleted,
) async {
  final cubit = context.read<TaskCubit>();
  final success = await cubit.toggleTask(task.id, isCompleted);
  if (!success && context.mounted) {
    _showTaskError(context, cubit, 'Unable to change task status.');
  }
}

void _showTaskError(BuildContext context, TaskCubit cubit, String fallback) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(cubit.state.actionError ?? fallback)));
}
