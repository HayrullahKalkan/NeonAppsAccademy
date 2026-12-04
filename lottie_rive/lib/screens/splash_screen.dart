import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:lottie_rive/screens/restoration_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RestorationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.document_scanner_outlined, size: 64),
            const SizedBox(height: 24),
            const Text(
              'NORMANDY',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 6,
              ),
            ),
            const Text(
              '1944',
              style: TextStyle(fontSize: 20, letterSpacing: 8),
            ),
            const SizedBox(height: 12),
            const Text('Historical Photo Restoration'),
            const SizedBox(height: 48),
            Lottie.asset(
              'assets/animations/loading.json',
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 16),
            const Text('Preparing historical archives...'),
          ],
        ),
      ),
    );
  }
}
