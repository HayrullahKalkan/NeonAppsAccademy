import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'package:lottie_rive/core/constants/app_assets.dart';
import 'package:lottie_rive/core/constants/app_spacing.dart';
import 'package:lottie_rive/core/widgets/custom_scaffold.dart';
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
    return CustomScaffold(
      isScrollable: true,
      alignment: Alignment.center,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.document_scanner_outlined, size: 64),
          const SizedBox(height: AppSpacing.lg),

          const Text(
            'NORMANDY',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
            ),
          ),

          const Text('1944', style: TextStyle(fontSize: 20, letterSpacing: 8)),

          const SizedBox(height: AppSpacing.md),

          const Text(
            'Historical Photo Restoration',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.xxl),

          Lottie.asset(AppAssets.loadingAnimation, width: 120, height: 120),

          const SizedBox(height: AppSpacing.md),

          const Text(
            'Preparing historical archives...',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
