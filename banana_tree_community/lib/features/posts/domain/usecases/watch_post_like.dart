import '../repositories/post_repository.dart';

class WatchPostLike {
  const WatchPostLike(this._repository);
  final PostRepository _repository;

  Stream<bool> call({required String postId, required String uid}) =>
      _repository.watchIsLiked(postId: postId, uid: uid);
}
