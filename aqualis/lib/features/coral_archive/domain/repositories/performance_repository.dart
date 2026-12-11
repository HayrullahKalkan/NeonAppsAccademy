enum PerformanceOperation { bulkInsert, search, read, update, delete }

class PerformanceMeasurement {
  final PerformanceOperation operation;
  final Duration elapsed;
  final int records;

  const PerformanceMeasurement(this.operation, this.elapsed, this.records);
}

class PerformanceResult {
  final int recordCount;
  final List<PerformanceMeasurement> measurements;

  PerformanceResult({
    required this.recordCount,
    required List<PerformanceMeasurement> measurements,
  }) : measurements = List.unmodifiable(measurements);
}

abstract class PerformanceRepository {
  Future<PerformanceResult> run(int recordCount);
}
