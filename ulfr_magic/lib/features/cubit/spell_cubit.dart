import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/animation_constants.dart';
import 'spell_state.dart';

class SpellCubit extends Cubit<SpellState> {
  SpellCubit() : super(const SpellState.initial());

  void hide() {
    emit(state.copyWith(isVisible: false));
  }

  void show() {
    emit(state.copyWith(isVisible: true));
  }

  void rotateLeft() {
    emit(
      state.copyWith(
        rotation: state.rotation - AnimationConstants.rotationStep,
      ),
    );
  }

  void rotateRight() {
    emit(
      state.copyWith(
        rotation: state.rotation + AnimationConstants.rotationStep,
      ),
    );
  }

  void moveUp() {
    final offset = state.verticalOffset - AnimationConstants.movementStep;

    emit(
      state.copyWith(
        verticalOffset: offset
            .clamp(
              AnimationConstants.minMovement,
              AnimationConstants.maxMovement,
            )
            .toDouble(),
      ),
    );
  }

  void moveDown() {
    final offset = state.verticalOffset + AnimationConstants.movementStep;

    emit(
      state.copyWith(
        verticalOffset: offset
            .clamp(
              AnimationConstants.minMovement,
              AnimationConstants.maxMovement,
            )
            .toDouble(),
      ),
    );
  }

  void increaseSize() {
    final scale = state.scale + AnimationConstants.scaleStep;

    emit(
      state.copyWith(
        scale: scale
            .clamp(AnimationConstants.minScale, AnimationConstants.maxScale)
            .toDouble(),
      ),
    );
  }

  void decreaseSize() {
    final scale = state.scale - AnimationConstants.scaleStep;

    emit(
      state.copyWith(
        scale: scale
            .clamp(AnimationConstants.minScale, AnimationConstants.maxScale)
            .toDouble(),
      ),
    );
  }

  void reset() {
    emit(const SpellState.initial());
  }
}
