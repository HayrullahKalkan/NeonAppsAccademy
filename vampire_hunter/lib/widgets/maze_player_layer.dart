import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/maze_cubit.dart';
import '../cubit/maze_state.dart';
import '../models/direction.dart';
import '../models/maze_cell.dart';
import '../models/maze_position.dart';
import '../utils/maze_transitions.dart';
import 'player_avatar.dart';

typedef PlayerData = ({
  MazePosition position,
  Direction? direction,
  int moves,
  List<List<MazeCell>> grid,
});

class MazePlayerLayer extends StatelessWidget {
  final double cellWidth;
  final double cellHeight;
  final VoidCallback onAnimationCompleted;

  const MazePlayerLayer({
    super.key,
    required this.cellWidth,
    required this.cellHeight,
    required this.onAnimationCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MazeCubit, MazeState, PlayerData>(
      selector: (state) => (
        position: state.currentPosition,
        direction: state.lastDirection,
        moves: state.moves,
        grid: state.grid,
      ),
      builder: (context, data) {
        return _AnimatedPlayer(
          data: data,
          cellWidth: cellWidth,
          cellHeight: cellHeight,
          onAnimationCompleted: onAnimationCompleted,
        );
      },
    );
  }
}

class _AnimatedPlayer extends StatefulWidget {
  final PlayerData data;
  final double cellWidth;
  final double cellHeight;
  final VoidCallback onAnimationCompleted;

  const _AnimatedPlayer({
    required this.data,
    required this.cellWidth,
    required this.cellHeight,
    required this.onAnimationCompleted,
  });

  @override
  State<_AnimatedPlayer> createState() => _AnimatedPlayerState();
}

class _AnimatedPlayerState extends State<_AnimatedPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late Offset _begin;
  late Offset _end;

  Direction? _direction;

  @override
  void initState() {
    super.initState();

    _begin = _toOffset(widget.data.position);
    _end = _begin;

    _controller = AnimationController(
      vsync: this,
      duration: MazeTransitions.duration,
      value: 1,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationCompleted();
      }
    });
  }

  Offset _toOffset(MazePosition position) {
    return Offset(position.column.toDouble(), position.row.toDouble());
  }

  Offset get _currentOffset {
    final progress = MazeTransitions.curveFor(_direction)
        .transform(_controller.value);

    return Offset.lerp(_begin, _end, progress)!;
  }

  @override
  void didUpdateWidget(covariant _AnimatedPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newData = widget.data;
    final oldData = oldWidget.data;

    // Yeni level veya restart.
    if (!identical(newData.grid, oldData.grid) || newData.moves == 0) {
      _controller.stop();

      _begin = _toOffset(newData.position);
      _end = _begin;
      _direction = null;

      _controller.value = 1;
      return;
    }

    // Konum değişmediyse animasyon başlatma.
    if (newData.position == oldData.position) {
      return;
    }

    _begin = _currentOffset;
    _end = _toOffset(newData.position);
    _direction = newData.direction;

    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = widget.cellWidth * 0.65;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,

        // Avatar animasyonun her frame'inde
        // yeniden build edilmesin.
        child: RepaintBoundary(child: PlayerAvatar(size: avatarSize)),

        builder: (context, child) {
          final offset = _currentOffset;

          return Stack(
            children: [
              Positioned(
                left: offset.dx * widget.cellWidth,
                top: offset.dy * widget.cellHeight,
                width: widget.cellWidth,
                height: widget.cellHeight,
                child: Center(
                  child: MazeTransitions.buildAvatar(
                    child: child!,
                    progress: _controller.value,
                    direction: _direction,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
