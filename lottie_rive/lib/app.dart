import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'cubit/restoration_cubit.dart';
import 'screens/restoration_screen.dart';
import 'screens/splash_screen.dart';
import 'services/storage_service.dart';

class MyApp extends StatelessWidget {
  final StorageService storage;

  const MyApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Normandy Restoration',
      theme: AppTheme.dark,
      home: _RestorationStartup(storage: storage),
    );
  }
}

class _RestorationStartup extends StatefulWidget {
  final StorageService storage;

  const _RestorationStartup({required this.storage});

  @override
  State<_RestorationStartup> createState() => _RestorationStartupState();
}

class _RestorationStartupState extends State<_RestorationStartup> {
  late Future<double> _progress;

  @override
  void initState() {
    super.initState();
    _progress = _loadProgress();
  }

  Future<double> _loadProgress() async {
    final splashDuration = Future<void>.delayed(const Duration(seconds: 3));
    final progress = await widget.storage.loadProgress();
    await splashDuration;
    return progress;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<double>(
      future: _progress,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SplashScreen();
        }
        if (snapshot.hasError) {
          return SplashScreen(
            onRetry: () => setState(() => _progress = _loadProgress()),
          );
        }
        return BlocProvider(
          create: (_) => RestorationCubit(
            widget.storage,
            savedProgress: snapshot.requireData,
          ),
          child: const RestorationScreen(),
        );
      },
    );
  }
}
