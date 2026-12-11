import '../../domain/entities/task.dart';

enum TaskStatus { initial, loading, success, failure }

enum TaskFilter { all, pending, completed }

class TaskState {
  final List<Task> tasks;
  final TaskStatus status;
  final TaskFilter filter;
  final String searchQuery;
  final bool isSaving;
  final String? loadError;
  final String? actionError;

  const TaskState.initial()
    : this._(
        tasks: const [],
        status: TaskStatus.initial,
        filter: TaskFilter.all,
        searchQuery: '',
        isSaving: false,
      );

  const TaskState._({
    required this.tasks,
    required this.status,
    required this.filter,
    required this.searchQuery,
    required this.isSaving,
    this.loadError,
    this.actionError,
  });

  bool get isBusy => status == TaskStatus.loading || isSaving;

  List<Task> get filteredTasks {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty && filter == TaskFilter.all) return tasks;

    return List.unmodifiable(
      tasks.where((task) {
        final matchesFilter = switch (filter) {
          TaskFilter.all => true,
          TaskFilter.pending => !task.isCompleted,
          TaskFilter.completed => task.isCompleted,
        };
        final matchesSearch =
            task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query);
        return matchesFilter && matchesSearch;
      }),
    );
  }

  TaskState copyWith({
    List<Task>? tasks,
    TaskStatus? status,
    TaskFilter? filter,
    String? searchQuery,
    bool? isSaving,
    String? loadError,
    String? actionError,
    bool clearLoadError = false,
    bool clearActionError = false,
  }) {
    return TaskState._(
      tasks: tasks == null ? this.tasks : List.unmodifiable(tasks),
      status: status ?? this.status,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      isSaving: isSaving ?? this.isSaving,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
      actionError: clearActionError ? null : actionError ?? this.actionError,
    );
  }
}
