import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';
import 'maze_grid.dart';
import 'maze_fog_layer.dart';
import 'maze_hint_layer.dart';
import 'maze_player_layer.dart';

typedef BoardData = ({int levelId, int rows, int columns, bool hasGrid});

class MazeBoard extends StatelessWidget {
  final VoidCallback onAnimationCompleted;

  const MazeBoard({super.key, required this.onAnimationCompleted});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MazeCubit, MazeState, BoardData>(
      selector: (state) => (
        levelId: state.level.id,
        rows: state.level.rows,
        columns: state.level.columns,
        hasGrid: state.grid.isNotEmpty,
      ),
      builder: (context, data) {
        if (!data.hasGrid) {
          return const SizedBox.shrink();
        }

        return AspectRatio(
          aspectRatio: data.columns / data.rows,
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: const Color(0xFF100D14),
              border: Border.all(color: const Color(0xFF968095), width: 2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cellWidth = constraints.maxWidth / data.columns;

                final cellHeight = constraints.maxHeight / data.rows;

                return Stack(
                  key: ValueKey(data.levelId),
                  fit: StackFit.expand,
                  children: [
                    MazeGrid(rows: data.rows, columns: data.columns),

                    MazeFogLayer(rows: data.rows, columns: data.columns),

                    MazeHintLayer(cellWidth: cellWidth, cellHeight: cellHeight),

                    MazePlayerLayer(
                      cellWidth: cellWidth,
                      cellHeight: cellHeight,
                      onAnimationCompleted: onAnimationCompleted,
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
