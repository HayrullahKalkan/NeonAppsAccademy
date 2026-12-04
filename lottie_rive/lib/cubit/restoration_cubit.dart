import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';
import 'package:lottie_rive/models/restoration_status.dart';
import 'package:lottie_rive/services/storage_service.dart';

class RestorationCubit extends Cubit<RestorationState> {
  final StorageService _storageService;

  RestorationCubit(this._storageService) : super(RestorationState.initial());

  void startRestoration() {
    if (state.isRunning || state.isCompleted) return;

    emit(state.copyWith(status: RestorationStatus.running));
  }

  Future<void> stopRestoration() async {
    if (!state.isRunning) return;

    emit(state.copyWith(status: RestorationStatus.paused));

    await _storageService.saveProgress(state.progress);
  }

  Future<void> updateProgress(double progress) async {
    if (!state.isRunning || !progress.isFinite) return;

    final newProgress = progress.clamp(0.0, 1.0).toDouble();

    final isCompleted = newProgress == 1.0;

    emit(
      state.copyWith(
        progress: newProgress,
        status: isCompleted
            ? RestorationStatus.completed
            : RestorationStatus.running,
      ),
    );

    if (isCompleted) {
      await _storageService.saveProgress(newProgress);
    }
  }

  Future<void> resetRestoration() async {
    emit(RestorationState.initial());

    await _storageService.clearProgress();
  }

  Future<void> loadProgress() async {
    final savedProgress = await _storageService.loadProgress();

    final progress = savedProgress.clamp(0.0, 1.0).toDouble();

    RestorationStatus status;

    if (progress == 0.0) {
      status = RestorationStatus.initial;
    } else if (progress == 1.0) {
      status = RestorationStatus.completed;
    } else {
      status = RestorationStatus.paused;
    }

    if (isClosed) return;

    emit(state.copyWith(status: status, progress: progress));
  }
}
