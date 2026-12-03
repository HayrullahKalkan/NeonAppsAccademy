import 'dart:math';

import '../models/direction.dart';
import '../models/maze_cell.dart';
import '../models/maze_level.dart';
import '../models/maze_position.dart';
import 'maze_solver.dart';

class MazeGenerator {
  final Random _random;

  MazeGenerator({Random? random}) : _random = random ?? Random();

  List<List<MazeCell>> generate(MazeLevel level) {
    final grid = List.generate(
      level.rows,
      (row) => List.generate(
        level.columns,
        (column) => MazeCell(
          position: MazePosition(row: row, column: column),
        ),
      ),
    );

    const start = MazePosition(row: 0, column: 0);

    final visited = <MazePosition>{start};
    final stack = <MazePosition>[start];

    while (stack.isNotEmpty) {
      final current = stack.last;

      final availableDirections = Direction.values.where((direction) {
        final next = current.move(direction);

        return _isInside(level, next) && !visited.contains(next);
      }).toList();

      if (availableDirections.isEmpty) {
        stack.removeLast();
        continue;
      }

      final direction =
          availableDirections[_random.nextInt(availableDirections.length)];

      final next = current.move(direction);

      grid[current.row][current.column] = grid[current.row][current.column]
          .removeWall(direction);

      grid[next.row][next.column] = grid[next.row][next.column].removeWall(
        direction.opposite,
      );

      visited.add(next);
      stack.add(next);
    }

    _placeTraps(grid, level);

    return List.unmodifiable(
      grid.map((row) => List<MazeCell>.unmodifiable(row)),
    );
  }

  bool _isInside(MazeLevel level, MazePosition position) {
    return position.row >= 0 &&
        position.row < level.rows &&
        position.column >= 0 &&
        position.column < level.columns;
  }

  void _placeTraps(List<List<MazeCell>> grid, MazeLevel level) {
    if (level.trapCount == 0) return;

    const start = MazePosition(row: 0, column: 0);

    final end = MazePosition(row: level.rows - 1, column: level.columns - 1);

    final safePath = MazeSolver.solve(
      grid: grid,
      start: start,
      end: end,
    ).toSet();

    final candidates = grid.expand((row) => row).where((cell) {
      return !safePath.contains(cell.position);
    }).toList();

    candidates.shuffle(_random);

    final count = min(level.trapCount, candidates.length);

    for (int i = 0; i < count; i++) {
      final position = candidates[i].position;

      grid[position.row][position.column] = grid[position.row][position.column]
          .copyWith(isTrap: true);
    }
  }
}
