import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/core/network/network_exception.dart';
import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/domain/repositories/music_repository.dart';
import 'package:melody_maker/features/presentation/cubit/music_detail_state.dart';

class MusicDetailCubit extends Cubit<MusicDetailState> {
  final MusicRepository _repository;

  MusicDetailCubit({
    required MusicRepository repository,
    required Music music,
  }) : _repository = repository,
       super(MusicDetailState(music: music));

  Future<void> loadDetail() async {
    if (isClosed || state.isLoading) {
      return;
    }

    emit(
      MusicDetailState(
        music: state.music,
        isLoading: true,
      ),
    );

    try {
      final music = await _repository.getTrackDetail(
        state.music.id,
      );

      if (isClosed) return;

      emit(
        MusicDetailState(
          music: music,
        ),
      );

    } on NetworkException catch (error) {
      if (isClosed) return;

      emit(
        MusicDetailState(
          music: state.music,
          errorMessage: error.message,
        ),
      );

    } catch (error, stackTrace) {
      if (isClosed) return;

      addError(error, stackTrace);

      emit(
        MusicDetailState(
          music: state.music,
          errorMessage: 'Unable to load track details.',
        ),
      );
    }
  }
}