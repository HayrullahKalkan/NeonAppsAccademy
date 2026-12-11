import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/coral_fragment.dart';
import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';
import 'fragment_form_screen.dart';

class FragmentDetailScreen extends StatelessWidget {
  final CoralFragment fragment;

  const FragmentDetailScreen({super.key, required this.fragment});

  Future<void> _edit(BuildContext context) async {
    final updated = await Navigator.of(context).push<bool>(
      FragmentFormScreen.route(
        coralCubit: context.read<CoralCubit>(),
        fragment: fragment,
      ),
    );

    if (!context.mounted) return;

    if (updated == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete fragment?'),
          content: Text(
            'Are you sure you want to delete '
            '${fragment.title}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    final success = await context.read<CoralCubit>().deleteFragment(
      fragment.id,
    );

    if (!context.mounted) return;

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete fragment.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Fragment'),
        actions: [
          BlocSelector<CoralCubit, CoralState, bool>(
            selector: (state) => state.isMutating,
            builder: (context, isMutating) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: isMutating ? null : () => _edit(context),
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    onPressed: isMutating ? null : () => _delete(context),
                    icon: const Icon(Icons.delete_outline),
                    color: AppColors.error,
                    tooltip: 'Delete',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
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
                child: const Icon(
                  Icons.water,
                  size: 90,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                fragment.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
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
        ),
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
