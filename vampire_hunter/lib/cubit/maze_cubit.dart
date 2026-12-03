import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../algorithms/maze_generator.dart';
import '../algorithms/maze_solver.dart';
import '../data/level_data.dart';
import '../models/direction.dart';
import '../models/game_status.dart';
import '../models/maze_cell.dart';
import '../models/maze_level.dart';
import '../models/maze_position.dart';
import 'maze_state.dart';

class MazeCubit extends Cubit<MazeState> {
  final SharedPreferences preferences;
  final MazeGenerator _generator = MazeGenerator();

  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();

  MazeCubit(this.preferences)
    : super(
        MazeState.initial(
          unlockedLevel: (preferences.getInt('unlockedLevel') ?? 1)
              .clamp(1, mazeLevels.length)
              .toInt(),
        ),
      );

  // LEVEL BAŞLATMA

  void startLevel(int levelId) {
    if (levelId < 1 ||
        levelId > mazeLevels.length ||
        levelId > state.unlockedLevel) {
      return;
    }

    final level = mazeLevels[levelId - 1];

    _stopTimer();

    if (level.isTraining) {
      _startTraining(level);
    } else {
      _startRandomMaze(level);
    }

    _startTimer();
  }

  // EĞİTİM LEVELİ

  void _startTraining(MazeLevel level) {
    const start = MazePosition(row: 2, column: 0);

    emit(
      MazeState.initial(unlockedLevel: state.unlockedLevel).copyWith(
        level: level,
        grid: _createTrainingGrid(level),
        gameStatus: GameStatus.PLAYING,
        explored: {start},
        message: 'Follow the direction shown above.',
      ),
    );
  }

  List<List<MazeCell>> _createTrainingGrid(MazeLevel level) {
    final grid = List.generate(
      level.rows,
      (row) => List.generate(
        level.columns,
        (column) => MazeCell(
          position: MazePosition(row: row, column: column),
        ),
      ),
    );

    var current = const MazePosition(row: 2, column: 0);

    final path = MazeState.initial().correctPath;

    for (final direction in path) {
      final next = current.move(direction);

      grid[current.row][current.column] = grid[current.row][current.column]
          .removeWall(direction);

      grid[next.row][next.column] = grid[next.row][next.column].removeWall(
        direction.opposite,
      );

      current = next;
    }

    return List.unmodifiable(
      grid.map((row) => List<MazeCell>.unmodifiable(row)),
    );
  }

  Set<MazePosition> _mergeExplored(Set<MazePosition> visible) {
    if (state.explored.containsAll(visible)) {
      return state.explored;
    }

    return Set<MazePosition>.unmodifiable({...state.explored, ...visible});
  }

  // RASTGELE LABİRENT

  void _startRandomMaze(MazeLevel level) {
    final grid = _generator.generate(level);

    const start = MazePosition(row: 0, column: 0);

    final end = MazePosition(row: level.rows - 1, column: level.columns - 1);

    final solution = MazeSolver.solve(grid: grid, start: start, end: end);

    emit(
      MazeState.initial(unlockedLevel: state.unlockedLevel).copyWith(
        level: level,
        grid: grid,
        currentPosition: start,
        exitPosition: end,
        explored: _visibleCells(grid, start),
        correctPath: const [],
        optimalMoves: solution.length - 1,
        gameStatus: GameStatus.PLAYING,
        message: 'Find the exit!',
      ),
    );
  }

  // OYUNCU HAREKETİ

  void move(Direction direction) {
    if (state.gameStatus != GameStatus.PLAYING) {
      return;
    }

    if (state.level.isTraining) {
      _moveTraining(direction);
    } else {
      _moveRandomMaze(direction);
    }
  }

  // LEVEL 1 HAREKET MANTIĞI

  void _moveTraining(Direction direction) {
    if (state.currentStep >= state.correctPath.length) {
      return;
    }

    final expectedDirection = state.correctPath[state.currentStep];

    if (direction != expectedDirection) {
      _finishGame(
        state.copyWith(
          gameStatus: GameStatus.LOST,
          lastDirection: direction,
          message: "You're trapped, try again!",
        ),
      );
      return;
    }

    final nextPosition = state.currentPosition.move(direction);

    final nextStep = state.currentStep + 1;

    final isWon = nextStep == state.correctPath.length;

    final nextState = state.copyWith(
      currentPosition: nextPosition,
      currentStep: nextStep,
      moves: state.moves + 1,
      lastDirection: direction,
      explored: Set.unmodifiable({...state.explored, nextPosition}),
      gameStatus: isWon ? GameStatus.WON : GameStatus.PLAYING,
      message: isWon
          ? 'Congratulations, you did it!'
          : 'Follow the next direction.',
    );

    if (isWon) {
      _finishGame(nextState);
    } else {
      emit(nextState);
    }
  }

  // GERÇEK LABİRENT HAREKET MANTIĞI

