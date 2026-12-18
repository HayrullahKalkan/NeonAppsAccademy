import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/mascot.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../../domain/usecases/save_mascot_to_gallery.dart';

enum SaveStatus { idle, saving, saved, failure }

class MascotDetailState extends Equatable {
  const MascotDetailState({this.status = SaveStatus.idle, this.message});

  final SaveStatus status;
  final String? message;

  bool get isSaving => status == SaveStatus.saving;

  @override
  List<Object?> get props => [status, message];
}

class MascotDetailCubit extends Cubit<MascotDetailState> {
  MascotDetailCubit({
    required SaveMascotToGallery saveToGallery,
    required Mascot mascot,
  }) : _saveToGallery = saveToGallery,
       _mascot = mascot,
       super(const MascotDetailState());

  factory MascotDetailCubit.of(MascotRepository repository, Mascot mascot) =>
      MascotDetailCubit(
        saveToGallery: SaveMascotToGallery(repository),
        mascot: mascot,
      );

  final SaveMascotToGallery _saveToGallery;
  final Mascot _mascot;

  Future<void> saveToGallery() async {
    if (state.isSaving) return;
    emit(const MascotDetailState(status: SaveStatus.saving));
    try {
      await _saveToGallery(_mascot);
      if (isClosed) return;
      emit(
        const MascotDetailState(
          status: SaveStatus.saved,
          message: 'Maskot galerine kaydedildi 🏀',
        ),
      );
    } on Failure catch (e) {
      if (isClosed) return;
      emit(MascotDetailState(status: SaveStatus.failure, message: e.message));
    }
  }
}
