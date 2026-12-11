import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/app_spacing.dart';

class SplashContent extends StatelessWidget {
  final VoidCallback? onRetry;

  const SplashContent({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.document_scanner_outlined, size: 64),
        const SizedBox(height: AppSpacing.lg),
        const Text(
          'NORMANDY',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            letterSpacing: 6,
          ),
        ),
        const Text('1944', style: TextStyle(fontSize: 20, letterSpacing: 8)),
        const SizedBox(height: AppSpacing.md),
        const Text('Historical Photo Restoration', textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xxl),
        if (onRetry == null) ...[
          Lottie.asset(
            AppAssets.loadingAnimation,
            width: 120,
            height: 120,
            errorBuilder: (_, _, _) =>
                const Center(child: CircularProgressIndicator()),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Preparing historical archives...',
            textAlign: TextAlign.center,
          ),
        ] else ...[
          const Text(
            'Saved progress could not be loaded.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ],
    );
  }
}
