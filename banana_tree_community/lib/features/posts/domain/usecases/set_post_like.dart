import '../repositories/post_repository.dart';

class SetPostLike {
  const SetPostLike(this._repository);
  final PostRepository _repository;

  Future<void> call({
    required String postId,
    required String uid,
    required bool liked,
  }) => _repository.setLike(postId: postId, uid: uid, liked: liked);
}
