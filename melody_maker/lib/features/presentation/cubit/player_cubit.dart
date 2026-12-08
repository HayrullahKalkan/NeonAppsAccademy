import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' hide PlayerState;
import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/presentation/cubit/player_state.dart';

class PlayerCubit extends Cubit<PlayerState> {
  final AudioPlayer _player = AudioPlayer();

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  bool _busy = false;
  bool _closing = false;
  bool _replacingQueue = false;
  bool _loaded = false;

  int _generation = 0;

  String? _errorMessage;

  PlayerCubit() : super(const PlayerState()) {
    _listenToPlayer();
  }

  bool get _isActive => !isClosed && !_closing;

  void _listenToPlayer() {
    _subscriptions.addAll([
      _player.playerStateStream.listen((_) => _syncState()),

      _player.positionStream.listen((_) => _syncState()),

      _player.durationStream.listen((_) => _syncState()),

      _player.currentIndexStream.listen((_) => _syncState()),

      _player.errorStream.listen((_) => _handleError()),
    ]);
  }

  static bool canPlay(Music music) {
    final uri = Uri.tryParse(music.previewUrl);

    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  Future<void> playTrack({
    required Music music,
    required List<Music> tracks,
  }) async {
    if (!_isActive || _busy || !canPlay(music)) {
      return;
    }

    // Duplicate IDs are removed.
    final uniqueTracks = <int, Music>{
      for (final track in tracks)
        if (canPlay(track)) track.id: track,
    };

    uniqueTracks[music.id] = music;

    final queue = List<Music>.unmodifiable(uniqueTracks.values);

    final index = queue.indexWhere((track) => track.id == music.id);

    _busy = true;
    _replacingQueue = true;
    _loaded = false;
    _errorMessage = null;

    final generation = ++_generation;

    emit(PlayerState(queue: queue, currentIndex: index, isLoading: true));

    try {
      await _player.pause();

      if (!_isActive) return;

      final sources = queue.map((track) {
        return AudioSource.uri(Uri.parse(track.previewUrl));
      }).toList();

      await _player.setAudioSources(
        sources,
        initialIndex: index,
        initialPosition: Duration.zero,
      );

      if (!_isActive) return;

      _loaded = true;

      if (_errorMessage == null) {
        unawaited(_play(generation));
      }
    } catch (error, stackTrace) {
      _handleError(error, stackTrace);
    } finally {
      _busy = false;
      _replacingQueue = false;

      _syncState();
    }
  }

  Future<void> togglePlayPause() async {
    final music = state.currentMusic;

    if (!_isActive || _busy || music == null) {
      return;
    }

    if (!_loaded || _errorMessage != null) {
      await playTrack(music: music, tracks: state.queue);
      return;
    }

    await _runCommand(() async {
      if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero);

        if (_isActive) {
          unawaited(_play(_generation));
        }

        return;
      }

      if (_player.playing) {
        await _player.pause();
      } else {
        unawaited(_play(_generation));
      }
    });
  }

  Future<void> next() {
    return _skipTo(state.currentIndex + 1);
  }

  Future<void> previous() {
    return _skipTo(state.currentIndex - 1);
  }

  Future<void> _skipTo(int index) async {
    if (!_isActive || _busy || index < 0 || index >= state.queue.length) {
      return;
    }

    if (!_loaded || _errorMessage != null) {
      await playTrack(music: state.queue[index], tracks: state.queue);
      return;
    }

    await _runCommand(() async {
      await _player.seek(Duration.zero, index: index);

      if (_isActive) {
        unawaited(_play(_generation));
      }
    });
  }

  Future<void> seek(Duration position) async {
    if (!_loaded || state.duration == Duration.zero || _errorMessage != null) {
      return;
    }

    final milliseconds = position.inMilliseconds
        .clamp(0, state.duration.inMilliseconds)
        .toInt();

    await _runCommand(() async {
      await _player.seek(Duration(milliseconds: milliseconds));
    });
  }

  Future<void> _play(int generation) async {
    if (!_isActive) return;

    try {
      await _player.play();
    } catch (error, stackTrace) {
      if (generation == _generation) {
        _handleError(error, stackTrace);
      }
    }
  }

  Future<void> _runCommand(Future<void> Function() command) async {
    if (!_isActive || _busy) return;

    _busy = true;
    _syncState();

    try {
      await command();
    } catch (error, stackTrace) {
      _handleError(error, stackTrace);
    } finally {
      _busy = false;
      _syncState();
    }
  }

  void _syncState() {
    if (!_isActive || _replacingQueue || state.queue.isEmpty) {
      return;
    }

    final processingState = _player.processingState;

    final completed = _loaded && processingState == ProcessingState.completed;

    final index = _loaded
        ? _player.currentIndex ?? state.currentIndex
        : state.currentIndex;

    emit(
      PlayerState(
        queue: state.queue,

        currentIndex: index,

        position: _loaded ? _player.position : Duration.zero,

        duration: _loaded ? _player.duration ?? Duration.zero : Duration.zero,

        isPlaying:
            _loaded && _player.playing && !completed && _errorMessage == null,

        isLoading:
            _busy ||
            (_errorMessage == null &&
                _loaded &&
                (processingState == ProcessingState.loading ||
                    processingState == ProcessingState.buffering)),

        isCompleted: completed,

        errorMessage: _errorMessage,
      ),
    );
  }

  void _handleError([Object? error, StackTrace? stackTrace]) {
    if (!_isActive) return;

    _errorMessage = 'Unable to play this preview. Try again.';

    if (error != null) {
      addError(error, stackTrace);
    }

    _syncState();
  }

  @override
  Future<void> close() async {
    _closing = true;
    _generation++;

    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }

    await _player.dispose();

    await super.close();
  }
}
