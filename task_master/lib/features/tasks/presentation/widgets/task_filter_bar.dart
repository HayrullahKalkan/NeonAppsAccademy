import 'package:flutter/material.dart';

import 'package:task_master/features/tasks/presentation/cubit/task_state.dart';

class TaskFilterBar extends StatelessWidget {
  final TaskFilter selectedFilter;
  final ValueChanged<TaskFilter> onChanged;

  const TaskFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TaskFilter.values.map((filter) {
        return ChoiceChip(
          label: Text(_getLabel(filter)),
          selected: selectedFilter == filter,
          showCheckmark: false,
          onSelected: (_) => onChanged(filter),
        );
      }).toList(),
    );
  }

  String _getLabel(TaskFilter filter) {
    return switch (filter) {
      TaskFilter.all => 'All',
      TaskFilter.pending => 'Pending',
      TaskFilter.completed => 'Completed',
    };
  }
}
