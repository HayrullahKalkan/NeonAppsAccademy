import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/core/theme/app_theme.dart';
import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/presentation/cubit/music_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/music_state.dart';

class FavoriteButton extends StatelessWidget {
  final Music music;

  const FavoriteButton({super.key, required this.music});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MusicCubit, MusicState, bool>(
      selector: (state) => state.isFavorite(music.id),

      builder: (context, isFavorite) {
        return IconButton(
          tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',

          onPressed: () {
            context.read<MusicCubit>().toggleFavorite(music);
          },

          icon: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,

            color: isFavorite ? AppTheme.primary : AppTheme.secondaryText,
          ),
        );
      },
    );
  }
}
