import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/features/presentation/cubit/player_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/player_state.dart';

class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      buildWhen: (previous, current) {
        return previous.isPlaying != current.isPlaying ||
            previous.isLoading != current.isLoading ||
            previous.isCompleted != current.isCompleted ||
            previous.hasNext != current.hasNext ||
            previous.hasPrevious != current.hasPrevious ||
            previous.errorMessage != current.errorMessage;
      },
      builder: (context, state) {
        final cubit = context.read<PlayerCubit>();

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Previous track',
              iconSize: 36,
              onPressed: state.hasPrevious && !state.isLoading
                  ? cubit.previous
                  : null,
              icon: const Icon(Icons.skip_previous_rounded),
            ),

            const SizedBox(width: 16),

            SizedBox(
              width: 72,
              height: 72,
              child: state.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    )
                  : IconButton.filled(
                      iconSize: 40,
                      tooltip: state.isPlaying ? 'Pause' : 'Play',
                      onPressed: cubit.togglePlayPause,
                      icon: Icon(
                        state.errorMessage != null
                            ? Icons.refresh_rounded
                            : state.isCompleted
                            ? Icons.replay_rounded
                            : state.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
            ),

            const SizedBox(width: 16),

            IconButton(
              tooltip: 'Next track',
              iconSize: 36,
              onPressed: state.hasNext && !state.isLoading ? cubit.next : null,
              icon: const Icon(Icons.skip_next_rounded),
            ),
          ],
        );
      },
    );
  }
}
