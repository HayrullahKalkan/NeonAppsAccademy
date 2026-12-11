import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const ComedyClubApp());
}

class ComedyClubApp extends StatelessWidget {
  const ComedyClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laugh Lounge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF12121B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFEA4B77),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
