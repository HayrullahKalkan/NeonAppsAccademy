import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:task_master/core/constants/hive_constants.dart';
import 'package:task_master/core/theme/app_theme.dart';
import 'package:task_master/features/data/datasources/task_local_data_source.dart';
import 'package:task_master/features/data/models/task_model.dart';
import 'package:task_master/features/data/repositories/task_repository_impl.dart';
import 'package:task_master/features/domain/repositories/task_repository.dart';
import 'package:task_master/features/presentation/cubit/task_cubit.dart';
import 'package:task_master/features/presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(TaskModelAdapter());

  final taskBox = await Hive.openBox<TaskModel>(
    HiveConstants.taskBox,
  );

  final localDataSource = TaskLocalDataSource(taskBox);

  final repository = TaskRepositoryImpl(localDataSource);

  runApp(
    TaskMasterApp(repository: repository),
  );
}

class TaskMasterApp extends StatelessWidget {
  final TaskRepository repository;

  const TaskMasterApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TaskCubit(repository)..loadTasks(),
      child: MaterialApp(
        title: 'TaskMaster',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}