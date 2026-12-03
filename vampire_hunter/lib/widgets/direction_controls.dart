import 'package:flutter/material.dart';

import '../models/direction.dart';
import 'direction_button.dart';

class DirectionControls extends StatelessWidget {
  final bool enabled;
  final ValueChanged<Direction> onMove;

  const DirectionControls({
    super.key,
    required this.onMove,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(Icons.keyboard_arrow_up, Direction.UP),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _button(Icons.keyboard_arrow_left, Direction.LEFT),
            const SizedBox(width: 8),
            _button(Icons.keyboard_arrow_down, Direction.DOWN),
            const SizedBox(width: 8),
            _button(Icons.keyboard_arrow_right, Direction.RIGHT),
          ],
        ),
      ],
    );
  }

  Widget _button(IconData icon, Direction direction) {
    return DirectionButton(
      icon: icon,
      onPressed: enabled ? () => onMove(direction) : null,
    );
  }
}
