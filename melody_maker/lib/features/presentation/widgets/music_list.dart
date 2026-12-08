import 'package:flutter/material.dart';

import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/presentation/widgets/music_card.dart';

class MusicList extends StatelessWidget {
  final List<Music> tracks;

  const MusicList({super.key, required this.tracks});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),

      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

      itemCount: tracks.length,

      separatorBuilder: (_, _) {
        return const SizedBox(height: 12);
      },

      itemBuilder: (context, index) {
        final music = tracks[index];

        return MusicCard(key: ValueKey(music.id), music: music, tracks: tracks);
      },
    );
  }
}
