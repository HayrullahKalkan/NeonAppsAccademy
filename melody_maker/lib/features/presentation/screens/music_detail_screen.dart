import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/core/theme/app_theme.dart';
import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/domain/repositories/music_repository.dart';
import 'package:melody_maker/features/presentation/cubit/music_detail_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/music_detail_state.dart';
import 'package:melody_maker/features/presentation/widgets/music_cover.dart';
import 'package:melody_maker/features/presentation/widgets/favorite_button.dart';
import 'package:melody_maker/features/presentation/widgets/mini_player.dart';

class MusicDetailScreen extends StatelessWidget {
  final List<Music> tracks;

  const MusicDetailScreen({
    super.key,
    required this.tracks,
  });

  static Route<void> route(
    Music music, {
    required List<Music> tracks,
  }) {
    return MaterialPageRoute<void>(
      builder: (context) {
        return BlocProvider<MusicDetailCubit>(
          create: (context) => MusicDetailCubit(
            repository: context.read<MusicRepository>(),
            music: music,
          )..loadDetail(),

          child: MusicDetailScreen(
            tracks: tracks,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Details'),
      ),

      bottomNavigationBar: const MiniPlayer(),

      body: SafeArea(
        top: false,

        child: BlocBuilder<
            MusicDetailCubit,
            MusicDetailState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 500,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [
                      if (state.isLoading)
                        const LinearProgressIndicator(),

                      const SizedBox(height: 16),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final coverSize = constraints
                              .maxWidth
                              .clamp(0.0, 280.0)
                              .toDouble();

                          return Center(
                            child: MusicCover(
                              imageUrl: state.music.coverUrl,
                              size: coverSize,
                              borderRadius: 24,
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 32),

                      Text(
                        state.music.title,
                        textAlign: TextAlign.center,

                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        state.music.artistName,
                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          color: AppTheme.secondaryText,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Center(
                        child: FavoriteButton(
                          music: state.music,
                        ),
                      ),

                      const SizedBox(height: 24),
                      Card(
                        color: AppTheme.surface,

                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.album_rounded,
                              ),

                              title: const Text('Album'),

                              subtitle: Text(
                                state.music.albumName,
                              ),
                            ),

                            const Divider(height: 1),

                            ListTile(
                              leading: const Icon(
                                Icons.timer_outlined,
                              ),

                              title: const Text('Duration'),

                              subtitle: Text(
                                '${state.music.duration} seconds',
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 24),

                        Text(
                          state.errorMessage!,
                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme.error,
                          ),
                        ),

                        const SizedBox(height: 12),

                        FilledButton(
                          onPressed: context
                              .read<MusicDetailCubit>()
                              .loadDetail,

                          child: const Text('Try Again'),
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