import '../entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();

  Future<Task> addTask({
    required String title,
    required String description,
    DateTime? dueDate,
  });

  Future<void> updateTask(Task task);

  Future<void> deleteTask(String id);
}
