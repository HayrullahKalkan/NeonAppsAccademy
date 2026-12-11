import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/performance_repository.dart';
import '../cubit/performance_cubit.dart';
import '../screens/performance_screen.dart';

class OpenPerformanceButton extends StatelessWidget {
  const OpenPerformanceButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.speed_outlined),
      tooltip: 'Archive performance',
      onPressed: () {
        final repository = context.read<PerformanceRepository>();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider(
              create: (_) => PerformanceCubit(repository),
              child: const PerformanceScreen(),
            ),
          ),
        );
      },
    );
  }
}
