import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../repositories/post_repository.dart';

class CreatePost {
  const CreatePost(this._repository);
  final PostRepository _repository;

  static const maxDescriptionLength = 500;

  Future<void> call({
    required AppUser author,
    required String? imagePath,
    required String description,
    void Function(double progress)? onProgress,
  }) async {
    if (imagePath == null) {
      throw const Failure('Önce bir fotoğraf seç.');
    }
    final cleanDescription = description.trim();
    if (cleanDescription.length > maxDescriptionLength) {
      throw const Failure(
        'Açıklama en fazla $maxDescriptionLength karakter olabilir.',
      );
    }

    return _repository.createPost(
      author: author,
      imagePath: imagePath,
      description: cleanDescription,
      onProgress: onProgress,
    );
  }
}
