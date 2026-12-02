import 'package:vampire_hunter/models/direction.dart';
import 'package:vampire_hunter/models/game_status.dart';
import 'package:vampire_hunter/models/maze_position.dart';

class MazeState {
  final int level;
  final MazePosition currentPosition;
  final int currentStep;
  final List<Direction> correctPath;
  final GameStatus gameStatus;

  MazeState({
    required this.level,
    required this.currentPosition,
    required this.currentStep,
    required this.correctPath,
    required this.gameStatus,
  });

  factory MazeState.initial() {
    return MazeState(
      level: 1,
      currentPosition: MazePosition(row: 2, column: 0),
      currentStep: 0,
      correctPath: const [
        Direction.UP,
        Direction.RIGHT,
        Direction.RIGHT,
        Direction.DOWN,
        Direction.LEFT,
        Direction.UP,
        Direction.LEFT,
      ],
      gameStatus: GameStatus.INITIAL,
    );
  }

  MazeState copyWith({
    int? level,
    MazePosition? currentPosition,
    int? currentStep,
    List<Direction>? correctPath,
    GameStatus? gameStatus,
  }) {
    return MazeState(
      level: level ?? this.level,
      currentPosition: currentPosition ?? this.currentPosition,
      currentStep: currentStep ?? this.currentStep,
      correctPath: correctPath ?? this.correctPath,
      gameStatus: gameStatus ?? this.gameStatus,
    );
  }
}
