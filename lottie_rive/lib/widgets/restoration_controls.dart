import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lottie_rive/core/constants/app_spacing.dart';
import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';

class RestorationControls extends StatelessWidget {
  const RestorationControls({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestorationCubit, RestorationState>(
      buildWhen: (previous, current) => previous.status != current.status,

      builder: (context, state) {
        final cubit = context.read<RestorationCubit>();

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: state.canStart ? cubit.startRestoration : null,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(state.isPaused ? 'Continue' : 'Start'),
                  ),
                ),

                const SizedBox(width: AppSpacing.sm),

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: state.canStop ? cubit.stopRestoration : null,
                    icon: const Icon(Icons.pause),
                    label: const Text('Stop'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            TextButton.icon(
              onPressed: state.canReset ? cubit.resetRestoration : null,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset Restoration'),
            ),
          ],
        );
      },
    );
  }
}
