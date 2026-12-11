import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'package:lottie_rive/core/constants/app_assets.dart';

class RestorationAnimation extends StatelessWidget {
  final AnimationController controller;

  const RestorationAnimation({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        AppAssets.restorationAnimation,
        controller: controller,
        width: 160,
        height: 160,
        fit: BoxFit.contain,
        repeat: false,
        animate: false,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 160,
          child: Center(child: Text('Restoration animation unavailable.')),
        ),
      ),
    );
  }
}
