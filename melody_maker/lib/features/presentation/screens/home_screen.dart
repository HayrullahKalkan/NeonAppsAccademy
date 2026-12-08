import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/core/theme/app_theme.dart';
import 'package:melody_maker/features/presentation/cubit/music_cubit.dart';
import 'package:melody_maker/features/presentation/screens/favorites_screen.dart';
import 'package:melody_maker/features/presentation/widgets/music_search_bar.dart';
import 'package:melody_maker/features/presentation/widgets/music_results.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MelodyMaker',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(
              Icons.favorite_border_rounded,
              color: AppTheme.primary,
            ),

            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        top: false,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Discover Music',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Find your next favorite song.',
                    style: TextStyle(color: AppTheme.secondaryText),
                  ),

                  const SizedBox(height: 24),

                  MusicSearchBar(
                    onChanged: context.read<MusicCubit>().searchChanged,
                  ),
                ],
              ),
            ),

            const Expanded(child: MusicResults()),
          ],
        ),
      ),
    );
  }
}
