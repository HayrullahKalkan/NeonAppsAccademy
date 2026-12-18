import '../entities/mascot.dart';
import '../repositories/mascot_repository.dart';

class SaveMascotToGallery {
  const SaveMascotToGallery(this._repository);
  final MascotRepository _repository;

  Future<void> call(Mascot mascot) => _repository.saveMascotToGallery(mascot);
}
