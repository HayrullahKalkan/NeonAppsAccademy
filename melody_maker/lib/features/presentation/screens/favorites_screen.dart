import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/presentation/cubit/music_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/music_state.dart';
import 'package:melody_maker/features/presentation/widgets/music_list.dart';
import 'package:melody_maker/features/presentation/widgets/music_status_view.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),

      body: SafeArea(
        top: false,

        child: BlocSelector<MusicCubit, MusicState, List<Music>>(
          selector: (state) => state.favorites,

          builder: (context, favorites) {
            if (favorites.isEmpty) {
              return const MusicStatusView(
                icon: Icons.favorite_border_rounded,
                title: 'No favorites yet',
                message: 'Save your favorite songs and find them here.',
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),

                  child: Text(
                    'Liked songs (${favorites.length})',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),

                Expanded(child: MusicList(tracks: favorites)),
              ],
            );
          },
        ),
      ),
    );
  }
}
