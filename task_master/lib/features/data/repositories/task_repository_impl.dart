import 'package:task_master/features/data/datasources/task_local_data_source.dart';
import 'package:task_master/features/data/models/task_model.dart';
import 'package:task_master/features/domain/entities/task.dart';
import 'package:task_master/features/domain/repositories/task_repository.dart';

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
  Future<void> saveTask(Task task) async {
    final model = TaskModel.fromEntity(task);

    await _localDataSource.saveTask(model);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _localDataSource.deleteTask(id);
  }
}
