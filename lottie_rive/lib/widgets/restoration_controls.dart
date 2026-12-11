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
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.isSaving != current.isSaving ||
          previous.saveFailed != current.saveFailed,
      builder: (context, state) {
        final cubit = context.read<RestorationCubit>();

        return SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (state.isSaving)
                const LinearProgressIndicator(
                  semanticsLabel: 'Saving progress',
                ),

              if (state.saveFailed) ...[
                const Text(
                  'Progress could not be saved.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: cubit.retrySave,
                  child: const Text('Retry saving'),
                ),
              ],

              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: state.canStart ? cubit.startRestoration : null,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(state.isPaused ? 'Continue' : 'Start'),
                  ),
                  OutlinedButton.icon(
                    onPressed: state.canStop ? cubit.stopRestoration : null,
                    icon: const Icon(Icons.pause),
                    label: const Text('Stop'),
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
          ),
        );
      },
    );
  }
}
