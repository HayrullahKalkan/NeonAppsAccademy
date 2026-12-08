import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/features/presentation/cubit/music_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/music_state.dart';
import 'package:melody_maker/features/presentation/widgets/music_list.dart';
import 'package:melody_maker/features/presentation/widgets/music_status_view.dart';

class MusicResults extends StatelessWidget {
  const MusicResults({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MusicCubit, MusicState>(
      buildWhen: (previous, current) {
        return previous.status != current.status ||
            previous.tracks != current.tracks ||
            previous.errorMessage != current.errorMessage ||
            previous.query != current.query;
      },

      builder: (context, state) {
        switch (state.status) {
          case MusicStatus.initial:
          case MusicStatus.loading:
            return const Center(child: CircularProgressIndicator());

          case MusicStatus.success:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    state.query.isEmpty ? 'Trending tracks' : 'Search results',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),

                Expanded(child: MusicList(tracks: state.tracks)),
              ],
            );

          case MusicStatus.empty:
            return const MusicStatusView(
              icon: Icons.search_off_rounded,
              title: 'No music found',
              message: 'Try searching for another artist or song.',
            );

          case MusicStatus.error:
            return MusicStatusView(
              icon: Icons.cloud_off_rounded,
              title: 'Something went wrong',
              message: state.errorMessage ?? 'An unexpected error occurred.',
              actionLabel: 'Try Again',
              onAction: context.read<MusicCubit>().retry,
            );
        }
      },
    );
  }
}
