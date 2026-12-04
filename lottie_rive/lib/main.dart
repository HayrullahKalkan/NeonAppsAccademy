import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/services/storage_service.dart';
import 'package:lottie_rive/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  final cubit = RestorationCubit(storageService);

  await cubit.loadProgress();

  runApp(BlocProvider(create: (_) => cubit, lazy: false, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Normandy Restoration',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.green,
        scaffoldBackgroundColor: const Color(0xFF111713),
      ),
      home: const SplashScreen(),
    );
  }
}
