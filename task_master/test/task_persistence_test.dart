import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:task_master/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:task_master/features/tasks/data/models/task_model.dart';
import 'package:task_master/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:task_master/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_master/features/tasks/presentation/cubit/task_state.dart';

void main() {
  test('creates unique tasks and persists edits, completion and deletion across reopen', () async {
    final directory = await Directory.systemTemp.createTemp(
      'task_master_test_',
    );
    Hive.init(directory.path);
    final adapter = TaskModelAdapter();
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter(adapter);
    }
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });

    Future<Box<TaskModel>> open() => Hive.openBox<TaskModel>('tasks');
    TaskRepositoryImpl repository(Box<TaskModel> box) =>
        TaskRepositoryImpl(HiveTaskLocalDataSource(box));

    final box = await open();
    // Existing records already use string IDs and may have a stored due date.
    await box.put(
      'existing',
      TaskModel(
        id: 'existing',
        title: 'Existing task',
        description: 'Old notes',
        isCompleted: false,
        createdAt: DateTime(2099, 1, 2),
        dueDate: DateTime(2024, 2, 1),
      ),
    );

    final cubit = TaskCubit(repository(box));
    addTearDown(cubit.close);
    await cubit.loadTasks();
    final existing = cubit.state.tasks.single;
    expect(
      await cubit.saveTask(
        title: '  Revised task ',
        description: ' Reef ',
        existingTask: existing,
      ),
      isTrue,
    );
    expect(await cubit.toggleTask(existing.id, true), isTrue);
    expect(await cubit.saveTask(title: 'Temporary', description: ''), isTrue);
    expect(await cubit.saveTask(title: 'Temporary', description: ''), isTrue);
    final ids = cubit.state.tasks.map((task) => task.id).toSet();
    expect(ids, hasLength(3));
    expect(cubit.state.tasks.first.id, existing.id);
    for (final id in ids.where((id) => id != existing.id)) {
      expect(await cubit.deleteTask(id), isTrue);
    }
    cubit.searchTasks('  REEF ');
    cubit.changeFilter(TaskFilter.completed);
    expect(cubit.state.filteredTasks.single.id, existing.id);
    expect(() => cubit.state.tasks.clear(), throwsUnsupportedError);

    await box.close();
    final persisted = (await repository(await open()).getTasks()).single;
    expect(persisted.id, existing.id);
    expect(persisted.title, 'Revised task');
    expect(persisted.description, 'Reef');
    expect(persisted.createdAt, existing.createdAt);
    expect(persisted.isCompleted, isTrue);
    expect(persisted.dueDate, isNull);
  });
}
