import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/database/task_database.dart';
import 'core/theme/app_theme.dart';
import 'features/tasks/data/datasources/task_local_data_source.dart';
import 'features/tasks/data/repositories/task_repository_impl.dart';
import 'features/tasks/domain/repositories/task_repository.dart';
import 'features/tasks/presentation/cubit/task_cubit.dart';
import 'features/tasks/presentation/screens/home_screen.dart';
import 'features/tasks/presentation/widgets/task_load_error.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TaskMasterApp(openRepository: _openRepository));
}

Future<TaskRepository> _openRepository() async {
  final box = await openTaskBox();
  return TaskRepositoryImpl(HiveTaskLocalDataSource(box));
}

class TaskMasterApp extends StatelessWidget {
  final Future<TaskRepository> Function() openRepository;

  const TaskMasterApp({super.key, required this.openRepository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskMaster',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _TaskStartup(openRepository: openRepository),
    );
  }
}

class _TaskStartup extends StatefulWidget {
  final Future<TaskRepository> Function() openRepository;

  const _TaskStartup({required this.openRepository});

  @override
  State<_TaskStartup> createState() => _TaskStartupState();
}

class _TaskStartupState extends State<_TaskStartup> {
  late Future<TaskRepository> _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.openRepository();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TaskRepository>(
      future: _repository,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return BlocProvider(
            create: (_) => TaskCubit(snapshot.requireData)..loadTasks(),
            child: const HomeScreen(),
          );
        }
        return Scaffold(
          body: SafeArea(
            child: snapshot.connectionState == ConnectionState.done
                ? TaskLoadError(
                    message: 'Task storage could not be opened.',
                    onRetry: () =>
                        setState(() => _repository = widget.openRepository()),
                  )
                : const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Opening task storage',
                    ),
                  ),
          ),
        );
      },
    );
  }
}
