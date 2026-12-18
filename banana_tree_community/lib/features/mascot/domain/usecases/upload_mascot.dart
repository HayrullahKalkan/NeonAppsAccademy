import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../entities/mascot.dart';
import '../repositories/mascot_repository.dart';

class UploadMascot {
  const UploadMascot(this._repository);
  final MascotRepository _repository;

  Future<Mascot> call({
    required AppUser owner,
    required String? imagePath,
    void Function(double progress)? onProgress,
  }) async {
    if (imagePath == null) {
      throw const Failure('Önce bir maskot fotoğrafı seç.');
    }
    return _repository.uploadMascot(
      owner: owner,
      imagePath: imagePath,
      onProgress: onProgress,
    );
  }
}
