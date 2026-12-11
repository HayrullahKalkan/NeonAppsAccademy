import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/performance_repository.dart';
import '../cubit/performance_cubit.dart';
import '../cubit/performance_state.dart';

class PerformanceControls extends StatelessWidget {
  const PerformanceControls({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PerformanceCubit>();
    final theme = Theme.of(context);
    final localization = MaterialLocalizations.of(context);

    return BlocBuilder<PerformanceCubit, PerformanceState>(
      builder: (context, state) {
        final result = state.result;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('ObjectBox benchmark', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'Run a benchmark with synthetic fragments in a temporary database.',
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<int>(
              initialValue: state.recordCount,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Record count'),
              items: [
                for (final count in PerformanceState.sizes)
                  DropdownMenuItem(
                    value: count,
                    child: Text(localization.formatDecimal(count)),
                  ),
              ],
              onChanged: state.isRunning
                  ? null
                  : (count) {
                      if (count != null) cubit.selectRecordCount(count);
                    },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: state.isRunning ? null : cubit.run,
              icon: const Icon(Icons.speed_outlined),
              label: Text(
                state.isRunning ? 'Benchmark running…' : 'Run benchmark',
              ),
            ),
            if (state.isRunning) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                semanticsLabel: 'Benchmark running',
              ),
            ],
            if (state.errorMessage case final error?) ...[
              const SizedBox(height: 16),
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
            if (result != null) ...[
              const SizedBox(height: 24),
              Text(
                '${localization.formatDecimal(result.recordCount)} records',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              for (final measurement in result.measurements)
                Card(
                  child: ListTile(
                    title: Text(_label(measurement.operation)),
                    subtitle: Text(
                      '${localization.formatDecimal(measurement.records)} records · ${(measurement.elapsed.inMicroseconds / 1000).toStringAsFixed(2)} ms',
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }

  String _label(PerformanceOperation operation) => switch (operation) {
    PerformanceOperation.bulkInsert => 'Bulk insert',
    PerformanceOperation.search => 'Keyword search (first page)',
    PerformanceOperation.read => 'Read all',
    PerformanceOperation.update => 'Bulk update',
    PerformanceOperation.delete => 'Bulk delete',
  };
}