  void _moveRandomMaze(Direction direction) {
    final current = state.currentPosition;

    final cell = state.grid[current.row][current.column];

    final nextPosition = current.move(direction);

    if (cell.hasWall(direction) || !_isInside(state.grid, nextPosition)) {
      emit(state.copyWith(message: 'There is a wall!'));
      return;
    }

    final nextCell = state.grid[nextPosition.row][nextPosition.column];

    if (nextCell.hasWall(direction.opposite)) {
      return;
    }

    final isLost = nextCell.isTrap;
    final isWon = !isLost && nextPosition == state.exitPosition;

    final nextState = state.copyWith(
      currentPosition: nextPosition,
      moves: state.moves + 1,
      lastDirection: direction,
      explored: _mergeExplored(_visibleCells(state.grid, nextPosition)),
      clearHint: true,
      gameStatus: isLost
          ? GameStatus.LOST
          : isWon
          ? GameStatus.WON
          : GameStatus.PLAYING,
      message: isLost
          ? "You're trapped, try again!"
          : isWon
          ? 'Congratulations, you did it!'
          : 'Find the exit!',
    );

    if (isLost || isWon) {
      _finishGame(nextState);
    } else {
      emit(nextState);
    }
  }

  // KEŞİF VE KARANLIK MOD

  Set<MazePosition> _visibleCells(
    List<List<MazeCell>> grid,
    MazePosition position,
  ) {
    final visible = <MazePosition>{position};

    final cell = grid[position.row][position.column];

    for (final direction in Direction.values) {
      final next = position.move(direction);

      if (!cell.hasWall(direction) && _isInside(grid, next)) {
        visible.add(next);
      }
    }

    return Set.unmodifiable(visible);
  }

  bool _isInside(List<List<MazeCell>> grid, MazePosition position) {
    return position.row >= 0 &&
        position.row < grid.length &&
        position.column >= 0 &&
        position.column < grid[position.row].length;
  }

  // BFS İPUCU

  void showHint() {
    if (state.gameStatus != GameStatus.PLAYING ||
        state.level.isTraining ||
        state.remainingHints <= 0 ||
        state.hintPosition != null) {
      return;
    }

    final path = MazeSolver.solve(
      grid: state.grid,
      start: state.currentPosition,
      end: state.exitPosition,
    );

    if (path.length < 2) return;

    emit(
      state.copyWith(
        hintPosition: path[1],
        hintsUsed: state.hintsUsed + 1,
        message: 'Follow the golden cell.',
      ),
    );
  }

  // OYUNU BİTİRME

  void _finishGame(MazeState nextState) {
    _stopTimer();

    int unlocked = nextState.unlockedLevel;

    if (nextState.gameStatus == GameStatus.WON &&
        nextState.level.id == unlocked &&
        unlocked < mazeLevels.length) {
      unlocked++;
    }

    emit(
      nextState.copyWith(
        unlockedLevel: unlocked,
        elapsedSeconds: _stopwatch.elapsed.inSeconds,
      ),
    );

    unawaited(_saveProgress(unlocked));
  }

  Future<void> _saveProgress(int unlocked) async {
    try {
      final saved = preferences.getInt('unlockedLevel') ?? 1;

      if (unlocked > saved) {
        final success = await preferences.setInt('unlockedLevel', unlocked);

        if (!success) {
          addError(StateError('Level progress could not be saved.'));
        }
      }
    } catch (error, stackTrace) {
      if (!isClosed) {
        addError(error, stackTrace);
      }
    }
  }

  // AYNI LABİRENTİ YENİDEN OYNAMA

  void restartGame() {
    if (state.grid.isEmpty) return;

    _stopTimer();

    if (state.level.isTraining) {
      _startTraining(state.level);
    } else {
      const start = MazePosition(row: 0, column: 0);

      emit(
        state.copyWith(
          currentPosition: start,
          currentStep: 0,
          moves: 0,
          hintsUsed: 0,
          elapsedSeconds: 0,
          explored: _visibleCells(state.grid, start),
          clearHint: true,
          clearDirection: true,
          gameStatus: GameStatus.PLAYING,
          message: 'Find the exit!',
        ),
      );
    }

    _startTimer();
  }

  // SONRAKİ LEVEL

  void nextLevel() {
    if (state.gameStatus != GameStatus.WON) {
      return;
    }

    final nextId = state.level.id + 1;

    if (nextId <= mazeLevels.length) {
      startLevel(nextId);
    }
  }

  void leaveGame() {
    _stopTimer();

    emit(
      state.copyWith(
        gameStatus: GameStatus.INITIAL,
        clearHint: true,
        clearDirection: true,
      ),
    );
  }

  // ZAMAN SAYACI

  void _startTimer() {
    _timer?.cancel();

    _stopwatch
      ..reset()
      ..start();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.gameStatus == GameStatus.PLAYING) {
        emit(state.copyWith(elapsedSeconds: _stopwatch.elapsed.inSeconds));
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
