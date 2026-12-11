import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource _localDataSource;

  TaskRepositoryImpl(this._localDataSource);

  @override
  Future<List<Task>> getTasks() async {
    return _localDataSource
        .getTasks()
        .map((model) => model.toEntity())
        .toList();
  }

  @override
  Future<Task> addTask({
    required String title,
    required String description,
    DateTime? dueDate,
  }) async {
    final task = Task(
      id: const Uuid().v4(),
      title: title,
      description: description,
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
    await updateTask(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) {
    return _localDataSource.saveTask(TaskModel.fromEntity(task));
  }

  @override
  Future<void> deleteTask(String id) => _localDataSource.deleteTask(id);
}
