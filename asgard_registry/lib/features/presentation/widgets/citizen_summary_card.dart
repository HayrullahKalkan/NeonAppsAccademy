import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/citizen_cubit.dart';
import '../cubit/citizen_state.dart';

class CitizenSummaryCard extends StatelessWidget {
  const CitizenSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary.withValues(alpha: 0.12), colors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KINGDOM POPULATION',
                  style: theme.textTheme.bodySmall?.copyWith(
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                BlocSelector<CitizenCubit, CitizenState, int>(
                  selector: (state) => state.totalCitizens,
                  builder: (context, total) {
                    return Text(
                      '$total',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                Text('Registered citizens', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(Icons.shield_outlined, size: 64, color: colors.primary),
        ],
      ),
    );
  }
}
