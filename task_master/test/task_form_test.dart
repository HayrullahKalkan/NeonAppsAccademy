import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_master/features/tasks/domain/entities/task.dart';
import 'package:task_master/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_master/main.dart';

void main() {
  testWidgets(
    'opens the local form route and saves on a small keyboard-constrained screen',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      addTearDown(tester.view.reset);
      final repository = _TaskRepository();
      await tester.pumpWidget(
        TaskMasterApp(openRepository: () async => repository),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('No tasks yet'), findsOneWidget);

      await tester.tap(find.text('New task'));
      await tester.pumpAndSettle();
      final title = find.byType(TextFormField).first;
      await tester.ensureVisible(title);
      await tester.enterText(title, 'Read Dart docs');
      tester.view.viewInsets = const FakeViewPadding(bottom: 150);
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Create Task');
      await tester.ensureVisible(save);
      await tester.tap(save);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();

      expect(repository.tasks.single.title, 'Read Dart docs');
      expect(find.text('TaskMaster'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

class _TaskRepository implements TaskRepository {
  final tasks = <Task>[];

  @override
  Future<List<Task>> getTasks() async => List.unmodifiable(tasks);

  @override
  Future<Task> addTask({
    required String title,
    required String description,
    DateTime? dueDate,
  }) async {
    final task = Task(
      id: '1',
      title: title,
      description: description,
      createdAt: DateTime(2026),
      dueDate: dueDate,
    );
    tasks.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async => throw UnimplementedError();

  @override
  Future<void> deleteTask(String id) async => throw UnimplementedError();
}
