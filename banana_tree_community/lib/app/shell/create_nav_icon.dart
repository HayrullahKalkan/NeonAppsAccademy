import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';

/// Alt menünün ortasındaki "Oluştur" ikonu: dolu yeşil kutu, diğer
/// sekmelerden görsel olarak ayrışır çünkü sekme değil eylemdir.
class CreateNavIcon extends StatelessWidget {
  const CreateNavIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.smAll,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Icon(Icons.add, color: AppColors.onPrimary),
      ),
    );
  }
}
