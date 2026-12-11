import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/coral_fragment.dart';

class FragmentDetailBody extends StatelessWidget {
  final CoralFragment fragment;

  const FragmentDetailBody({super.key, required this.fragment});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.water, size: 90, color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            fragment.title,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Chip(label: Text(fragment.category)),
          const SizedBox(height: 24),

          _DetailItem(
            icon: Icons.tag,
            label: 'Fragment ID',
            value: '${fragment.id}',
          ),
          _DetailItem(
            icon: Icons.science_outlined,
            label: 'Species',
            value: fragment.species.isEmpty
                ? 'Not specified'
                : fragment.species,
          ),
          _DetailItem(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: fragment.location,
          ),
          _DetailItem(
            icon: Icons.calendar_month,
            label: 'Discovery Date',
            value: MaterialLocalizations.of(context)
                .formatMediumDate(fragment.discoveryDate.toLocal()),
          ),

          const SizedBox(height: 24),
          const Text(
            'Description',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            fragment.description.isEmpty
                ? 'No description available.'
                : fragment.description,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
