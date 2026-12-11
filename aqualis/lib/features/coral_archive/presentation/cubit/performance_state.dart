import '../../domain/repositories/performance_repository.dart';

class PerformanceState {
  static const sizes = [1000, 5000, 10000, 50000];

  final int recordCount;
  final bool isRunning;
  final PerformanceResult? result;
  final String? errorMessage;

  const PerformanceState({
    this.recordCount = 1000,
    this.isRunning = false,
    this.result,
    this.errorMessage,
  });
}
