import 'direction.dart';
import 'maze_position.dart';

class MazeCell {
  final MazePosition position;
  final bool topWall;
  final bool bottomWall;
  final bool leftWall;
  final bool rightWall;
  final bool isTrap;

  const MazeCell({
    required this.position,
    this.topWall = true,
    this.bottomWall = true,
    this.leftWall = true,
    this.rightWall = true,
    this.isTrap = false,
  });

  MazeCell copyWith({
    MazePosition? position,
    bool? topWall,
    bool? bottomWall,
    bool? leftWall,
    bool? rightWall,
    bool? isTrap,
  }) {
    return MazeCell(
      position: position ?? this.position,
      topWall: topWall ?? this.topWall,
      bottomWall: bottomWall ?? this.bottomWall,
      leftWall: leftWall ?? this.leftWall,
      rightWall: rightWall ?? this.rightWall,
      isTrap: isTrap ?? this.isTrap,
    );
  }

  bool hasWall(Direction direction) {
    switch (direction) {
      case Direction.UP:
        return topWall;
      case Direction.DOWN:
        return bottomWall;
      case Direction.LEFT:
        return leftWall;
      case Direction.RIGHT:
        return rightWall;
    }
  }

  MazeCell removeWall(Direction direction) {
    switch (direction) {
      case Direction.UP:
        return copyWith(topWall: false);
      case Direction.DOWN:
        return copyWith(bottomWall: false);
      case Direction.LEFT:
        return copyWith(leftWall: false);
      case Direction.RIGHT:
        return copyWith(rightWall: false);
    }
  }
}