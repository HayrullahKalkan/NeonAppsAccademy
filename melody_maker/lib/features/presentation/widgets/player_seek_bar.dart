import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/features/presentation/cubit/player_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/player_state.dart';

class PlayerSeekBar extends StatefulWidget {
  const PlayerSeekBar({super.key});

  @override
  State<PlayerSeekBar> createState() => _PlayerSeekBarState();
}

class _PlayerSeekBarState extends State<PlayerSeekBar> {
  double? _dragValue;
  @override
  

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerCubit, PlayerState>(
      buildWhen: (previous, current) {
        return previous.position != current.position ||
            previous.duration != current.duration ||
            previous.currentMusic != current.currentMusic ||
            previous.isLoading != current.isLoading ||
            previous.errorMessage != current.errorMessage;
      },
      builder: (context, state) {
        final max = state.duration.inMilliseconds.toDouble();

        final value = (_dragValue ??
                state.position.inMilliseconds.toDouble())
            .clamp(0.0, max)
            .toDouble();

        final canSeek = max > 0 &&
            !state.isLoading &&
            state.errorMessage == null;

        return Column(
          children: [
            Slider(
              min: 0,
              max: max > 0 ? max : 1,
              value: value,

              onChanged: canSeek
                  ? (value) {
                      setState(() {
                        _dragValue = value;
                      });
                    }
                  : null,

              onChangeEnd: canSeek
                  ? (value) async {
                      await context.read<PlayerCubit>().seek(
                        Duration(
                          milliseconds: value.toInt(),
                        ),
                      );

                      if (!mounted) return;

                      setState(() {
                        _dragValue = null;
                      });
                    }
                  : null,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(
                      Duration(milliseconds: value.toInt()),
                    ),
                  ),

                  Text(
                    _formatDuration(state.duration),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    return '$minutes:$seconds';
  }
}