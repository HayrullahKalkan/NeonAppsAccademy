import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository _repository;

  TaskCubit(this._repository) : super(const TaskState.initial());

  Future<void> loadTasks() async {
    if (isClosed || state.isBusy) return;

    emit(state.copyWith(status: TaskStatus.loading, clearLoadError: true));
    try {
      final tasks = _newestFirst(await _repository.getTasks());
      if (!isClosed) {
        emit(state.copyWith(tasks: tasks, status: TaskStatus.success));
      }
    } catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: TaskStatus.failure,
          loadError: 'Could not load tasks.',
        ),
      );
    }
  }

  Future<bool> saveTask({
    required String title,
    required String description,
    DateTime? dueDate,
    Task? existingTask,
  }) async {
    if (isClosed || state.isBusy || state.status != TaskStatus.success) {
      return false;
    }

    final trimmedTitle = title.trim();
    final trimmedDescription = description.trim();
    if (trimmedTitle.isEmpty) {
      emit(state.copyWith(actionError: 'Task title cannot be empty.'));
      return false;
    }

    return _mutate(() async {
      if (existingTask == null) {
        final task = await _repository.addTask(
          title: trimmedTitle,
          description: trimmedDescription,
          dueDate: dueDate,
        );
        return _newestFirst([task, ...state.tasks]);
      }

      final task = _findTask(existingTask.id).copyWith(
        title: trimmedTitle,
        description: trimmedDescription,
        dueDate: dueDate,
        clearDueDate: dueDate == null,
      );
      return _updateTask(task);
    }, errorMessage: 'Unable to save task.');
  }

  Future<bool> toggleTask(String id, bool isCompleted) {
    return _mutate(
      () => _updateTask(_findTask(id).copyWith(isCompleted: isCompleted)),
      errorMessage: 'Unable to change task status.',
    );
  }

  Future<bool> deleteTask(String id) {
    return _mutate(() async {
      await _repository.deleteTask(id);
      return state.tasks.where((task) => task.id != id).toList();
    }, errorMessage: 'Unable to delete task.');
  }

  List<Task> _newestFirst(List<Task> tasks) =>
      [...tasks]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Task _findTask(String id) => state.tasks.firstWhere((task) => task.id == id);

  Future<List<Task>> _updateTask(Task task) async {
    await _repository.updateTask(task);
    return [
      for (final current in state.tasks) current.id == task.id ? task : current,
    ];
  }

  Future<bool> _mutate(
    Future<List<Task>> Function() operation, {
    required String errorMessage,
  }) async {
    if (isClosed || state.isBusy || state.status != TaskStatus.success) {
      return false;
    }

    emit(state.copyWith(isSaving: true, clearActionError: true));
    try {
      final tasks = await operation();
      if (!isClosed) emit(state.copyWith(tasks: tasks, isSaving: false));
      return true;
    } catch (error, stackTrace) {
      if (isClosed) return false;
      addError(error, stackTrace);
      emit(state.copyWith(isSaving: false, actionError: errorMessage));
      return false;
    }
  }

  void searchTasks(String query) {
    if (!isClosed && query != state.searchQuery) {
      emit(state.copyWith(searchQuery: query));
    }
  }

  void changeFilter(TaskFilter filter) {
    if (!isClosed && filter != state.filter) {
      emit(state.copyWith(filter: filter));
    }
  }
}
