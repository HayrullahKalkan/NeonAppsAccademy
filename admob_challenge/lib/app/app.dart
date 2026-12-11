import 'package:flutter/material.dart';

import '../screens/welcome_screen.dart';
import 'app_theme.dart';

class AdMobChallengeApp extends StatelessWidget {
  const AdMobChallengeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lilith | AdMob Challenge',
      theme: AppTheme.dark,
      home: const WelcomeScreen(),
    );
  }
}
