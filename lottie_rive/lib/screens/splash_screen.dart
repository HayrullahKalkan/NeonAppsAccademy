import 'package:flutter/material.dart';

import '../core/widgets/custom_scaffold.dart';
import '../widgets/splash_content.dart';

class SplashScreen extends StatelessWidget {
  final VoidCallback? onRetry;

  const SplashScreen({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      isScrollable: true,
      alignment: Alignment.center,
      body: SplashContent(onRetry: onRetry),
    );
  }
}
