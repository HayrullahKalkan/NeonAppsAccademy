import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ulfr_magic/core/constants/animation_constants.dart';
import 'package:ulfr_magic/core/theme/app_colors.dart';
import 'package:ulfr_magic/features/cubit/spell_cubit.dart';
import 'package:ulfr_magic/features/cubit/spell_state.dart';
import 'package:ulfr_magic/features/widgets/spell_card.dart';
import 'package:ulfr_magic/features/widgets/spell_preview.dart';
import 'package:ulfr_magic/features/widgets/spell_button.dart';

class InvisibilitySpell extends StatelessWidget {
  const InvisibilitySpell({super.key});

  @override
  Widget build(BuildContext context) {
    return SpellCard(
      title: 'Invisibility Spell',
      description: 'Master the art of invisibility',
      icon: Icons.visibility_off,
      child: Column(
        children: [
          BlocSelector<SpellCubit, SpellState, bool>(
            selector: (state) => state.isVisible,
            builder: (context, isVisible) {
              return SpellPreview(
                child: AnimatedOpacity(
                  opacity: isVisible ? 1.0 : 0.0,
                  duration: AnimationConstants.duration,
                  curve: Curves.easeInOut,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shield, size: 80, color: AppColors.gold),
                      SizedBox(height: 8),
                      Text(
                        'ULFR\'S SHIELD',
                        style: TextStyle(
                          color: AppColors.goldLight,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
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
                  label: 'Hide',
                  icon: Icons.visibility_off,
                  onPressed: () {
                    context.read<SpellCubit>().hide();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SpellButton(
                  label: 'Show',
                  icon: Icons.visibility,
                  onPressed: () {
                    context.read<SpellCubit>().show();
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
