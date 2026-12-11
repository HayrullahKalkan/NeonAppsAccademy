import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lottie_rive/core/constants/app_spacing.dart';
import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';

class RestorationProgress extends StatelessWidget {
  const RestorationProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestorationCubit, RestorationState>(
      buildWhen: (previous, current) => previous.progress != current.progress,

      builder: (context, state) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(child: Text('Restoration Progress')),
                Text(
                  '${state.percentage.toInt()}%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            LinearProgressIndicator(
              value: state.progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        );
      },
    );
  }
}
