part of 'create_post_cubit.dart';

enum CreatePostStatus { editing, uploading, success, failure }

class CreatePostState extends Equatable {
  const CreatePostState({
    this.imagePath,
    this.status = CreatePostStatus.editing,
    this.progress = 0,
    this.message,
  });

  final String? imagePath;
  final CreatePostStatus status;
  final double progress; // 0.0 – 1.0
  final String? message;

  bool get isUploading => status == CreatePostStatus.uploading;

  CreatePostState copyWith({
    String? imagePath,
    CreatePostStatus? status,
    double? progress,
    String? message,
  }) {
    return CreatePostState(
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      message: message, // bilerek taşınmıyor: mesajlar tek seferlik
    );
  }

  @override
  List<Object?> get props => [imagePath, status, progress, message];
}
