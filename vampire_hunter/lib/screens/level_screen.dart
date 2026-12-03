import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';
import '../data/level_data.dart';
import '../widgets/player_avatar.dart';
import 'maze_screen.dart';

class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Level'), centerTitle: true),
      body: SafeArea(
        child: BlocBuilder<MazeCubit, MazeState>(
          builder: (context, state) {
            return Column(
              children: [
                const SizedBox(height: 16),
                const PlayerAvatar(size: 76, useHero: true),
                const SizedBox(height: 12),
                Text(
                  'Unlocked levels: '
                  '${state.unlockedLevel}/${mazeLevels.length}',
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: mazeLevels.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final level = mazeLevels[index];

                      final isLocked = level.id > state.unlockedLevel;

                      final isCompleted = level.id < state.unlockedLevel;

                      return Card(
                        color: const Color(0xFF2B2230),
                        child: ListTile(
                          enabled: !isLocked,
                          contentPadding: const EdgeInsets.all(14),
                          leading: CircleAvatar(
                            backgroundColor: isLocked
                                ? Colors.white12
                                : const Color(0xFF702B40),
                            child: Text('${level.id}'),
                          ),
                          title: Text(
                            level.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${level.rows} × ${level.columns}'
                            '\n${level.description}',
                          ),
                          trailing: Icon(
                            isLocked
                                ? Icons.lock_outline
                                : isCompleted
                                ? Icons.check_circle
                                : Icons.play_arrow,
                            color: isCompleted
                                ? Colors.greenAccent
                                : Colors.grey,
                          ),
                          onTap: isLocked
                              ? null
                              : () async {
                                  final cubit = context.read<MazeCubit>();

                                  cubit.startLevel(level.id);

                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const MazeScreen(),
                                    ),
                                  );

                                  if (!cubit.isClosed) {
                                    cubit.leaveGame();
                                  }
                                },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
