import '../data/level_data.dart';
import '../models/direction.dart';
import '../models/game_status.dart';
import '../models/maze_cell.dart';
import '../models/maze_level.dart';
import '../models/maze_position.dart';

class MazeState {
  final MazeLevel level;
  final List<List<MazeCell>> grid;
  final MazePosition currentPosition;
  final MazePosition exitPosition;
  final GameStatus gameStatus;
  final Set<MazePosition> explored;
  final List<Direction> correctPath;

  final int currentStep;
  final int moves;
  final int hintsUsed;
  final int optimalMoves;
  final int unlockedLevel;
  final int elapsedSeconds;

  final MazePosition? hintPosition;
  final Direction? lastDirection;
  final String message;

  MazeState({
    required this.level,
    required this.grid,
    required this.currentPosition,
    required this.exitPosition,
    required this.gameStatus,
    required this.explored,
    required this.correctPath,
    required this.currentStep,
    required this.moves,
    required this.hintsUsed,
    required this.optimalMoves,
    required this.unlockedLevel,
    required this.elapsedSeconds,
    this.hintPosition,
    this.lastDirection,
    this.message = '',
  });

  factory MazeState.initial({int unlockedLevel = 1}) {
    return MazeState(
      level: mazeLevels.first,
      grid: const [],
      currentPosition: const MazePosition(row: 2, column: 0),
      exitPosition: const MazePosition(row: 1, column: 0),
      gameStatus: GameStatus.INITIAL,
      explored: const {},
      correctPath: const [
        Direction.UP,
        Direction.RIGHT,
        Direction.RIGHT,
        Direction.DOWN,
        Direction.LEFT,
        Direction.UP,
        Direction.LEFT,
      ],
      currentStep: 0,
      moves: 0,
      hintsUsed: 0,
      optimalMoves: 7,
      unlockedLevel: unlockedLevel,
      elapsedSeconds: 0,
    );
  }

  int get remainingHints => level.hintLimit - hintsUsed;

  int get stars {
    if (gameStatus != GameStatus.WON) return 0;

    if (hintsUsed == 0 && moves == optimalMoves) {
      return 3;
    }

    if (moves <= optimalMoves * 2 && hintsUsed <= 1) {
      return 2;
    }

    return 1;
  }

  MazeState copyWith({
    MazeLevel? level,
    List<List<MazeCell>>? grid,
    MazePosition? currentPosition,
    MazePosition? exitPosition,
    GameStatus? gameStatus,
    Set<MazePosition>? explored,
    List<Direction>? correctPath,
    int? currentStep,
    int? moves,
    int? hintsUsed,
    int? optimalMoves,
    int? unlockedLevel,
    int? elapsedSeconds,
    MazePosition? hintPosition,
    Direction? lastDirection,
    String? message,
    bool clearHint = false,
    bool clearDirection = false,
  }) {
    return MazeState(
      level: level ?? this.level,
      grid: grid ?? this.grid,
      currentPosition: currentPosition ?? this.currentPosition,
      exitPosition: exitPosition ?? this.exitPosition,
      gameStatus: gameStatus ?? this.gameStatus,
      explored: explored ?? this.explored,
      correctPath: correctPath ?? this.correctPath,
      currentStep: currentStep ?? this.currentStep,
      moves: moves ?? this.moves,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      optimalMoves: optimalMoves ?? this.optimalMoves,
      unlockedLevel: unlockedLevel ?? this.unlockedLevel,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      hintPosition: clearHint ? null : hintPosition ?? this.hintPosition,
      lastDirection: clearDirection
          ? null
          : lastDirection ?? this.lastDirection,
      message: message ?? this.message,
    );
  }
}
