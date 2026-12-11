import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import 'restoration_animation_host.dart';
import 'restoration_controls.dart';
import 'restoration_image.dart';
import 'restoration_progress.dart';
import 'restoration_status_text.dart';

class RestorationBody extends StatelessWidget {
  const RestorationBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HISTORICAL ARCHIVE',
          style: theme.textTheme.labelMedium?.copyWith(
            letterSpacing: 3,
            color: secondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Normandy, 1944',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Restore the past. Preserve the history.',
          style: TextStyle(color: secondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        const RestorationImage(),
        const SizedBox(height: AppSpacing.lg),
        const RestorationProgress(),
        const SizedBox(height: AppSpacing.screenPadding),
        const RestorationAnimationHost(),
        const RestorationStatusText(),
        const SizedBox(height: AppSpacing.lg),
        const RestorationControls(),
      ],
    );
  }
}
