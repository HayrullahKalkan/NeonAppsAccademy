import 'package:hive/hive.dart';
import 'package:task_master/features/data/models/task_model.dart';

class TaskLocalDataSource {
  final Box<TaskModel> _taskBox;

  TaskLocalDataSource(this._taskBox);

  List<TaskModel> getTasks() {
    return _taskBox.values.toList();
  }

  TaskModel? getTaskById(String id) {
    return _taskBox.get(id);
  }

  Future<void> addTask(TaskModel task) async {
    await _taskBox.put(task.id, task);
  }

  Future<void> updateTask(TaskModel task) async {
    await _taskBox.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await _taskBox.delete(id);
  }
}
