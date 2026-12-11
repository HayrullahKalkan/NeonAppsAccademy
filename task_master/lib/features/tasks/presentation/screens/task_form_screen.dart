import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';
import '../widgets/task_form.dart';

class TaskFormScreen extends StatelessWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(task == null ? 'New Task' : 'Edit Task')),
      body: SafeArea(top: false, child: TaskForm(task: task)),
    );
  }
}
