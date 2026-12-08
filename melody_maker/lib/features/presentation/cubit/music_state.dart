import 'package:equatable/equatable.dart';
import 'package:melody_maker/features/domain/entities/music.dart';

enum MusicStatus { initial, loading, success, empty, error }

class MusicState extends Equatable {
  final MusicStatus status;
  final List<Music> tracks;
  final List<Music> favorites;
  final String query;
  final String? errorMessage;

  const MusicState({
    this.status = MusicStatus.initial,
    this.tracks = const [],
    this.favorites = const [],
    this.query = '',
    this.errorMessage,
  });

  MusicState copyWith({
    MusicStatus? status,
    List<Music>? tracks,
    List<Music>? favorites,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MusicState(
      status: status ?? this.status,
      tracks: tracks ?? this.tracks,
      favorites: favorites ?? this.favorites,
      query: query ?? this.query,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  bool isFavorite(int id) {
    return favorites.any((music) => music.id == id);
  }

  @override
  List<Object?> get props => [status, tracks, favorites, query, errorMessage];
}
