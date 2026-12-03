import 'package:flutter/material.dart';

import '../models/maze_cell.dart';

class MazeCellWidget extends StatelessWidget {
  final MazeCell cell;
  final bool isExit;

  const MazeCellWidget({super.key, required this.cell, required this.isExit});

  @override
  Widget build(BuildContext context) {
    const wall = BorderSide(color: Color(0xFF968095), width: 2);

    final backgroundColor = isExit
        ? const Color(0xFF245D40)
        : cell.isTrap
        ? const Color(0xFF50202A)
        : const Color(0xFF332B38);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          top: cell.topWall ? wall : BorderSide.none,
          bottom: cell.bottomWall ? wall : BorderSide.none,
          left: cell.leftWall ? wall : BorderSide.none,
          right: cell.rightWall ? wall : BorderSide.none,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = constraints.maxWidth * 0.55;

          return Center(
            child: isExit
                ? Icon(
                    Icons.exit_to_app,
                    color: Colors.greenAccent,
                    size: iconSize,
                  )
                : cell.isTrap
                ? Icon(Icons.dangerous, color: Colors.redAccent, size: iconSize)
                : null,
          );
        },
      ),
    );
  }
}
