import 'package:equatable/equatable.dart';
import 'package:melody_maker/features/domain/entities/music.dart';

class MusicDetailState extends Equatable {
  final Music music;
  final bool isLoading;
  final String? errorMessage;

  const MusicDetailState({
    required this.music,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [music, isLoading, errorMessage];
}
