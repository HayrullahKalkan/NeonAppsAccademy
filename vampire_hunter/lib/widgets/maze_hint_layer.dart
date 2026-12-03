import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';
import '../models/maze_position.dart';

class MazeHintLayer extends StatelessWidget {
  final double cellWidth;
  final double cellHeight;

  const MazeHintLayer({
    super.key,
    required this.cellWidth,
    required this.cellHeight,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MazeCubit, MazeState, MazePosition?>(
      selector: (state) => state.hintPosition,
      builder: (context, position) {
        return IgnorePointer(
          child: Stack(
            children: [
              if (position != null)
                Positioned(
                  left: position.column * cellWidth,
                  top: position.row * cellHeight,
                  width: cellWidth,
                  height: cellHeight,
                  child: Center(
                    child: Container(
                      width: cellWidth * 0.85,
                      height: cellHeight * 0.85,
                      decoration: BoxDecoration(
                        color: const Color(0x66806A2B),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: Colors.amber, width: 2),
                      ),
                      child: Icon(
                        Icons.lightbulb,
                        color: Colors.amberAccent,
                        size: cellWidth * 0.45,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
