import 'package:lottie_rive/models/restoration_status.dart';

class RestorationState {
  final RestorationStatus status;
  final double progress;

  const RestorationState({required this.status, required this.progress});

  factory RestorationState.initial() {
    return const RestorationState(
      status: RestorationStatus.initial,
      progress: 0.0,
    );
  }

  RestorationState copyWith({RestorationStatus? status, double? progress}) {
    return RestorationState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
    );
  }

  double get percentage => progress * 100;

  double get blur => 10 * (1 - progress);

  bool get isInitial => status == RestorationStatus.initial;

  bool get isRunning => status == RestorationStatus.running;

  bool get isPaused => status == RestorationStatus.paused;

  bool get isCompleted => status == RestorationStatus.completed;

  bool get canStart => !isRunning && !isCompleted;

  bool get canStop => isRunning;

  bool get canReset => !isInitial;
}
