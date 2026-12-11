import '../models/restoration_status.dart';

class RestorationState {
  final RestorationStatus status;
  final double progress;
  final bool isSaving;
  final bool saveFailed;

  const RestorationState({
    required this.status,
    required this.progress,
    this.isSaving = false,
    this.saveFailed = false,
  });

  const RestorationState.initial()
    : this(status: RestorationStatus.initial, progress: 0);

  factory RestorationState.fromSavedProgress(double savedProgress) {
    final progress = savedProgress.isFinite
        ? savedProgress.clamp(0.0, 1.0)
        : 0.0;
    final status = switch (progress) {
      0.0 => RestorationStatus.initial,
      1.0 => RestorationStatus.completed,
      _ => RestorationStatus.paused,
    };
    return RestorationState(status: status, progress: progress);
  }

  RestorationState copyWith({
    RestorationStatus? status,
    double? progress,
    bool? isSaving,
    bool? saveFailed,
  }) {
    return RestorationState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      isSaving: isSaving ?? this.isSaving,
      saveFailed: saveFailed ?? this.saveFailed,
    );
  }

  double get percentage => progress * 100;
  double get blur => 10 * (1 - progress);

  bool get isInitial => status == RestorationStatus.initial;
  bool get isRunning => status == RestorationStatus.running;
  bool get isPaused => status == RestorationStatus.paused;
  bool get isCompleted => status == RestorationStatus.completed;
  bool get canStart => !isSaving && !isRunning && !isCompleted;
  bool get canStop => !isSaving && isRunning;
  bool get canReset => !isSaving && !isInitial;
}
