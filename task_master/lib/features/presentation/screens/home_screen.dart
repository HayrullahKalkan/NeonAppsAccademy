import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_master/features/domain/entities/task.dart';
import 'package:task_master/features/presentation/cubit/task_cubit.dart';
import 'package:task_master/features/presentation/cubit/task_state.dart';
import 'package:task_master/features/presentation/screens/task_form_screen.dart';
import 'package:task_master/features/presentation/widgets/task_card.dart';
import 'package:task_master/features/presentation/widgets/task_empty_state.dart';
import 'package:task_master/features/presentation/widgets/task_filter_bar.dart';
import 'package:task_master/features/presentation/widgets/task_progress_card.dart';
import 'package:task_master/features/presentation/widgets/task_search_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openTaskForm(BuildContext context, {Task? task}) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => TaskFormScreen(task: task)));
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    await context.read<TaskCubit>().deleteTask(task.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskMaster'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.assignment_turned_in_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<TaskCubit, TaskState>(
          listenWhen: (previous, current) {
            return current.status == TaskStatus.failure &&
                (previous.status != current.status ||
                    previous.errorMessage != current.errorMessage);
          },
          listener: (context, state) {
            if (ModalRoute.of(context)?.isCurrent != true) {
              return;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Something went wrong.'),
              ),
            );
          },
          builder: (context, state) {
            if (state.status == TaskStatus.initial ||
                state.status == TaskStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == TaskStatus.failure && state.tasks.isEmpty) {
              return _TaskLoadError(
                message: state.errorMessage ?? 'Unable to load tasks.',
                onRetry: () {
                  context.read<TaskCubit>().loadTasks();
                },
              );
            }

            return _TaskContent(
              state: state,
              onSearch: context.read<TaskCubit>().searchTasks,
              onFilter: context.read<TaskCubit>().changeFilter,
              onToggle: (task) {
                context.read<TaskCubit>().toggleTask(task);
              },
              onEdit: (task) {
                _openTaskForm(context, task: task);
              },
              onDelete: (task) {
                _confirmDelete(context, task);
              },
            );
          },
        ),
      ),
      floatingActionButton: BlocSelector<TaskCubit, TaskState, bool>(
        selector: (state) => state.isBusy,
        builder: (context, isBusy) {
          return FloatingActionButton.extended(
            onPressed: isBusy ? null : () => _openTaskForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New task'),
          );
        },
      ),
    );
  }
}

class _TaskContent extends StatelessWidget {
  final TaskState state;
  final ValueChanged<String> onSearch;
  final ValueChanged<TaskFilter> onFilter;
  final ValueChanged<Task> onToggle;
  final ValueChanged<Task> onEdit;
  final ValueChanged<Task> onDelete;

  const _TaskContent({
    required this.state,
    required this.onSearch,
    required this.onFilter,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tasks = state.filteredTasks;
    final theme = Theme.of(context);

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Tasks',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Organize your day, achieve your goals.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                TaskProgressCard(
                  totalCount: state.totalCount,
                  completedCount: state.completedCount,
                  pendingCount: state.pendingCount,
                  progress: state.progress,
                ),
                const SizedBox(height: 20),
                TaskSearchBar(
                  searchQuery: state.searchQuery,
                  onChanged: onSearch,
                ),
                const SizedBox(height: 16),
                TaskFilterBar(
                  selectedFilter: state.filter,
                  onChanged: onFilter,
                ),
                const SizedBox(height: 20),
                Text(
                  '${tasks.length} tasks',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (state.status == TaskStatus.saving) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
        if (tasks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 90),
              child: TaskEmptyState(hasTasks: state.tasks.isNotEmpty),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final task = tasks[index];

                return TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  onToggle: state.isBusy ? null : () => onToggle(task),
                  onEdit: state.isBusy ? null : () => onEdit(task),
                  onDelete: state.isBusy ? null : () => onDelete(task),
                );
              }, childCount: tasks.length),
            ),
          ),
      ],
    );
  }
}

class _TaskLoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _TaskLoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
