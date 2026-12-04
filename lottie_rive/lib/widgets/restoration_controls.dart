import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';
import 'package:lottie_rive/models/restoration_status.dart';

class RestorationControls extends StatelessWidget {
  const RestorationControls({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RestorationCubit, RestorationState, RestorationStatus>(
      selector: (state) => state.status,
      builder: (context, status) {
        final cubit = context.read<RestorationCubit>();

        final isRunning = status == RestorationStatus.running;

        final isPaused = status == RestorationStatus.paused;

        final isCompleted = status == RestorationStatus.completed;

        final isInitial = status == RestorationStatus.initial;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isRunning || isCompleted
                        ? null
                        : cubit.startRestoration,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(isPaused ? 'Continue' : 'Start'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isRunning ? () => cubit.stopRestoration() : null,
                    icon: const Icon(Icons.pause),
                    label: const Text('Stop'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: isInitial ? null : () => cubit.resetRestoration(),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset Restoration'),
            ),
          ],
        );
      },
    );
  }
}
