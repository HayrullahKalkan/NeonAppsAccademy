import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand_logo.dart';

/// Oturum durumu belli olana kadar gösterilir (router yönlendirir).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  static const _indicatorSize = 24.0;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandLogo(large: true),
            SizedBox(height: AppSpacing.xl),
            SizedBox.square(
              dimension: _indicatorSize,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}
