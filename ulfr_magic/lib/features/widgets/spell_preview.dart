import 'package:flutter/material.dart';

import 'package:ulfr_magic/core/theme/app_colors.dart';

class SpellPreview extends StatelessWidget {
  final Widget child;
  final double height;

  const SpellPreview({super.key, required this.child, this.height = 140});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.preview,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
