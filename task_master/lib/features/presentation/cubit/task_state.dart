import 'package:task_master/features/domain/entities/task.dart';

enum TaskStatus { initial, loading, saving, success, failure }

enum TaskFilter { all, pending, completed }

class TaskState {
  final List<Task> tasks;
  final TaskStatus status;
  final TaskFilter filter;
  final String searchQuery;
  final String? errorMessage;

  TaskState({
    List<Task> tasks = const [],
    this.status = TaskStatus.initial,
    this.filter = TaskFilter.all,
    this.searchQuery = '',
    this.errorMessage,
  }) : tasks = List.unmodifiable(tasks);

  bool get isBusy =>
      status == TaskStatus.loading || status == TaskStatus.saving;

  int get totalCount => tasks.length;

  int get completedCount => tasks.where((task) => task.isCompleted).length;

  int get pendingCount => totalCount - completedCount;

  double get progress => totalCount == 0 ? 0.0 : completedCount / totalCount;

  List<Task> get filteredTasks {
    final query = searchQuery.trim().toLowerCase();

    return tasks.where((task) {
      final matchesFilter = switch (filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !task.isCompleted,
        TaskFilter.completed => task.isCompleted,
      };

      final matchesSearch =
          task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  TaskState copyWith({
    List<Task>? tasks,
    TaskStatus? status,
    TaskFilter? filter,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      status: status ?? this.status,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
