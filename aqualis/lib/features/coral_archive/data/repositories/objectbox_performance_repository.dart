import 'dart:io';

import '../../../../core/constants/coral_categories.dart';
import '../../../../core/database/objectbox_service.dart';
import '../../domain/repositories/performance_repository.dart';
import '../datasources/coral_local_data_source_impl.dart';
import '../models/coral_fragment_model.dart';

class ObjectBoxPerformanceRepository implements PerformanceRepository {
  const ObjectBoxPerformanceRepository();

  static const searchKeyword = 'Nautilus';
  static const searchLimit = 30;

  @override
  Future<PerformanceResult> run(int recordCount) async {
    if (recordCount < 1) throw ArgumentError.value(recordCount, 'recordCount');

    final directory = await Directory.systemTemp.createTemp(
      'aqualis_benchmark_',
    );
    try {
      final service = await ObjectBoxService.openDirectory(directory.path);
      try {
        return await _measure(
          CoralLocalDataSourceImpl(service.store),
          recordCount,
        );
      } finally {
        service.close();
      }
    } finally {
      await directory.delete(recursive: true);
    }
  }

  Future<PerformanceResult> _measure(
    CoralLocalDataSourceImpl source,
    int count,
  ) async {
    final startDate = DateTime(2010);
    final models = List.generate(count, (index) {
      final matching = index % 10 == 0;
      return CoralFragmentModel(
        title: matching
            ? '$searchKeyword fragment $index'
            : 'Coral fragment $index',
        species: matching ? searchKeyword : 'Reef coral',
        category: CoralCategories.values[index % CoralCategories.values.length],
        description: 'Synthetic memory fragment $index',
        location: 'Survey station ${index % 150}',
        discoveryDate: startDate.add(Duration(days: index % 3650)),
      );
    });

    final measurements = <PerformanceMeasurement>[];
    final ids = await _time(
      measurements,
      PerformanceOperation.bulkInsert,
      () => source.addFragments(models),
      (ids) => ids.length,
    );
    final matches = await _time(
      measurements,
      PerformanceOperation.search,
      () => source.getFragments(keyword: searchKeyword, limit: searchLimit),
      (matches) => matches.length,
    );
    final records = await _time(
      measurements,
      PerformanceOperation.read,
      source.readAllForBenchmark,
      (records) => records.length,
    );
    for (final record in records) {
      record.description = 'Updated benchmark fragment';
    }
    final updated = await _time(
      measurements,
      PerformanceOperation.update,
      () => source.updateAllForBenchmark(records),
      (ids) => ids.length,
    );
    final saved = await source.getFragmentById(ids.first);
    final removed = await _time(
      measurements,
      PerformanceOperation.delete,
      () => source.deleteAllForBenchmark(ids),
      (count) => count,
    );

    final expectedMatches = ((count + 9) ~/ 10).clamp(1, searchLimit);
    if (ids.length != count ||
        matches.length != expectedMatches ||
        records.length != count ||
        updated.length != count ||
        saved?.description != 'Updated benchmark fragment' ||
        removed != count ||
        await source.countFragments() != 0) {
      throw StateError('Benchmark records did not pass the CRUD checks.');
    }
    return PerformanceResult(recordCount: count, measurements: measurements);
  }

  Future<T> _time<T>(
    List<PerformanceMeasurement> measurements,
    PerformanceOperation operation,
    Future<T> Function() action,
    int Function(T) recordCount,
  ) async {
    final stopwatch = Stopwatch()..start();
    final result = await action();
    stopwatch.stop();
    measurements.add(
      PerformanceMeasurement(operation, stopwatch.elapsed, recordCount(result)),
    );
    return result;
  }
}
