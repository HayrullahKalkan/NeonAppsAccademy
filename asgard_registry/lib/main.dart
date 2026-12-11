import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';

import 'features/data/datasources/citizen_local_data_source_impl.dart';
import 'features/data/repositories/citizen_repository_impl.dart';
import 'features/domain/repositories/citizen_repository.dart';
import 'features/presentation/cubit/citizen_cubit.dart';
import 'features/presentation/screens/citizen_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final databaseHelper = DatabaseHelper();

  final localDataSource = CitizenLocalDataSourceImpl(databaseHelper);

  final repository = CitizenRepositoryImpl(localDataSource);

  runApp(AsgardApp(repository: repository));
}

class AsgardApp extends StatelessWidget {
  final CitizenRepository repository;

  const AsgardApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (_) => CitizenCubit(repository)..loadCitizens(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Asgard Registry',
        theme: AppTheme.darkTheme,
        home: const CitizenListScreen(),
      ),
    );
  }
}
