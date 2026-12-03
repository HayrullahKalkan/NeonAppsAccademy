import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/direction.dart';

class MazeTransitions {
  static const duration = Duration(milliseconds: 300);

  static Curve curveFor(Direction? direction) {
    switch (direction) {
      case Direction.UP:
        return Curves.easeInOutCubic;

      case Direction.RIGHT:
        return Curves.easeInOut;

      case Direction.LEFT:
        return Curves.easeOutQuart;

      case Direction.DOWN:
        return Curves.easeOutCubic;

      default:
        return Curves.linear;
    }
  }

  static Widget buildAvatar({
    required Widget child,
    required double progress,
    required Direction? direction,
  }) {
    final effect = math.sin(progress * math.pi);

    switch (direction) {
      // SLIDE
      case Direction.UP:
        return child;

      // ZOOM SLIDE
      case Direction.RIGHT:
        return Transform.scale(scale: 1 + effect * 0.25, child: child);

      // PUSH tarzı sıkışma efekti
      case Direction.LEFT:
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(
            1 - effect * 0.15,
            1 + effect * 0.08,
            1,
          ),
          child: child,
        );

      // COVER tarzı dikey açılma efekti
      case Direction.DOWN:
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1 - effect * 0.35,
            child: child,
          ),
        );

      default:
        return child;
    }
  }
}
