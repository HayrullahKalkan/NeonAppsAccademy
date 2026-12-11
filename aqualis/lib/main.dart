import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/database/objectbox_service.dart';
import 'core/theme/app_theme.dart';

import 'features/data/datasources/coral_local_data_source_impl.dart';
import 'features/data/repositories/coral_repository_impl.dart';
import 'features/domain/repositories/coral_repository.dart';
import 'features/presentation/cubit/coral_cubit.dart';
import 'features/presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final objectBox = await ObjectBoxService.create();

  final localDataSource = CoralLocalDataSourceImpl(objectBox.store);

  final CoralRepository repository = CoralRepositoryImpl(localDataSource);

  runApp(
    RepositoryProvider<CoralRepository>.value(
      value: repository,
      child: BlocProvider<CoralCubit>(
        create: (context) =>
            CoralCubit(context.read<CoralRepository>())..loadFragments(),
        child: const AqualisApp(),
      ),
    ),
  );
}

class AqualisApp extends StatelessWidget {
  const AqualisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aqualis',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
