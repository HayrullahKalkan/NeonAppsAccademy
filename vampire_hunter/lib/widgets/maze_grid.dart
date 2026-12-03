import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';
import '../models/maze_cell.dart';
import '../models/maze_position.dart';
import 'maze_cell_widget.dart';

typedef GridData = ({
  List<List<MazeCell>> grid,
  MazePosition exitPosition,
  bool isTraining,
});

class MazeGrid extends StatelessWidget {
  final int rows;
  final int columns;

  const MazeGrid({super.key, required this.rows, required this.columns});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MazeCubit, MazeState, GridData>(
      selector: (state) => (
        grid: state.grid,
        exitPosition: state.exitPosition,
        isTraining: state.level.isTraining,
      ),
      builder: (context, data) {
        if (data.grid.isEmpty) {
          return const SizedBox.shrink();
        }

        return RepaintBoundary(
          child: GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rows * columns,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
            ),
            itemBuilder: (context, index) {
              final row = index ~/ columns;
              final column = index % columns;

              final cell = data.grid[row][column];

              return MazeCellWidget(
                cell: cell,
                isExit: !data.isTraining && cell.position == data.exitPosition,
              );
            },
          ),
        );
      },
    );
  }
}
