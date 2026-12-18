part of 'mascot_cubit.dart';

enum MascotStatus { idle, uploading, uploaded, failure }

class MascotState extends Equatable {
  const MascotState({
    this.imagePath,
    this.status = MascotStatus.idle,
    this.progress = 0,
    this.mascot,
    this.message,
  });

  final String? imagePath;
  final MascotStatus status;
  final double progress;
  final Mascot? mascot;
  final String? message;

  bool get isUploading => status == MascotStatus.uploading;

  MascotState copyWith({
    String? imagePath,
    MascotStatus? status,
    double? progress,
    Mascot? mascot,
    String? message,
  }) {
    return MascotState(
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      mascot: mascot ?? this.mascot,
      message: message,
    );
  }

  @override
  List<Object?> get props => [imagePath, status, progress, mascot, message];
}
