
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ulfr_magic/core/constants/animation_constants.dart';
import 'package:ulfr_magic/core/theme/app_colors.dart';
import 'package:ulfr_magic/features/cubit/spell_cubit.dart';
import 'package:ulfr_magic/features/cubit/spell_state.dart';
import 'package:ulfr_magic/features/widgets/spell_card.dart';
import 'package:ulfr_magic/features/widgets/spell_preview.dart';
import 'package:ulfr_magic/features/widgets/spell_button.dart';

class MovementSpell extends StatelessWidget {
  const MovementSpell({super.key});

  @override
  Widget build(BuildContext context) {
    return SpellCard(
      title: 'Movement Spell',
      description: 'Control the power of movement',
      icon: Icons.open_with,
      child: Column(
        children: [
          BlocSelector<SpellCubit, SpellState, double>(
            selector: (state) => state.verticalOffset,
            builder: (context, verticalOffset) {
              return SpellPreview(
                child: AnimatedSlide(
                  offset: Offset(0, verticalOffset),
                  duration: AnimationConstants.duration,
                  curve: Curves.easeInOut,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 42,
                        color: AppColors.gold,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'VALHALLA',
                        style: TextStyle(
                          color: AppColors.goldLight,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                          fontSize: 18,
                        ),
                      ),
                    ],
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
                  label: 'Move Up',
                  icon: Icons.arrow_upward,
                  onPressed: () {
                    context.read<SpellCubit>().moveUp();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SpellButton(
                  label: 'Move Down',
                  icon: Icons.arrow_downward,
                  onPressed: () {
                    context.read<SpellCubit>().moveDown();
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
