import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/coral_categories.dart';
import '../../domain/entities/discovery_date_range.dart';
import '../cubit/coral_cubit.dart';
import 'archive_dates.dart';
import '../cubit/coral_state.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({super.key});

  Future<void> _selectDateRange(
    BuildContext context,
    DiscoveryDateRange? current,
  ) async {
    final date = await showDateRangePicker(
      context: context,
      firstDate: archiveFirstDate,
      lastDate: archiveLastDate,
      initialDateRange: current == null
          ? null
          : DateTimeRange(
              start: archivePickerDate(current.start),
              end: archivePickerDate(current.end),
            ),
    );
    if (!context.mounted || date == null) return;
    await context.read<CoralCubit>().filterByDate((
      start: date.start,
      end: date.end,
    ));
  }

  String _dateLabel(BuildContext context, DiscoveryDateRange? range) {
    if (range == null) return 'Filter by date';
    final localization = MaterialLocalizations.of(context);
    final first = localization.formatMediumDate(range.start);
    if (DateUtils.isSameDay(range.start, range.end)) return first;
    return '$first – ${localization.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CoralCubit>();

    return BlocBuilder<CoralCubit, CoralState>(
      buildWhen: (previous, current) =>
          previous.category != current.category ||
          previous.dateRange != current.dateRange,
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
                    _selectDateRange(context, state.dateRange);
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(_dateLabel(context, state.dateRange)),
                ),
                if (state.dateRange != null)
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
