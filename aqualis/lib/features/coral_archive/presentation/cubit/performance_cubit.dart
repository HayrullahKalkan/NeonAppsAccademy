import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/performance_repository.dart';
import 'performance_state.dart';

class PerformanceCubit extends Cubit<PerformanceState> {
  final PerformanceRepository _repository;

  PerformanceCubit(this._repository) : super(const PerformanceState());

  void selectRecordCount(int count) {
    if (isClosed || state.isRunning || count == state.recordCount) return;
    if (!PerformanceState.sizes.contains(count)) return;
    emit(PerformanceState(recordCount: count));
  }

  Future<void> run() async {
    if (isClosed || state.isRunning) return;
    final count = state.recordCount;
    emit(PerformanceState(recordCount: count, isRunning: true));
    try {
      final result = await _repository.run(count);
      if (!isClosed) emit(PerformanceState(recordCount: count, result: result));
    } catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(
        PerformanceState(
          recordCount: count,
          errorMessage: 'The benchmark could not be completed.',
        ),
      );
    }
  }
}
