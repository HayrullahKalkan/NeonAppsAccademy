import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vampire_hunter/cubit/maze_cubit.dart';
import 'package:vampire_hunter/models/direction.dart';
import 'package:vampire_hunter/widgets/direction_button.dart';

class DirectionControls extends StatelessWidget {
  final bool enabled;

  const DirectionControls({super.key, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MazeCubit>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DirectionButton(
          icon: Icons.keyboard_arrow_up,
          onPressed: enabled ? () => cubit.move(Direction.UP) : null,
        ),

        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DirectionButton(
              icon: Icons.keyboard_arrow_left,
              onPressed: enabled ? () => cubit.move(Direction.LEFT) : null,
            ),

            const SizedBox(width: 10),

            DirectionButton(
              icon: Icons.keyboard_arrow_down,
              onPressed: enabled ? () => cubit.move(Direction.DOWN) : null,
            ),

            const SizedBox(width: 10),

            DirectionButton(
              icon: Icons.keyboard_arrow_right,
              onPressed: enabled ? () => cubit.move(Direction.RIGHT) : null,
            ),
          ],
        ),
      ],
    );
  }
}
