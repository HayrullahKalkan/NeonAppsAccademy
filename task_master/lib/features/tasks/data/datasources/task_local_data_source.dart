import 'package:hive/hive.dart';

import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  List<TaskModel> getTasks();
  Future<void> saveTask(TaskModel task);
  Future<void> deleteTask(String id);
}

class HiveTaskLocalDataSource implements TaskLocalDataSource {
  final Box<TaskModel> _box;

  HiveTaskLocalDataSource(this._box);

  @override
  List<TaskModel> getTasks() => _box.values.toList();

  @override
  Future<void> saveTask(TaskModel task) => _box.put(task.id, task);

  @override
  Future<void> deleteTask(String id) => _box.delete(id);
}
