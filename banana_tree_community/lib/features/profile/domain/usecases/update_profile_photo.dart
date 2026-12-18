import '../repositories/profile_repository.dart';

class UpdateProfilePhoto {
  const UpdateProfilePhoto(this._repository);
  final ProfileRepository _repository;

  Future<void> call({
    required String uid,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) => _repository.updateProfilePhoto(
    uid: uid,
    imagePath: imagePath,
    onProgress: onProgress,
  );
}
