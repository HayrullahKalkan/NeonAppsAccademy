import 'package:hive_flutter/hive_flutter.dart';

import '../../features/tasks/data/models/task_model.dart';
import '../constants/hive_constants.dart';

Future<Box<TaskModel>> openTaskBox() async {
  await Hive.initFlutter();

  final adapter = TaskModelAdapter();
  if (!Hive.isAdapterRegistered(adapter.typeId)) {
    Hive.registerAdapter(adapter);
  }

  return Hive.openBox<TaskModel>(HiveConstants.taskBox);
}
