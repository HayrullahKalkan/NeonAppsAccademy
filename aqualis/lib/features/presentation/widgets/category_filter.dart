import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/coral_categories.dart';
import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({super.key});

  Future<void> _selectDate(BuildContext context, DateTime? selectedDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );

    if (!context.mounted || date == null) return;

    context.read<CoralCubit>().filterByDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CoralCubit>();

    return BlocBuilder<CoralCubit, CoralState>(
      buildWhen: (previous, current) =>
          previous.category != current.category ||
          previous.selectedDate != current.selectedDate,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: state.category == null,
                    onSelected: (_) {
                      cubit.filterByCategory(null);
                    },
                  ),
                  ...CoralCategories.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: state.category == category,
                        onSelected: (_) {
                          cubit.filterByCategory(category);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    _selectDate(context, state.selectedDate);
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    state.selectedDate == null
                        ? 'Filter by date'
                        : MaterialLocalizations.of(context)
                              .formatMediumDate(state.selectedDate!),
                  ),
                ),
                if (state.selectedDate != null)
                  IconButton(
                    onPressed: () => cubit.filterByDate(null),
                    icon: const Icon(Icons.close),
                    tooltip: 'Remove date filter',
                  ),
                TextButton(
                  onPressed: cubit.clearFilters,
                  child: const Text('Clear all'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
