import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/restoration_status.dart';
import '../services/storage_service.dart';
import 'restoration_state.dart';

class RestorationCubit extends Cubit<RestorationState> {
  final StorageService _storage;

  RestorationCubit(this._storage, {double savedProgress = 0})
    : super(RestorationState.fromSavedProgress(savedProgress));

  void startRestoration() {
    if (isClosed || !state.canStart) return;
    emit(state.copyWith(status: RestorationStatus.running, saveFailed: false));
  }

  Future<void> stopRestoration() async {
    if (isClosed || !state.canStop) return;
    await _persist(state.copyWith(status: RestorationStatus.paused));
  }

  void updateProgress(double progress) {
    if (isClosed || !state.isRunning || !progress.isFinite) return;

    final next = progress.clamp(state.progress, 1.0);
    if (next == state.progress) return;

    if (next == 1.0) {
      unawaited(
        _persist(
          const RestorationState(
            status: RestorationStatus.completed,
            progress: 1,
          ),
        ),
      );
    } else {
      emit(state.copyWith(progress: next));
    }
  }

  Future<void> resetRestoration() async {
    if (isClosed || !state.canReset) return;
    await _persist(const RestorationState.initial());
  }

  Future<void> retrySave() async {
    if (isClosed || !state.saveFailed || state.isSaving || state.isRunning) {
      return;
    }
    await _persist(state);
  }

  // Commit the visual state immediately. Gate new commands until the write
  // finishes so a delayed pause or completion cannot overwrite a later reset.
  Future<void> _persist(RestorationState checkpoint) async {
    emit(checkpoint.copyWith(isSaving: true, saveFailed: false));
    try {
      if (checkpoint.isInitial) {
        await _storage.clearProgress();
      } else {
        await _storage.saveProgress(checkpoint.progress);
      }
      if (!isClosed) emit(state.copyWith(isSaving: false));
    } catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(state.copyWith(isSaving: false, saveFailed: true));
    }
  }
}
