import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vampire_hunter/cubit/maze_state.dart';
import 'package:vampire_hunter/models/direction.dart';
import 'package:vampire_hunter/models/game_status.dart';
import 'package:vampire_hunter/models/maze_position.dart';

class MazeCubit extends Cubit<MazeState> {
  MazeCubit() : super(MazeState.initial());

  void startGame() {
    if (state.gameStatus != GameStatus.INITIAL) return;

    emit(state.copyWith(gameStatus: GameStatus.PLAYING));
  }

  void restartGame() {
    emit(MazeState.initial().copyWith(gameStatus: GameStatus.PLAYING));
  }

  void move(Direction direction) {
    if (state.gameStatus != GameStatus.PLAYING) return;

    if (state.currentStep >= state.correctPath.length) return;

    Direction expectedDirection = state.correctPath[state.currentStep];

    if (direction != expectedDirection) {
      emit(state.copyWith(gameStatus: GameStatus.LOST));
      return;
    }

    int newRow = state.currentPosition.row;
    int newColumn = state.currentPosition.column;

    switch (direction) {
      case Direction.UP:
        newRow--;
        break;

      case Direction.DOWN:
        newRow++;
        break;

      case Direction.LEFT:
        newColumn--;
        break;

      case Direction.RIGHT:
        newColumn++;
        break;
    }

    int newStep = state.currentStep + 1;

    GameStatus newStatus = newStep == state.correctPath.length
        ? GameStatus.WON
        : GameStatus.PLAYING;

    emit(
      state.copyWith(
        currentPosition: MazePosition(row: newRow, column: newColumn),
        currentStep: newStep,
        gameStatus: newStatus,
      ),
    );
  }
}
