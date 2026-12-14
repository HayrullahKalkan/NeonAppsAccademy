import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ulfr_magic/core/constants/animation_constants.dart';
import 'package:ulfr_magic/core/theme/app_colors.dart';
import 'package:ulfr_magic/features/cubit/spell_cubit.dart';
import 'package:ulfr_magic/features/cubit/spell_state.dart';

import 'spell_button.dart';
import 'spell_card.dart';
import 'spell_preview.dart';

class SizeSpell extends StatelessWidget {
  const SizeSpell({super.key});

  @override
  Widget build(BuildContext context) {
    return SpellCard(
      title: 'Size Spell',
      description: 'Master the power of size',
      icon: Icons.zoom_out_map,
      child: Column(
        children: [
          BlocSelector<SpellCubit, SpellState, double>(
            selector: (state) => state.scale,
            builder: (context, scale) {
              return SpellPreview(
                child: AnimatedScale(
                  scale: scale,
                  duration: AnimationConstants.duration,
                  curve: Curves.easeInOut,
                  alignment: Alignment.center,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 48, color: AppColors.gold),
                      SizedBox(height: 8),
                      Text(
                        'MAGIC ORB',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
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
                  label: 'Shrink',
                  icon: Icons.remove,
                  onPressed: () {
                    context.read<SpellCubit>().decreaseSize();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SpellButton(
                  label: 'Grow',
                  icon: Icons.add,
                  onPressed: () {
                    context.read<SpellCubit>().increaseSize();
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
