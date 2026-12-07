import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';

import 'features/citizen/domain/repositories/citizen_repository.dart';
import 'features/citizen/presentation/cubit/citizen_cubit.dart';
import 'features/citizen/presentation/screens/citizen_screen.dart';

class GothamApp extends StatelessWidget {
  const GothamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gotham Intelligence',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,

      home: BlocProvider<CitizenCubit>(
        create: (context) =>
            CitizenCubit(repository: context.read<CitizenRepository>())
              ..fetchCitizen(1),

        child: const CitizenScreen(),
      ),
    );
  }
}
