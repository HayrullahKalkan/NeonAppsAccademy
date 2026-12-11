import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../navigation/task_navigation.dart';
import 'task_card.dart';
import 'task_empty_state.dart';
import 'task_filter_bar.dart';
import 'task_load_error.dart';
import 'task_progress_card.dart';
import 'task_search_bar.dart';

class TaskHomeBody extends StatelessWidget {
  const TaskHomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        return switch (state.status) {
          TaskStatus.initial || TaskStatus.loading => const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading tasks'),
          ),
          TaskStatus.failure => TaskLoadError(
            message: state.loadError ?? 'Could not load tasks.',
            onRetry: context.read<TaskCubit>().loadTasks,
          ),
          TaskStatus.success => const CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                sliver: SliverToBoxAdapter(child: _TaskHeader()),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: _TaskList(),
              ),
            ],
          ),
        };
      },
    );
  }
}

class NewTaskButton extends StatelessWidget {
  const NewTaskButton({super.key});

  @override
  Widget build(BuildContext context) {
    final enabled = context.select(
      (TaskCubit cubit) =>
          cubit.state.status == TaskStatus.success && !cubit.state.isSaving,
    );
    return FloatingActionButton.extended(
      onPressed: enabled ? () => openTaskForm(context) : null,
      icon: const Icon(Icons.add_rounded),
      label: const Text('New task'),
    );
  }
}

class _TaskHeader extends StatelessWidget {
  const _TaskHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<TaskCubit>();
    return Column(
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
        BlocSelector<TaskCubit, TaskState, List<Task>>(
          selector: (state) => state.tasks,
          builder: (context, tasks) {
            final completed = tasks.where((task) => task.isCompleted).length;
            return TaskProgressCard(
              totalCount: tasks.length,
              completedCount: completed,
              pendingCount: tasks.length - completed,
              progress: tasks.isEmpty ? 0 : completed / tasks.length,
            );
          },
        ),
        const SizedBox(height: 20),
        TaskSearchBar(
          searchQuery: cubit.state.searchQuery,
          onChanged: cubit.searchTasks,
        ),
        const SizedBox(height: 16),
        BlocSelector<TaskCubit, TaskState, TaskFilter>(
          selector: (state) => state.filter,
          builder: (context, filter) => TaskFilterBar(
            selectedFilter: filter,
            onChanged: cubit.changeFilter,
          ),
        ),
      ],
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      buildWhen: (previous, current) =>
          previous.tasks != current.tasks ||
          previous.filter != current.filter ||
          previous.searchQuery != current.searchQuery ||
          previous.isSaving != current.isSaving,
      builder: (context, state) {
        final tasks = state.filteredTasks;
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${tasks.length} tasks',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (state.isSaving)
                      const LinearProgressIndicator(
                        semanticsLabel: 'Saving changes',
                      ),
                  ],
                ),
              ),
            ),
            if (tasks.isEmpty)
              SliverToBoxAdapter(
                child: TaskEmptyState(hasTasks: state.tasks.isNotEmpty),
              )
            else
              SliverList.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return TaskCard(
                    key: ValueKey(task.id),
                    task: task,
                    onToggle: state.isSaving
                        ? null
                        : (value) => toggleTask(context, task, value),
                    onEdit: state.isSaving
                        ? null
                        : () => openTaskForm(context, task: task),
                    onDelete: state.isSaving
                        ? null
                        : () => confirmTaskDeletion(context, task),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
