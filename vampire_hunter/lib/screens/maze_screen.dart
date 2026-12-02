import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vampire_hunter/cubit/maze_cubit.dart';
import 'package:vampire_hunter/cubit/maze_state.dart';
import 'package:vampire_hunter/models/game_status.dart';
import 'package:vampire_hunter/screens/result_screen.dart';
import 'package:vampire_hunter/widgets/direction_controls.dart';
import 'package:vampire_hunter/widgets/maze_board.dart';

class MazeScreen extends StatelessWidget {
  const MazeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<MazeCubit, MazeState>(
      listenWhen: (previous, current) {
        return previous.gameStatus != current.gameStatus;
      },
      listener: (context, state) {
        if (state.gameStatus == GameStatus.WON ||
            state.gameStatus == GameStatus.LOST) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ResultScreen(isWon: state.gameStatus == GameStatus.WON),
            ),
          );
        }
      },
      child: BlocBuilder<MazeCubit, MazeState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Level ${state.level}'),
              centerTitle: true,
              actions: [
                IconButton(
                  onPressed: () {
                    context.read<MazeCubit>().restartGame();
                  },
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Progress'),
                            Text(
                              '${state.currentStep} / '
                              '${state.correctPath.length}',
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        LinearProgressIndicator(
                          value: state.correctPath.isEmpty
                              ? 0.0
                              : state.currentStep / state.correctPath.length,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(10),
                          backgroundColor: Colors.white12,
                          color: Colors.redAccent,
                        ),

                        const SizedBox(height: 24),

                        MazeBoard(
                          rows: 3,
                          columns: 3,
                          playerPosition: state.currentPosition,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'Position: '
                          '(${state.currentPosition.row}, '
                          '${state.currentPosition.column})',
                          style: const TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 32),

                        DirectionControls(
                          enabled: state.gameStatus == GameStatus.PLAYING,
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'Choose your direction carefully.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
