import 'package:flutter/material.dart';
import 'package:vampire_hunter/models/maze_position.dart';
import 'package:vampire_hunter/widgets/player_avatar.dart';

class MazeBoard extends StatelessWidget {
  final int rows;
  final int columns;
  final MazePosition playerPosition;

  const MazeBoard({
    super.key,
    required this.rows,
    required this.columns,
    required this.playerPosition,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: columns / rows,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF211A25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF523344)),
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: rows * columns,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 5,
            mainAxisSpacing: 5,
          ),
          itemBuilder: (context, index) {
            final int row = index ~/ columns;
            final int column = index % columns;

            final bool isPlayer =
                row == playerPosition.row && column == playerPosition.column;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isPlayer
                    ? const Color(0xFF702B40)
                    : const Color(0xFF302733),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isPlayer ? Colors.redAccent : const Color(0xFF4C3B4E),
                ),
              ),
              child: Center(
                child: isPlayer
                    ? const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: PlayerAvatar(),
                      )
                    : Text(
                        '$row, $column',
                        style: const TextStyle(
                          color: Colors.white24,
                          fontSize: 12,
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
