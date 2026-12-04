import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class RestorationAnimation extends StatelessWidget {
  final AnimationController controller;

  const RestorationAnimation({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'assets/animations/restoration.json',
        controller: controller,
        width: 160,
        height: 160,
        fit: BoxFit.contain,
        repeat: false,
        animate: false,
      ),
    );
  }
}
