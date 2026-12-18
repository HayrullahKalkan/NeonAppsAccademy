import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../repositories/comment_repository.dart';

class AddComment {
  const AddComment(this._repository);
  final CommentRepository _repository;

  static const maxLength = 300;

  Future<void> call({
    required String postId,
    required AppUser author,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) {
      throw const Failure('Boş yorum gönderilemez.');
    }
    if (clean.length > maxLength) {
      throw const Failure('Yorum en fazla $maxLength karakter olabilir.');
    }
    return _repository.addComment(postId: postId, author: author, text: clean);
  }
}
