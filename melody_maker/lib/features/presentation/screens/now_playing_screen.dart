import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/core/theme/app_theme.dart';
import 'package:melody_maker/features/presentation/cubit/player_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/player_state.dart';
import 'package:melody_maker/features/presentation/widgets/music_cover.dart';
import 'package:melody_maker/features/presentation/widgets/favorite_button.dart';
import 'package:melody_maker/features/presentation/widgets/player_controls.dart';
import 'package:melody_maker/features/presentation/widgets/player_seek_bar.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Playing'),
        centerTitle: true,
      ),

      body: SafeArea(
        top: false,

        child: BlocBuilder<PlayerCubit, PlayerState>(
          buildWhen: (previous, current) {
            return previous.currentMusic !=
                    current.currentMusic ||
                previous.currentIndex !=
                    current.currentIndex ||
                previous.queue != current.queue ||
                previous.errorMessage !=
                    current.errorMessage;
          },

          builder: (context, state) {
            final music = state.currentMusic;

            if (music == null) {
              return const Center(
                child: Text('No track selected.'),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 500,
                  ),

                  child: Column(
                    children: [
                      Text(
                        'TRACK ${state.currentIndex + 1}'
                        ' OF ${state.queue.length}',

                        style: const TextStyle(
                          color: AppTheme.secondaryText,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 24),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          return MusicCover(
                            imageUrl: music.coverUrl,
                            size: constraints.maxWidth
                                .clamp(0.0, 320.0)
                                .toDouble(),
                            borderRadius: 24,
                          );
                        },
                      ),

                      const SizedBox(height: 32),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  music.title,

                                  style: Theme.of(context)
                                      .textTheme.headlineSmall
                                      ?.copyWith(
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  music.artistName,

                                  style: const TextStyle(
                                    fontSize: 16,
                                    color:
                                        AppTheme.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          FavoriteButton(
                            music: music,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      PlayerSeekBar(
                        key: ValueKey(music.id),
                      ),

                      const SizedBox(height: 24),

                      const PlayerControls(),

                      const SizedBox(height: 24),

                      const Text(
                        'Song preview',
                        style: TextStyle(
                          color: AppTheme.secondaryText,
                        ),
                      ),

                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 16),

                        Text(
                          state.errorMessage!,
                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}