import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/mascot.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../../domain/usecases/upload_mascot.dart';

part 'mascot_state.dart';

class MascotCubit extends Cubit<MascotState> {
  MascotCubit({required UploadMascot uploadMascot, required AppUser owner})
    : _uploadMascot = uploadMascot,
      _owner = owner,
      super(const MascotState());

  factory MascotCubit.of(MascotRepository repository, AppUser owner) =>
      MascotCubit(uploadMascot: UploadMascot(repository), owner: owner);

  final UploadMascot _uploadMascot;
  final AppUser _owner;

  void imageSelected(String path) {
    emit(state.copyWith(imagePath: path, status: MascotStatus.idle));
  }

  Future<void> upload() async {
    if (state.isUploading) return;
    emit(state.copyWith(status: MascotStatus.uploading, progress: 0));
    try {
      final mascot = await _uploadMascot(
        owner: _owner,
        imagePath: state.imagePath,
        onProgress: (p) {
          if (!isClosed) emit(state.copyWith(progress: p));
        },
      );
      if (isClosed) return;
      emit(state.copyWith(status: MascotStatus.uploaded, mascot: mascot));
    } on Failure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: MascotStatus.failure, message: e.message));
    }
  }
}
