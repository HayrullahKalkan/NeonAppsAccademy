import 'package:equatable/equatable.dart';
import 'package:melody_maker/features/domain/entities/music.dart';

class PlayerState extends Equatable {
  final List<Music> queue;
  final int currentIndex;
  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final bool isLoading;
  final bool isCompleted;
  final String? errorMessage;

  const PlayerState({
    this.queue = const [],
    this.currentIndex = -1,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isPlaying = false,
    this.isLoading = false,
    this.isCompleted = false,
    this.errorMessage,
  });

  Music? get currentMusic {
    if (currentIndex < 0 || currentIndex >= queue.length) {
      return null;
    }

    return queue[currentIndex];
  }

  bool get hasNext => currentIndex >= 0 && currentIndex < queue.length - 1;

  bool get hasPrevious => currentIndex > 0;

  @override
  List<Object?> get props => [
    queue,
    currentIndex,
    position,
    duration,
    isPlaying,
    isLoading,
    isCompleted,
    errorMessage,
  ];
}
