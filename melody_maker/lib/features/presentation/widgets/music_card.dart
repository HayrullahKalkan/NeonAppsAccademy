import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/core/theme/app_theme.dart';
import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/presentation/cubit/player_cubit.dart';
import 'package:melody_maker/features/presentation/screens/music_detail_screen.dart';
import 'package:melody_maker/features/presentation/widgets/music_cover.dart';
import 'package:melody_maker/features/presentation/widgets/favorite_button.dart';

class MusicCard extends StatelessWidget {
  final Music music;
  final List<Music> tracks;

  const MusicCard({super.key, required this.music, required this.tracks});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

        leading: MusicCover(imageUrl: music.coverUrl, size: 52),

        title: Text(
          music.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),

        subtitle: Text(
          music.artistName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppTheme.secondaryText),
        ),

        trailing: FavoriteButton(music: music),

        onTap: () {
          unawaited(
            context.read<PlayerCubit>().playTrack(music: music, tracks: tracks),
          );

          Navigator.of(context)
              .push(MusicDetailScreen.route(music, tracks: tracks));
        },
      ),
    );
  }
}
