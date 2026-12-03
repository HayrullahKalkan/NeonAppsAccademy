import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';
import '../models/maze_position.dart';

class MazeFogLayer extends StatelessWidget {
  final int rows;
  final int columns;

  const MazeFogLayer({super.key, required this.rows, required this.columns});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MazeCubit, MazeState, Set<MazePosition>?>(
      selector: (state) {
        return state.level.fogEnabled ? state.explored : null;
      },
      builder: (context, explored) {
        if (explored == null) {
          return const SizedBox.shrink();
        }

        return IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: MazeFogPainter(
                rows: rows,
                columns: columns,
                explored: explored,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        );
      },
    );
  }
}

class MazeFogPainter extends CustomPainter {
  final int rows;
  final int columns;
  final Set<MazePosition> explored;

  const MazeFogPainter({
    required this.rows,
    required this.columns,
    required this.explored,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / columns;
    final cellHeight = size.height / rows;

    final paint = Paint()..color = const Color(0xFF100D14);

    for (int row = 0; row < rows; row++) {
      for (int column = 0; column < columns; column++) {
        final position = MazePosition(row: row, column: column);

        if (!explored.contains(position)) {
          canvas.drawRect(
            Rect.fromLTWH(
              column * cellWidth,
              row * cellHeight,
              cellWidth,
              cellHeight,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant MazeFogPainter oldDelegate) {
    return oldDelegate.explored != explored ||
        oldDelegate.rows != rows ||
        oldDelegate.columns != columns;
  }
}
