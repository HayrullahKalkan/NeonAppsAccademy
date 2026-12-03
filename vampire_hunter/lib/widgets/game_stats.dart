import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';

class GameStats extends StatelessWidget {
  const GameStats({super.key});

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');

    final remaining = (seconds % 60).toString().padLeft(2, '0');

    return '$minutes:$remaining';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BlocSelector<MazeCubit, MazeState, int>(
            selector: (state) => state.moves,
            builder: (context, moves) {
              return _StatCard(
                icon: Icons.directions_walk,
                title: 'Moves',
                value: '$moves',
              );
            },
          ),
        ),

        Expanded(
          child: BlocSelector<MazeCubit, MazeState, int>(
            selector: (state) => state.elapsedSeconds,
            builder: (context, seconds) {
              return _StatCard(
                icon: Icons.timer_outlined,
                title: 'Time',
                value: _formatTime(seconds),
              );
            },
          ),
        ),

        Expanded(
          child: BlocSelector<MazeCubit, MazeState, int>(
            selector: (state) => state.remainingHints,
            builder: (context, hints) {
              return _StatCard(
                icon: Icons.lightbulb_outline,
                title: 'Hints',
                value: '$hints',
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF2B2230),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          children: [
            Icon(icon, color: Colors.redAccent),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
