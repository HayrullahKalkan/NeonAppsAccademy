import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/database/objectbox_service.dart';
import 'core/theme/app_theme.dart';
import 'features/coral_archive/data/datasources/coral_local_data_source_impl.dart';
import 'features/coral_archive/data/repositories/coral_repository_impl.dart';
import 'features/coral_archive/data/repositories/objectbox_performance_repository.dart';
import 'features/coral_archive/domain/repositories/coral_repository.dart';
import 'features/coral_archive/domain/repositories/performance_repository.dart';
import 'features/coral_archive/presentation/cubit/coral_cubit.dart';
import 'features/coral_archive/presentation/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const AqualisApp(
      openRepository: _openRepository,
      performanceRepository: ObjectBoxPerformanceRepository(),
    ),
  );
}

Future<CoralRepository> _openRepository() async {
  final service = await ObjectBoxService.create();
  return CoralRepositoryImpl(CoralLocalDataSourceImpl(service.store));
}

class AqualisApp extends StatelessWidget {
  final Future<CoralRepository> Function() openRepository;
  final PerformanceRepository performanceRepository;

  const AqualisApp({
    super.key,
    required this.openRepository,
    required this.performanceRepository,
  });

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: performanceRepository,
      child: MaterialApp(
        title: 'Aqualis',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: _ArchiveStartup(openRepository: openRepository),
      ),
    );
  }
}

class _ArchiveStartup extends StatefulWidget {
  final Future<CoralRepository> Function() openRepository;

  const _ArchiveStartup({required this.openRepository});

  @override
  State<_ArchiveStartup> createState() => _ArchiveStartupState();
}

class _ArchiveStartupState extends State<_ArchiveStartup> {
  late Future<CoralRepository> _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.openRepository();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CoralRepository>(
      future: _repository,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return RepositoryProvider.value(
            value: snapshot.requireData,
            child: BlocProvider(
              create: (_) => CoralCubit(snapshot.requireData)..loadFragments(),
              child: const HomeScreen(),
            ),
          );
        }
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: snapshot.connectionState != ConnectionState.done
                  ? const CircularProgressIndicator(
                      semanticsLabel: 'Opening archive',
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'The archive could not be opened.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => setState(
                              () => _repository = widget.openRepository(),
                            ),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
