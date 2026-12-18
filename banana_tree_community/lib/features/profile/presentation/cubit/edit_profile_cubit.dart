import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/usecases/update_profile_photo.dart';

enum EditProfileStatus { idle, saving, saved, failure }

class EditProfileState extends Equatable {
  const EditProfileState({
    this.status = EditProfileStatus.idle,
    this.isUploadingPhoto = false,
    this.photoProgress = 0,
    this.message,
  });

  final EditProfileStatus status;
  final bool isUploadingPhoto;
  final double photoProgress;

  /// Tek seferlik geri bildirim (hata ya da "fotoğraf güncellendi").
  final String? message;

  bool get isBusy => status == EditProfileStatus.saving || isUploadingPhoto;

  @override
  List<Object?> get props => [status, isUploadingPhoto, photoProgress, message];
}

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit({
    required this._updateProfile,
    required this._updatePhoto,
    required this._uid,
  }) : super(const EditProfileState());

  factory EditProfileCubit.of(ProfileRepository repository, String uid) =>
      EditProfileCubit(
        updateProfile: UpdateProfile(repository),
        updatePhoto: UpdateProfilePhoto(repository),
        uid: uid,
      );

  final UpdateProfile _updateProfile;
  final UpdateProfilePhoto _updatePhoto;
  final String _uid;

  Future<void> changePhoto(String imagePath) async {
    if (state.isBusy) return;
    emit(const EditProfileState(isUploadingPhoto: true));
    try {
      await _updatePhoto(
        uid: _uid,
        imagePath: imagePath,
        onProgress: (p) {
          if (!isClosed) {
            emit(EditProfileState(isUploadingPhoto: true, photoProgress: p));
          }
        },
      );
      if (!isClosed) {
        emit(const EditProfileState(message: 'Profil fotoğrafı güncellendi.'));
      }
    } on Failure catch (e) {
      if (!isClosed) {
        emit(
          EditProfileState(status: EditProfileStatus.failure, message: e.message),
        );
      }
    }
  }

  Future<void> save({
    required String currentUsername,
    required String username,
    required String displayName,
    required String bio,
  }) async {
    if (state.isBusy) return;
    emit(const EditProfileState(status: EditProfileStatus.saving));
    try {
      await _updateProfile(
        uid: _uid,
        currentUsername: currentUsername,
        username: username,
        displayName: displayName,
        bio: bio,
      );
      if (!isClosed) {
        emit(const EditProfileState(status: EditProfileStatus.saved));
      }
    } on Failure catch (e) {
      if (!isClosed) {
        emit(
          EditProfileState(status: EditProfileStatus.failure, message: e.message),
        );
      }
    }
  }
}
