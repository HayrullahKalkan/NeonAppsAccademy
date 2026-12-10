import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:task_master/core/constants/hive_constants.dart';
import 'package:task_master/features/data/datasources/task_local_data_source.dart';
import 'package:task_master/features/data/models/task_model.dart';
import 'package:task_master/features/data/repositories/task_repository_impl.dart';
import 'package:task_master/features/domain/repositories/task_repository.dart';
import 'package:task_master/features/presentation/cubit/task_cubit.dart';
import 'package:task_master/features/presentation/cubit/task_state.dart';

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
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _TestScreen(),
      ),
    );
  }
}

class _TestScreen extends StatelessWidget {
  const _TestScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskMaster'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: BlocBuilder<TaskCubit, TaskState>(
            builder: (context, state) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total tasks: ${state.totalCount}'),
                  const SizedBox(height: 16),
                  if (state.errorMessage != null)
                    Text(state.errorMessage!),
                  ElevatedButton(
                    onPressed: state.isBusy
                        ? null
                        : () {
                            context.read<TaskCubit>().saveTask(
                              title: 'Learn Hive',
                              description: 'Test task',
                            );
                          },
                    child: const Text('Add Test Task'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}