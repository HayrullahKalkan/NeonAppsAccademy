import 'package:flutter/material.dart';
import 'package:melody_maker/core/theme/app_theme.dart';
import 'package:melody_maker/features/presentation/screens/home_screen.dart';

class MelodyMakerApp extends StatelessWidget {
  const MelodyMakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MelodyMaker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
