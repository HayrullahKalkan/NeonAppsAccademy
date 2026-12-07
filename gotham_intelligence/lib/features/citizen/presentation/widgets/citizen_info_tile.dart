import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class CitizenInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const CitizenInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),

      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: const Color(0x15F5C542),
              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(
              icon,
              size: 22,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  label,
                  style: textTheme.bodySmall,
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  style: textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}