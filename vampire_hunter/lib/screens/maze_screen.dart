import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';

import '../models/direction.dart';
import '../models/game_status.dart';

import '../widgets/direction_controls.dart';
import '../widgets/game_stats.dart';
import '../widgets/maze_board.dart';
import '../widgets/player_avatar.dart';

import 'result_screen.dart';

class MazeScreen extends StatefulWidget {
  const MazeScreen({super.key});

  @override
  State<MazeScreen> createState() => _MazeScreenState();
}

class _MazeScreenState extends State<MazeScreen> {
  final ValueNotifier<bool> _animating = ValueNotifier(false);

  bool _showingResult = false;

  // OYUNCU HAREKETİ

  void _move(Direction direction) {
    if (_animating.value || _showingResult) {
      return;
    }

    final cubit = context.read<MazeCubit>();

    if (cubit.state.gameStatus != GameStatus.PLAYING) {
      return;
    }

    final previousPosition = cubit.state.currentPosition;

    // Animasyon bitene kadar butonları kilitle.
    _animating.value = true;

    cubit.move(direction);

    final newPosition = cubit.state.currentPosition;

    // Duvara çarptıysa veya konum değişmediyse
    // animasyon çalışmayacak.
    if (previousPosition == newPosition) {
      _animating.value = false;
    }
  }

  // ANİMASYON TAMAMLANDIĞINDA

  void _onAnimationCompleted() {
    if (!mounted || !_animating.value) return;

    _animating.value = false;

    final state = context.read<MazeCubit>().state;

    if (state.gameStatus == GameStatus.WON ||
        state.gameStatus == GameStatus.LOST) {
      _showResult(state);
    }
  }

  // SONUÇ EKRANI

  Future<void> _showResult(MazeState state) async {
    if (_showingResult || !mounted) return;

    _showingResult = true;

    final cubit = context.read<MazeCubit>();

    final action = await Navigator.push<ResultAction>(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(state: state)),
    );

    if (!mounted) return;

    _showingResult = false;

    switch (action) {
      case ResultAction.restart:
        cubit.restartGame();
        break;

      case ResultAction.next:
        cubit.nextLevel();
        break;

      case ResultAction.levels:
      case null:
        Navigator.pop(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MazeCubit, MazeState>(
      listenWhen: (previous, current) {
        return previous.gameStatus != current.gameStatus;
      },

      listener: (context, state) {
        final isFinished =
            state.gameStatus == GameStatus.WON ||
            state.gameStatus == GameStatus.LOST;

        if (!isFinished) return;

        // Avatar hareket ediyorsa sonuç ekranını
        // animasyon tamamlandığında açacağız.
        if (_animating.value) return;

        _showResult(state);
      },

      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,

          title: BlocSelector<MazeCubit, MazeState, int>(
            selector: (state) => state.level.id,
            builder: (context, levelId) {
              return Text('Level $levelId');
            },
          ),

          actions: [_buildRestartButton()],
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Column(
                  children: [
                    const _LevelHeader(),

                    const SizedBox(height: 16),

                    const GameStats(),

                    const SizedBox(height: 16),

                    const _TrainingGuide(),

                    const SizedBox(height: 12),

                    MazeBoard(onAnimationCompleted: _onAnimationCompleted),

                    const SizedBox(height: 16),

                    const _GameMessage(),

                    const SizedBox(height: 20),

                    _buildDirectionControls(),

                    const SizedBox(height: 16),

                    _buildHintButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // RESTART BUTONU

  Widget _buildRestartButton() {
    return BlocSelector<MazeCubit, MazeState, GameStatus>(
      selector: (state) => state.gameStatus,
      builder: (context, status) {
        return ValueListenableBuilder<bool>(
          valueListenable: _animating,
          builder: (context, animating, child) {
            return IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: !animating && status == GameStatus.PLAYING
                  ? () {
                      context.read<MazeCubit>().restartGame();
                    }
                  : null,
            );
          },
        );
      },
    );
  }

  // YÖN BUTONLARI

  Widget _buildDirectionControls() {
    return BlocSelector<MazeCubit, MazeState, GameStatus>(
      selector: (state) => state.gameStatus,
      builder: (context, status) {
        return ValueListenableBuilder<bool>(
          valueListenable: _animating,
          builder: (context, animating, child) {
            return DirectionControls(
              enabled: !animating && status == GameStatus.PLAYING,
              onMove: _move,
            );
          },
        );
      },
    );
  }

  // BFS İPUCU BUTONU

  Widget _buildHintButton() {
    return BlocSelector<
      MazeCubit,
      MazeState,
      ({bool training, bool playing, bool hasHint, int remaining})
    >(
      selector: (state) => (
        training: state.level.isTraining,
        playing: state.gameStatus == GameStatus.PLAYING,
        hasHint: state.hintPosition != null,
        remaining: state.remainingHints,
      ),
      builder: (context, data) {
        if (data.training) {
          return const SizedBox.shrink();
        }

        return ValueListenableBuilder<bool>(
          valueListenable: _animating,
          builder: (context, animating, child) {
            return OutlinedButton.icon(
              onPressed:
                  !animating &&
                      data.playing &&
                      !data.hasHint &&
                      data.remaining > 0
                  ? () {
                      context.read<MazeCubit>().showHint();
                    }
                  : null,
              icon: const Icon(Icons.lightbulb_outline),
              label: Text('Hint (${data.remaining})'),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _animating.dispose();
    super.dispose();
  }
}

// LEVEL BAŞLIĞI

class _LevelHeader extends StatelessWidget {
  const _LevelHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const PlayerAvatar(size: 44, useHero: true),
        const SizedBox(width: 12),
        Flexible(
          child: BlocSelector<MazeCubit, MazeState, String>(
            selector: (state) => state.level.name,
            builder: (context, name) {
              return Text(
                name,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// EĞİTİM LEVELİ REHBERİ

class _TrainingGuide extends StatelessWidget {
  const _TrainingGuide();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      MazeCubit,
      MazeState,
      ({bool isTraining, int step, List<Direction> path, GameStatus status})
    >(
      selector: (state) => (
        isTraining: state.level.isTraining,
        step: state.currentStep,
        path: state.correctPath,
        status: state.gameStatus,
      ),
      builder: (context, data) {
        if (!data.isTraining) {
          return const SizedBox.shrink();
        }

        final completed = data.step >= data.path.length;

        return Column(
          children: [
            LinearProgressIndicator(
              value: data.path.isEmpty ? 0.0 : data.step / data.path.length,
              color: Colors.redAccent,
              backgroundColor: Colors.white12,
            ),

            const SizedBox(height: 12),

            Text('${data.step} / ${data.path.length}'),

            if (!completed && data.status == GameStatus.PLAYING)
              Text(
                'Next direction: '
                '${data.path[data.step].arrow}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
          ],
        );
      },
    );
  }
}

// OYUN MESAJI

class _GameMessage extends StatelessWidget {
  const _GameMessage();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MazeCubit, MazeState, String>(
      selector: (state) => state.message,
      builder: (context, message) {
        return Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        );
      },
    );
  }
}
