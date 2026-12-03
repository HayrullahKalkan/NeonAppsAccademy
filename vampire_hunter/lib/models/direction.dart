enum Direction { UP, DOWN, LEFT, RIGHT }

extension DirectionExtension on Direction {
  int get rowOffset {
    switch (this) {
      case Direction.UP:
        return -1;
      case Direction.DOWN:
        return 1;
      default:
        return 0;
    }
  }

  int get columnOffset {
    switch (this) {
      case Direction.LEFT:
        return -1;
      case Direction.RIGHT:
        return 1;
      default:
        return 0;
    }
  }

  Direction get opposite {
    switch (this) {
      case Direction.UP:
        return Direction.DOWN;
      case Direction.DOWN:
        return Direction.UP;
      case Direction.LEFT:
        return Direction.RIGHT;
      case Direction.RIGHT:
        return Direction.LEFT;
    }
  }

  String get arrow {
    switch (this) {
      case Direction.UP:
        return '↑';
      case Direction.DOWN:
        return '↓';
      case Direction.LEFT:
        return '←';
      case Direction.RIGHT:
        return '→';
    }
  }
}
