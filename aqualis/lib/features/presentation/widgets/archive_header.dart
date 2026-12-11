import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';

class ArchiveHeader extends StatelessWidget {
  const ArchiveHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CoralCubit, CoralState, int>(
      selector: (state) => state.totalCount,
      builder: (context, totalCount) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF17495A), AppColors.surface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.water, color: AppColors.primary, size: 32),
              const SizedBox(height: 16),
              const Text(
                'TOTAL MEMORY FRAGMENTS',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$totalCount',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Preserved ocean knowledge',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        );
      },
    );
  }
}
