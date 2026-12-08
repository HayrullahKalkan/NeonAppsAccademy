import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/core/theme/app_theme.dart';
import 'package:melody_maker/features/presentation/cubit/player_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/player_state.dart';
import 'package:melody_maker/features/presentation/screens/now_playing_screen.dart';
import 'package:melody_maker/features/presentation/widgets/music_cover.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      buildWhen: (previous, current) {
        return previous.currentMusic != current.currentMusic ||
            previous.isPlaying != current.isPlaying ||
            previous.isLoading != current.isLoading ||
            previous.isCompleted != current.isCompleted ||
            previous.hasNext != current.hasNext ||
            previous.errorMessage != current.errorMessage;
      },

      builder: (context, state) {
        final music = state.currentMusic;

        if (music == null) {
          return const SizedBox.shrink();
        }

        final cubit = context.read<PlayerCubit>();

        return SafeArea(
          top: false,

          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),

            child: Material(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,

              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NowPlayingScreen(),
                    ),
                  );
                },

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),

                      child: Row(
                        children: [
                          MusicCover(imageUrl: music.coverUrl, size: 48),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  music.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,

                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Text(
                                  music.artistName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,

                                  style: const TextStyle(
                                    color: AppTheme.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (state.isLoading)
                            const SizedBox(
                              width: 48,
                              height: 48,
                              child: Padding(
                                padding: EdgeInsets.all(14),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else
                            IconButton(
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

                          IconButton(
                            tooltip: 'Next track',

                            onPressed: state.hasNext && !state.isLoading
                                ? cubit.next
                                : null,

                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        ],
                      ),
                    ),

                    BlocSelector<PlayerCubit, PlayerState, double>(
                      selector: (state) {
                        if (state.duration.inMilliseconds <= 0) {
                          return 0.0;
                        }

                        return (state.position.inMilliseconds /
                                state.duration.inMilliseconds)
                            .clamp(0.0, 1.0)
                            .toDouble();
                      },

                      builder: (context, progress) {
                        return LinearProgressIndicator(
                          value: progress,
                          minHeight: 2,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
