import 'package:lottie_rive/models/restoration_status.dart';

class RestorationState {
  final RestorationStatus status;
  final double progress;
  RestorationState({required this.status, required this.progress});

  factory RestorationState.initial() {
    return RestorationState(status: RestorationStatus.initial, progress: 0.0);
  }

  RestorationState copyWith({RestorationStatus? status, double? progress}) {
    return RestorationState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
    );
  }

  double get percentage {
    return progress * 100;
  }
  double get blur {
    return 10 * (1 - progress);
  }
  bool get isRunning {
    return status == RestorationStatus.running;
  }
  bool get isCompleted {
    return status == RestorationStatus.completed;
  }
  bool get isPaused {
    return status == RestorationStatus.paused;
  }
}
