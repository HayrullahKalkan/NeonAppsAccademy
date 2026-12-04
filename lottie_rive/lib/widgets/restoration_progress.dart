import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';

class RestorationProgress extends StatelessWidget {
  const RestorationProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
        RestorationCubit,
        RestorationState,
        double>(
      selector: (state) => state.progress,
      builder: (context, progress) {
        return Column(
          children: [
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text('Restoration Progress'),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        );
      },
    );
  }
}