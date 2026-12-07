import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/citizen.dart';

class CitizenHeader extends StatelessWidget {
  final Citizen citizen;

  const CitizenHeader({super.key, required this.citizen});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: Color(0x20F5C542),
                child: Icon(
                  Icons.person_outline,
                  size: 32,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${citizen.firstName} ${citizen.lastName}',
                      style: textTheme.headlineSmall,
                    ),

                    const SizedBox(height: 4),

                    Text('CITIZEN RECORD', style: textTheme.bodySmall),

                    const SizedBox(height: 8),

                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: AppColors.success,
                          size: 14,
                        ),

                        SizedBox(width: 6),

                        Flexible(
                          child: Text(
                            'Record retrieved',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Divider(),

          const SizedBox(height: 16),

          Row(
            children: [
              const Icon(
                Icons.storage_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  'GOTHAM CITIZEN DATABASE',
                  style: textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
