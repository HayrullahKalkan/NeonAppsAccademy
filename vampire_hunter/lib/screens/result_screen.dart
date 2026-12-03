import 'package:flutter/material.dart';

import '../cubit/maze_state.dart';
import '../data/level_data.dart';
import '../models/game_status.dart';
import '../widgets/player_avatar.dart';

enum ResultAction { restart, next, levels }

class ResultScreen extends StatelessWidget {
  final MazeState state;

  const ResultScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isWon = state.gameStatus == GameStatus.WON;

    final hasNext = state.level.id < mazeLevels.length;

    final color = isWon ? Colors.amber : Colors.redAccent;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                children: [
                  const PlayerAvatar(size: 100, useHero: true),
                  const SizedBox(height: 24),
                  Icon(
                    isWon ? Icons.emoji_events : Icons.dangerous_outlined,
                    size: 80,
                    color: color,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isWon ? 'VICTORY' : 'GAME OVER',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isWon
                        ? 'Congratulations, you did it!'
                        : "You're trapped, try again!",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 21),
                  ),
                  const SizedBox(height: 20),

                  if (isWon)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (index) => Icon(
                          index < state.stars ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 48,
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _stat('Level', '${state.level.id}'),
                          const Divider(),
                          _stat('Moves', '${state.moves}'),
                          const Divider(),
                          _stat('Optimal moves', '${state.optimalMoves}'),
                          const Divider(),
                          _stat('Hints used', '${state.hintsUsed}'),
                          const Divider(),
                          _stat('Time', '${state.elapsedSeconds}s'),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (isWon && hasNext)
                    _button(
                      'NEXT LEVEL',
                      () => Navigator.pop(context, ResultAction.next),
                    ),

                  if (isWon && !hasNext)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'All levels completed!',
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  _button(
                    isWon ? 'PLAY AGAIN' : 'TRY AGAIN',
                    () => Navigator.pop(context, ResultAction.restart),
                  ),

                  _button(
                    'LEVELS',
                    () => Navigator.pop(context, ResultAction.levels),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _button(String text, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: ElevatedButton(onPressed: onPressed, child: Text(text)),
      ),
    );
  }
}
