import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ulfr_magic/features/cubit/spell_cubit.dart';
import 'package:ulfr_magic/features/widgets/invisibility_spell.dart';
import 'package:ulfr_magic/features/widgets/movement_spell.dart';
import 'package:ulfr_magic/features/widgets/rotation_spell.dart';
import 'package:ulfr_magic/features/widgets/size_spell.dart';

class SpellScreen extends StatelessWidget {
  const SpellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ULFR'S MAGIC",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset all spells',
            onPressed: () {
              context.read<SpellCubit>().reset();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(
              'Master the four spells',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Use your magic to control visibility, rotation, '
              'movement and size.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            const InvisibilitySpell(),
            const SizedBox(height: 20),

            const RotationSpell(),
            const SizedBox(height: 20),

            const MovementSpell(),
            const SizedBox(height: 20),

            const SizeSpell(),
          ],
        ),
      ),
    );
  }
}
