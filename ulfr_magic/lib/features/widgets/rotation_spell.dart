import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ulfr_magic/core/constants/animation_constants.dart';
import 'package:ulfr_magic/core/theme/app_colors.dart';
import 'package:ulfr_magic/features/cubit/spell_cubit.dart';
import 'package:ulfr_magic/features/cubit/spell_state.dart';
import 'package:ulfr_magic/features/widgets/spell_card.dart';
import 'package:ulfr_magic/features/widgets/spell_preview.dart';
import 'package:ulfr_magic/features/widgets/spell_button.dart';

class RotationSpell extends StatelessWidget {
  const RotationSpell({super.key});

  @override
  Widget build(BuildContext context) {
    return SpellCard(
      title: 'Rotation Spell',
      description: 'Control the power of rotation',
      icon: Icons.rotate_right,
      child: Column(
        children: [
          BlocSelector<SpellCubit, SpellState, double>(
            selector: (state) => state.rotation,
            builder: (context, rotation) {
              return SpellPreview(
                child: AnimatedRotation(
                  turns: rotation,
                  duration: AnimationConstants.duration,
                  curve: Curves.easeInOut,
                  child: const Icon(
                    Icons.gavel,
                    size: 90,
                    color: AppColors.gold,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SpellButton(
                  label: 'Rotate Left',
                  icon: Icons.rotate_left,
                  onPressed: () {
                    context.read<SpellCubit>().rotateLeft();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SpellButton(
                  label: 'Rotate Right',
                  icon: Icons.rotate_right,
                  onPressed: () {
                    context.read<SpellCubit>().rotateRight();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
