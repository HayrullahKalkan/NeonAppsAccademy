import 'dart:collection';

import '../models/direction.dart';
import '../models/maze_cell.dart';
import '../models/maze_position.dart';

class MazeSolver {
  static List<MazePosition> solve({
    required List<List<MazeCell>> grid,
    required MazePosition start,
    required MazePosition end,
  }) {
    final queue = Queue<MazePosition>();
    final visited = <MazePosition>{};
    final parents = <MazePosition, MazePosition>{};

    queue.add(start);
    visited.add(start);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();

      if (current == end) {
        return _buildPath(parents, start, end);
      }

      final cell = grid[current.row][current.column];

      for (final direction in Direction.values) {
        if (cell.hasWall(direction)) {
          continue;
        }

        final next = current.move(direction);

        if (!_isInside(grid, next)) {
          continue;
        }

        if (visited.contains(next)) {
          continue;
        }

        final nextCell = grid[next.row][next.column];

        if (nextCell.isTrap || nextCell.hasWall(direction.opposite)) {
          continue;
        }

        visited.add(next);
        parents[next] = current;
        queue.add(next);
      }
    }

    return [];
  }

  static bool _isInside(List<List<MazeCell>> grid, MazePosition position) {
    return position.row >= 0 &&
        position.row < grid.length &&
        position.column >= 0 &&
        position.column < grid[position.row].length;
  }

  static List<MazePosition> _buildPath(
    Map<MazePosition, MazePosition> parents,
    MazePosition start,
    MazePosition end,
  ) {
    final path = <MazePosition>[end];
    var current = end;

    while (current != start) {
      current = parents[current]!;
      path.add(current);
    }

    return path.reversed.toList();
  }
}
