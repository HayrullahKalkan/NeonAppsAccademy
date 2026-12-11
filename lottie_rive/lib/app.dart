import 'package:flutter/material.dart';
import 'package:lottie_rive/core/theme/app_theme.dart';
import 'package:lottie_rive/screens/splash_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Normandy Restoration',
      theme: AppTheme.dark,
      home: const SplashScreen(),
    );
  }
}
