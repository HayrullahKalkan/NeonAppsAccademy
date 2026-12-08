import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melody_maker/core/network/network_exception.dart';
import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/domain/repositories/music_repository.dart';
import 'package:melody_maker/features/domain/repositories/favorites_repository.dart';
import 'package:melody_maker/features/presentation/cubit/music_state.dart';

class MusicCubit extends Cubit<MusicState> {
  final MusicRepository _repository;
  final FavoritesRepository _favoritesRepository;

  Timer? _debounce;

  int _requestVersion = 0;

  Future<void> _favoriteWrites = Future<void>.value();

  static const _debounceDuration = Duration(milliseconds: 500);

  MusicCubit({
    required MusicRepository repository,
    required FavoritesRepository favoritesRepository,
    List<Music> initialFavorites = const [],
  }) : _repository = repository,
       _favoritesRepository = favoritesRepository,
       super(MusicState(favorites: List<Music>.unmodifiable(initialFavorites)));

  Future<void> loadPopularTracks() {
    return _startRequest('');
  }

  void searchChanged(String value) {
    final query = value.trim();

    if (query == state.query) {
      return;
    }

    final version = _prepareRequest(query);

    if (query.isEmpty) {
      unawaited(_fetchTracks(query, version));
      return;
    }

    _debounce = Timer(_debounceDuration, () {
      unawaited(_fetchTracks(query, version));
    });
  }

  Future<void> retry() {
    return _startRequest(state.query);
  }

  Future<void> _startRequest(String query) {
    final version = _prepareRequest(query);

    return _fetchTracks(query, version);
  }

  int _prepareRequest(String query) {
    _debounce?.cancel();

    _requestVersion++;

    _repository.cancelSearch();

    emit(
      state.copyWith(
        status: MusicStatus.loading,
        query: query,
        tracks: const [],
        clearError: true,
      ),
    );

    return _requestVersion;
  }

  Future<void> _fetchTracks(String query, int version) async {
    if (!_isCurrentRequest(version)) {
      return;
    }

    try {
      final tracks = query.isEmpty
          ? await _repository.getPopularTracks()
          : await _repository.searchTracks(query);

      if (!_isCurrentRequest(version)) {
        return;
      }

      emit(
        state.copyWith(
          status: tracks.isEmpty ? MusicStatus.empty : MusicStatus.success,
          tracks: List<Music>.unmodifiable(tracks),
          clearError: true,
        ),
      );
    } on NetworkException catch (error) {
      if (!_isCurrentRequest(version)) {
        return;
      }

      emit(
        state.copyWith(status: MusicStatus.error, errorMessage: error.message),
      );
    } catch (error, stackTrace) {
      if (!_isCurrentRequest(version)) {
        return;
      }

      addError(error, stackTrace);

      emit(
        state.copyWith(
          status: MusicStatus.error,
          errorMessage: 'An unexpected error occurred.',
        ),
      );
    }
  }

  bool _isCurrentRequest(int version) {
    return !isClosed && version == _requestVersion;
  }

  Future<bool> toggleFavorite(Music music) {
    final operation = _favoriteWrites.then<bool>((_) => _saveFavorite(music));

    _favoriteWrites = operation.then<void>((_) {});

    return operation;
  }

  Future<bool> _saveFavorite(Music music) async {
    if (isClosed) return false;

    final favorites = List<Music>.of(state.favorites);

    if (state.isFavorite(music.id)) {
      favorites.removeWhere((item) => item.id == music.id);
    } else {
      favorites.add(music);
    }

    try {
      await _favoritesRepository.saveFavorites(favorites);

      if (isClosed) return false;

      emit(state.copyWith(favorites: List<Music>.unmodifiable(favorites)));

      return true;
    } catch (error, stackTrace) {
      if (!isClosed) {
        addError(error, stackTrace);
      }

      return false;
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();

    _requestVersion++;

    _repository.cancelSearch();

    return super.close();
  }
}
