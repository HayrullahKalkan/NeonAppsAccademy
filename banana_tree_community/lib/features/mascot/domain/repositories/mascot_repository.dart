import '../../../auth/domain/entities/app_user.dart';
import '../entities/mascot.dart';

abstract interface class MascotRepository {
  Future<Mascot> uploadMascot({
    required AppUser owner,
    required String imagePath,
    void Function(double progress)? onProgress,
  });

  Future<void> saveMascotToGallery(Mascot mascot);
}
