import 'package:flutter/material.dart';

import '../../../../core/constants/coral_categories.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/coral_fragment.dart';

class FragmentCard extends StatelessWidget {
  final CoralFragment fragment;
  final VoidCallback onTap;

  const FragmentCard({super.key, required this.fragment, required this.onTap});

  IconData get _categoryIcon {
    switch (fragment.category) {
      case CoralCategories.marineLife:
        return Icons.water_drop_outlined;
      case CoralCategories.oceanCurrent:
        return Icons.waves;
      case CoralCategories.ancientMyth:
        return Icons.auto_stories_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(fragment.discoveryDate.toLocal());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(_categoryIcon, color: AppColors.primary),
        ),
        title: Text(
          fragment.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              fragment.category,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            Text(
              date,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
