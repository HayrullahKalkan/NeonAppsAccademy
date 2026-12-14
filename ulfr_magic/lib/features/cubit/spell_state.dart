import 'package:equatable/equatable.dart';

class SpellState extends Equatable {
  final bool isVisible;
  final double rotation;
  final double verticalOffset;
  final double scale;

  const SpellState({
    required this.isVisible,
    required this.rotation,
    required this.verticalOffset,
    required this.scale,
  });

  const SpellState.initial()
    : isVisible = true,
      rotation = 0.0,
      verticalOffset = 0.0,
      scale = 1.0;

  double get opacity => isVisible ? 1.0 : 0.0;

  SpellState copyWith({
    bool? isVisible,
    double? rotation,
    double? verticalOffset,
    double? scale,
  }) {
    return SpellState(
      isVisible: isVisible ?? this.isVisible,
      rotation: rotation ?? this.rotation,
      verticalOffset: verticalOffset ?? this.verticalOffset,
      scale: scale ?? this.scale,
    );
  }

  @override
  List<Object> get props => [isVisible, rotation, verticalOffset, scale];
}
