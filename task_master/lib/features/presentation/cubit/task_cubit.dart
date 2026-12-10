import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:task_master/features/domain/entities/task.dart';
import 'package:task_master/features/domain/repositories/task_repository.dart';
import 'package:task_master/features/presentation/cubit/task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository _repository;
  final Uuid _uuid = const Uuid();

  TaskCubit(this._repository) : super(TaskState());

  Future<bool> loadTasks() {
    return _runOperation();
  }

  Future<bool> saveTask({
    required String title,
    required String description,
    DateTime? dueDate,
    Task? existingTask,
  }) async {
    if (isClosed || state.isBusy) return false;

    final trimmedTitle = title.trim();
    final trimmedDescription = description.trim();

    if (trimmedTitle.isEmpty) {
      emit(
        state.copyWith(
          status: TaskStatus.failure,
          errorMessage: 'Task title cannot be empty.',
        ),
      );

      return false;
    }

    final Task task;

    if (existingTask == null) {
      task = Task(
        id: _uuid.v4(),
        title: trimmedTitle,
        description: trimmedDescription,
        createdAt: DateTime.now(),
        dueDate: dueDate,
      );
    } else {
      task = existingTask.copyWith(
        title: trimmedTitle,
        description: trimmedDescription,
        dueDate: dueDate,
        clearDueDate: dueDate == null,
      );
    }

    return _runOperation(action: () => _repository.saveTask(task));
  }

  Future<bool> toggleTask(Task task) {
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);

    return _runOperation(action: () => _repository.saveTask(updatedTask));
  }

  Future<bool> deleteTask(String id) {
    return _runOperation(action: () => _repository.deleteTask(id));
  }

  void searchTasks(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void changeFilter(TaskFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  Future<bool> _runOperation({Future<void> Function()? action}) async {
    if (isClosed || state.isBusy) return false;

    emit(
      state.copyWith(
        status: action == null ? TaskStatus.loading : TaskStatus.saving,
        clearError: true,
      ),
    );

    try {
      if (action != null) {
        await action();
      }

      final tasks = await _repository.getTasks();

      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (isClosed) return false;

      emit(
        state.copyWith(
          tasks: tasks,
          status: TaskStatus.success,
          clearError: true,
        ),
      );

      return true;
    } catch (error, stackTrace) {
      if (isClosed) return false;

      addError(error, stackTrace);

      emit(
        state.copyWith(
          status: TaskStatus.failure,
          errorMessage: 'Task operation failed. Please try again.',
        ),
      );

      return false;
    }
  }
}
